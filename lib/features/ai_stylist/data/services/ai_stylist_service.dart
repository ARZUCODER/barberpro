import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// Free AI generations allowed per user per calendar month.
const int kMonthlyFreeLimit = 3;

// Remote Config key — Firebase Console → Remote Config → "gemini_api_key"
const _kRemoteConfigKey = 'gemini_api_key';

class AiStylistService {
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  AiStylistService(this._db, this._auth);

  String get _uid => _auth.currentUser!.uid;

  // Fetch Gemini API key from Firebase Remote Config (cached in-memory)
  Future<String> _getGeminiApiKey() async {
    final rc = FirebaseRemoteConfig.instance;
    await rc.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 10),
      minimumFetchInterval: const Duration(hours: 1),
    ));
    try {
      await rc.fetchAndActivate();
    } catch (_) {
      // Use last cached value if fetch fails
    }
    final key = rc.getString(_kRemoteConfigKey);
    return key;
  }

  Future<bool> get hasPromoAccess async {
    final doc = await _db.collection('users').doc(_uid).get();
    final data = doc.data();
    if (data == null) return false;
    final promoUnlocked = data['promoUnlocked'] as bool? ?? false;
    if (!promoUnlocked) return false;
    final promoExpiry = data['promoExpiry'];
    if (promoExpiry == null) return true;
    final expiry = (promoExpiry as Timestamp).toDate();
    return DateTime.now().isBefore(expiry);
  }

  /// Number of AI generations used by this user in the current month.
  ///
  /// The authoritative counter lives in Firestore (`users/{uid}.aiUsage.{month}`)
  /// so it can't be reset by clearing local app data. SharedPreferences is used
  /// only as an offline fallback / fast cache.
  Future<int> getUsageCount() async {
    final monthKey = _monthKey();
    try {
      final doc = await _db.collection('users').doc(_uid).get();
      final usage = doc.data()?['aiUsage'] as Map<String, dynamic>?;
      final remote = (usage?[monthKey] as num?)?.toInt();
      if (remote != null) {
        // Keep the local cache in sync for offline reads.
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('ai_usage_${_uid}_$monthKey', remote);
        return remote;
      }
    } catch (_) {
      // Fall through to the local cache when offline.
    }
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('ai_usage_${_uid}_$monthKey') ?? 0;
  }

  Future<void> incrementUsage() async {
    final monthKey = _monthKey();
    final prefs = await SharedPreferences.getInstance();
    final localKey = 'ai_usage_${_uid}_$monthKey';
    final current = prefs.getInt(localKey) ?? 0;
    await prefs.setInt(localKey, current + 1);
    await _db.collection('users').doc(_uid).set({
      'aiUsage': {monthKey: FieldValue.increment(1)},
      'lastAiUse': Timestamp.now(),
    }, SetOptions(merge: true));
  }

  Future<bool> canUseAi() async {
    if (await hasPromoAccess) return true;
    final count = await getUsageCount();
    return count < kMonthlyFreeLimit;
  }

  Future<String> redeemPromoCode(String code) async {
    final upperCode = code.trim().toUpperCase();
    final snap = await _db
        .collection('promoCodes')
        .where('code', isEqualTo: upperCode)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) return 'promo_invalid';

    final doc = snap.docs.first;
    final data = doc.data();
    final isActive = data['isActive'] as bool? ?? false;
    if (!isActive) return 'promo_inactive';

    final expiresAt = data['expiresAt'];
    if (expiresAt != null) {
      final expiry = (expiresAt as Timestamp).toDate();
      if (DateTime.now().isAfter(expiry)) return 'promo_expired';
    }

    final isUnlimited = data['isUnlimited'] as bool? ?? true;
    final maxUsage = data['maxUsage'] as int? ?? -1;
    final usageCount = data['usageCount'] as int? ?? 0;

    if (!isUnlimited && usageCount >= maxUsage) return 'promo_limit';

    await _db.runTransaction((t) async {
      t.update(doc.reference, {'usageCount': usageCount + 1});
      t.update(_db.collection('users').doc(_uid), {
        'promoUnlocked': true,
        'promoExpiry': expiresAt,
        'promoCode': upperCode,
      });
    });

    return 'promo_success';
  }

  Future<Uint8List?> generateStyledImage({
    required Uint8List imageBytes,
    required String stylePrompt,
    required String language,
  }) async {
    final apiKey = await _getGeminiApiKey();
    if (apiKey.isEmpty) throw Exception('Gemini API key Remote Config da topilmadi');

    final base64Image = base64Encode(imageBytes);
    final prompt = _buildPrompt(stylePrompt, language);

    final url = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/'
      'gemini-2.5-flash-image:generateContent?key=$apiKey',
    );

    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {
              'inline_data': {
                'mime_type': 'image/jpeg',
                'data': base64Image,
              }
            },
            {'text': prompt},
          ]
        }
      ],
      'generationConfig': {
        'responseModalities': ['Text', 'Image'],
      },
    });

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode != 200) {
      throw Exception('Gemini API error: ${response.statusCode} ${response.body}');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) return null;

    final parts = (candidates.first as Map)['content']['parts'] as List<dynamic>;
    for (final part in parts) {
      final p = part as Map<String, dynamic>;
      if (p.containsKey('inlineData')) {
        final data = p['inlineData']['data'] as String;
        return base64Decode(data);
      }
    }

    return null;
  }

  String _buildPrompt(String stylePrompt, String language) {
    if (language == 'uz') {
      return 'Bu inson rasmida soch turagini o\'zgartiring. '
          'Yangi stil: $stylePrompt. '
          'Faqat sochni o\'zgartiring, yuzni, tanani o\'zgartirmang. '
          'Fotorealistik natija qaytaring.';
    } else if (language == 'ru') {
      return 'Измените причёску на этом фото. '
          'Новый стиль: $stylePrompt. '
          'Меняйте только волосы, лицо и тело оставьте без изменений. '
          'Верните фотореалистичный результат.';
    } else {
      return 'Change the hairstyle in this photo. '
          'New style: $stylePrompt. '
          'Only change the hair, keep the face and body the same. '
          'Return a photorealistic result.';
    }
  }

  String _monthKey() {
    final now = DateTime.now();
    return '${now.year}_${now.month.toString().padLeft(2, '0')}';
  }
}
