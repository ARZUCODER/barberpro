import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

class LocaleService {
  static Future<void> change(BuildContext context, Locale locale) async {
    await context.setLocale(locale);
    await _persist(locale.languageCode);
  }

  static Future<void> sync(Locale locale) async {
    await _persist(locale.languageCode);
  }

  static Future<void> _persist(String code) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({'languageCode': code}, SetOptions(merge: true));
    } catch (_) {}
  }
}
