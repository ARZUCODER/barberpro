import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/features/ai_stylist/data/services/ai_stylist_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

final _aiStylistServiceProvider = Provider<AiStylistService>((ref) {
  return AiStylistService(FirebaseFirestore.instance, FirebaseAuth.instance);
});

final _canUseAiProvider = FutureProvider.autoDispose<bool>((ref) async {
  return ref.read(_aiStylistServiceProvider).canUseAi();
});

final _todayUsageProvider = FutureProvider.autoDispose<int>((ref) async {
  return ref.read(_aiStylistServiceProvider).getUsageCount();
});

final _hasPromoProvider = FutureProvider.autoDispose<bool>((ref) async {
  return ref.read(_aiStylistServiceProvider).hasPromoAccess;
});

class _StyleOption {
  final String labelKey;
  final String previewUrl;
  final String promptEn;
  final String promptUz;
  final String promptRu;

  const _StyleOption({
    required this.labelKey,
    required this.previewUrl,
    required this.promptEn,
    required this.promptUz,
    required this.promptRu,
  });

  String prompt(String lang) {
    if (lang == 'uz') return promptUz;
    if (lang == 'ru') return promptRu;
    return promptEn;
  }
}

const _kBase =
    'Photorealistic image editing. STRICTLY preserve the original face, identity, skin texture, and facial features. Only modify the hair to be: ';

const _styleOptions = [
  _StyleOption(
    labelKey: 'ai_style_caesar',
    previewUrl: 'https://images.unsplash.com/photo-1503341504253-dff4815485f1?w=300&h=300&fit=crop&q=80',
    promptEn: '${_kBase}a classic Caesar cut with short horizontal fringe and neat sides.',
    promptUz: 'Klassik Sezar kesimi: qisqa gorizontal soch va tekis yonlar.',
    promptRu: 'Классический Цезарь: короткая горизонтальная чёлка, аккуратные виски.',
  ),
  _StyleOption(
    labelKey: 'ai_style_skin_fade',
    previewUrl: 'https://images.unsplash.com/photo-1534297635766-a262cdcb8ee4?w=300&h=300&fit=crop&q=80',
    promptEn: '${_kBase}a high skin fade with shaved sides and textured top.',
    promptUz: 'Yuqori Skin Fade: qirilgan yonlar va teksturlangan ustki qism.',
    promptRu: 'Высокий скин-фейд: выбритые виски, текстурный верх.',
  ),
  _StyleOption(
    labelKey: 'ai_style_pompadour',
    previewUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=300&h=300&fit=crop&q=80',
    promptEn: '${_kBase}a slicked back pompadour with high volume on top and smooth sides.',
    promptUz: 'Pompadur: orqaga taralgan, yuqorida hajm, tekis yonlar.',
    promptRu: 'Помпадур: зачёсан назад, объём сверху, гладкие виски.',
  ),
  _StyleOption(
    labelKey: 'ai_style_undercut',
    previewUrl: 'https://images.unsplash.com/photo-1521119989659-a83eee488004?w=300&h=300&fit=crop&q=80',
    promptEn: '${_kBase}a bold undercut with long hair on top and shaved disconnected sides.',
    promptUz: 'Undercut: yuqorida uzun soch, yonlari qirilgan.',
    promptRu: 'Андеркат: длинный верх, выбритые отдельные виски.',
  ),
  _StyleOption(
    labelKey: 'ai_style_textured',
    previewUrl: 'https://images.unsplash.com/photo-1605497788044-5a32c7078486?w=300&h=300&fit=crop&q=80',
    promptEn: '${_kBase}a textured crop with messy natural top and short faded sides.',
    promptUz: 'Teksturlangan krop: tartibsiz tabiiy ustki qism, qisqa yonlar.',
    promptRu: 'Текстурный кроп: небрежный натуральный верх, короткие виски.',
  ),
  _StyleOption(
    labelKey: 'ai_style_buzz_cut',
    previewUrl: 'https://images.unsplash.com/photo-1563237023-b1e970526dcb?w=300&h=300&fit=crop&q=80',
    promptEn: '${_kBase}a clean military buzz cut with uniform very short length all over.',
    promptUz: 'Harbiy Buzz kesimi: hamma joyda bir xil juda qisqa soch.',
    promptRu: 'Военный бокс/ёжик: равномерно очень короткие волосы.',
  ),
  _StyleOption(
    labelKey: 'ai_style_fade',
    previewUrl: 'https://images.unsplash.com/photo-1599351431202-1e0f0137899a?w=300&h=300&fit=crop&q=80',
    promptEn: '${_kBase}a modern mid fade with clean gradient taper on sides.',
    promptUz: 'Zamonaviy mid fade: yonlarda aniq gradient.',
    promptRu: 'Современный mid fade: чёткий градиент по бокам.',
  ),
  _StyleOption(
    labelKey: 'ai_style_ivy_league',
    previewUrl: 'https://images.unsplash.com/photo-1492446845049-9c50cc313f00?w=300&h=300&fit=crop&q=80',
    promptEn: '${_kBase}an Ivy League side part with clean professional business look.',
    promptUz: 'Ivy League: yon qism, toza professional ko\'rinish.',
    promptRu: 'Лига плюща: боковой пробор, чисто-профессиональный вид.',
  ),
  _StyleOption(
    labelKey: 'ai_style_mohawk',
    previewUrl: 'https://images.unsplash.com/photo-1503443207922-dff7d543fd0e?w=300&h=300&fit=crop&q=80',
    promptEn: '${_kBase}a modern wide mohawk with shaved sides and a raised strip in the center.',
    promptUz: 'Zamonaviy Moxavk: qirilgan yonlar va markazda ko\'tarilgan chiziq.',
    promptRu: 'Современный ирокез: выбритые виски, поднятая полоса посередине.',
  ),
  _StyleOption(
    labelKey: 'ai_style_curly',
    previewUrl: 'https://images.unsplash.com/photo-1622015663319-e97e697503ee?w=300&h=300&fit=crop&q=80',
    promptEn: '${_kBase}natural voluminous curly hair with defined springy curls.',
    promptUz: 'Tabiiy hajmli jingalak soch, aniq va faol jingalaklar.',
    promptRu: 'Натуральные объёмные кудри, чёткие и пружинящие.',
  ),
];

class AiStylistScreen extends ConsumerStatefulWidget {
  const AiStylistScreen({super.key});

  @override
  ConsumerState<AiStylistScreen> createState() => _AiStylistScreenState();
}

class _AiStylistScreenState extends ConsumerState<AiStylistScreen>
    with TickerProviderStateMixin {
  Uint8List? _originalBytes;
  Uint8List? _resultBytes;
  _StyleOption? _selectedStyle;
  bool _isGenerating = false;
  String? _errorMsg;
  bool _showResult = false;
  late AnimationController _shimmerController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  // Outer nav bar height (SizedBox(height: 110) in ClientDashboardScreen)
  static const double _outerNavBarH = 110.0;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.97, end: 1.04).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: source, imageQuality: 85, maxWidth: 1024);
    if (xfile == null) return;
    final bytes = await xfile.readAsBytes();
    setState(() {
      _originalBytes = bytes;
      _resultBytes = null;
      _showResult = false;
      _errorMsg = null;
    });
  }

  Future<void> _generate() async {
    if (_originalBytes == null || _selectedStyle == null) return;
    final canUse = await ref.read(_aiStylistServiceProvider).canUseAi();
    if (!canUse) {
      _showLimitDialog();
      return;
    }
    final lang = context.locale.languageCode;
    setState(() {
      _isGenerating = true;
      _errorMsg = null;
    });
    try {
      final svc = ref.read(_aiStylistServiceProvider);
      final result = await svc.generateStyledImage(
        imageBytes: _originalBytes!,
        stylePrompt: _selectedStyle!.prompt(lang),
        language: lang,
      );
      await svc.incrementUsage();
      ref.invalidate(_canUseAiProvider);
      ref.invalidate(_todayUsageProvider);
      setState(() {
        _resultBytes = result;
        _isGenerating = false;
        _showResult = result != null;
        if (result == null) _errorMsg = 'ai_error_noResult'.tr();
      });
    } catch (e) {
      setState(() {
        _isGenerating = false;
        _errorMsg = 'common_error'.tr();
      });
    }
  }

  void _showLimitDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.timer_outlined, color: AppColors.warning, size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                'ai_limit_title'.tr(),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                'ai_limit_body'.tr(args: [kMonthlyFreeLimit.toString()]),
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              _PromoCodeField(
                onSuccess: () {
                  Navigator.pop(context);
                  ref.invalidate(_canUseAiProvider);
                  ref.invalidate(_hasPromoProvider);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('promo_success'.tr()),
                      backgroundColor: AppColors.success,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    ));
                  }
                },
                svc: ref.read(_aiStylistServiceProvider),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('common_close'.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _downloadResult() async {
    if (_resultBytes == null) return;
    try {
      final tempDir = Directory.systemTemp;
      final file = File('${tempDir.path}/ai_style_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await file.writeAsBytes(_resultBytes!);
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'ai_share_text'.tr(),
      );
    } catch (_) {}
  }

  void _showPromoDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: Container(
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withOpacity(0.06)
                    : Colors.white.withOpacity(0.78),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.12)
                      : Colors.white.withOpacity(0.9),
                  width: 0.6,
                ),
              ),
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkBorder : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF8B5CF6).withOpacity(0.4),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.card_giftcard_rounded,
                        color: Colors.white, size: 36),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'promo_title'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: isDark ? AppColors.darkText : AppColors.lightText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'promo_body'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _PromoCodeField(
                    onSuccess: () {
                      Navigator.pop(ctx);
                      ref.invalidate(_canUseAiProvider);
                      ref.invalidate(_hasPromoProvider);
                      ref.invalidate(_todayUsageProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('promo_success'.tr()),
                          backgroundColor: AppColors.success,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        ));
                      }
                    },
                    svc: ref.read(_aiStylistServiceProvider),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canUseAsync = ref.watch(_canUseAiProvider);
    final usageAsync = ref.watch(_todayUsageProvider);
    final hasPromoAsync = ref.watch(_hasPromoProvider);
    // With extendBody: true on the outer Scaffold, padding.bottom already
    // includes the outer nav bar height. Do NOT add _outerNavBarH separately.
    final navBottom = MediaQuery.of(context).padding.bottom;

    // Height of the sticky generate button area (above outer nav bar)
    const generateAreaH = 78.0; // 12 top + 54 button + 12 bottom
    final totalBottomPad = generateAreaH + navBottom;

    final isEnabled = _originalBytes != null && _selectedStyle != null && !_isGenerating;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      // NO bottomNavigationBar here — we use Stack below to avoid covering outer nav
      body: Stack(
        children: [
          // ── Main scrollable content ──────────────────────────────────────
          CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                expandedHeight: 80,
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  title: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'ai_stylist_title'.tr(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.darkText : AppColors.lightText,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _showPromoDialog,
                        child: hasPromoAsync.when(
                          data: (hasPro) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: hasPro
                                  ? AppColors.success.withOpacity(0.12)
                                  : AppColors.gold.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: hasPro ? AppColors.success : AppColors.gold,
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  hasPro ? Icons.all_inclusive_rounded : Icons.card_giftcard_rounded,
                                  size: 14,
                                  color: hasPro ? AppColors.success : AppColors.gold,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  hasPro ? 'ai_unlimited'.tr() : 'promo_enter'.tr(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: hasPro ? AppColors.success : AppColors.gold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Usage bar
                      usageAsync.when(
                        data: (count) => hasPromoAsync.when(
                          data: (hasPro) => hasPro
                              ? const SizedBox.shrink()
                              : _UsageBar(used: count, total: kMonthlyFreeLimit, isDark: isDark),
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                        ),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 16),

                      // Photo card (compact when no image)
                      _PhotoCard(
                        originalBytes: _originalBytes,
                        resultBytes: _resultBytes,
                        showResult: _showResult,
                        isGenerating: _isGenerating,
                        shimmerController: _shimmerController,
                        isDark: isDark,
                        onPickGallery: () => _pickImage(ImageSource.gallery),
                        onPickCamera: () => _pickImage(ImageSource.camera),
                        onReset: () => setState(() {
                          _showResult = false;
                          _resultBytes = null;
                        }),
                        onDownload: _downloadResult,
                      ),

                      if (_errorMsg != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.error.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(_errorMsg!, style: const TextStyle(color: AppColors.error, fontSize: 13)),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 24),

                      Text(
                        'ai_choose_style'.tr().toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                        ),
                      ),
                      const SizedBox(height: 12),

                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.25,
                        ),
                        itemCount: _styleOptions.length,
                        itemBuilder: (_, i) {
                          final opt = _styleOptions[i];
                          final isSelected = _selectedStyle == opt;
                          return _StyleCard(
                            option: opt,
                            isSelected: isSelected,
                            isDark: isDark,
                            onTap: () => setState(() => _selectedStyle = opt),
                          );
                        },
                      ),

                      // Bottom padding to account for generate button + outer nav bar
                      SizedBox(height: totalBottomPad),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── Full-screen loading overlay ──────────────────────────────────
          if (_isGenerating)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _shimmerController,
                builder: (_, __) => Container(
                  color: (isDark ? AppColors.darkBackground : AppColors.lightBackground)
                      .withOpacity(0.92),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Animated shimmer circle
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment(-1 + _shimmerController.value * 2.5, 0),
                              end: Alignment(1 + _shimmerController.value * 2.5, 0),
                              colors: const [
                                Color(0xFF8B5CF6),
                                Color(0xFF3B82F6),
                                Color(0xFF8B5CF6),
                              ],
                            ),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(20),
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'ai_generating'.tr(),
                          style: TextStyle(
                            color: isDark ? AppColors.darkText : AppColors.lightText,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'ai_generating_sub'.tr(),
                          style: TextStyle(
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // ── Sticky Generate Button (above outer nav bar) ─────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: navBottom,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    (isDark ? AppColors.darkBackground : AppColors.lightBackground).withOpacity(0.0),
                    (isDark ? AppColors.darkBackground : AppColors.lightBackground).withOpacity(0.95),
                    isDark ? AppColors.darkBackground : AppColors.lightBackground,
                  ],
                ),
              ),
              child: AnimatedBuilder(
                animation: _pulseAnim,
                builder: (_, child) => Transform.scale(
                  scale: (isEnabled && !_isGenerating) ? _pulseAnim.value : 1.0,
                  child: child,
                ),
                child: _GenerateButton(
                  isEnabled: isEnabled,
                  isLoading: _isGenerating,
                  canUseAsync: canUseAsync,
                  onTap: _generate,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Style Card ───────────────────────────────────────────────────────────────

class _StyleCard extends StatelessWidget {
  final _StyleOption option;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _StyleCard({
    required this.option,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF8B5CF6)
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: isSelected ? 2 : 0.5,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: const Color(0xFF8B5CF6).withOpacity(0.3), blurRadius: 12, offset: const Offset(0, 4))]
              : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: option.previewUrl,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: isDark ? AppColors.darkCard : AppColors.lightCard,
                  child: const Center(
                    child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                ),
                errorWidget: (_, __, ___) => Container(
                  color: isDark ? AppColors.darkCard : AppColors.lightCard,
                  child: const Icon(Icons.person_rounded, size: 40, color: AppColors.darkTextTertiary),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Colors.black.withOpacity(0.75), Colors.transparent],
                    ),
                  ),
                  child: Text(
                    option.labelKey.tr(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      shadows: const [Shadow(color: Colors.black54, blurRadius: 4)],
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (isSelected)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(color: Color(0xFF8B5CF6), shape: BoxShape.circle),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 14),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Usage Bar ────────────────────────────────────────────────────────────────

class _UsageBar extends StatelessWidget {
  final int used;
  final int total;
  final bool isDark;

  const _UsageBar({required this.used, required this.total, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final remaining = (total - used).clamp(0, total);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_outlined, size: 18, color: AppColors.gold),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ai_daily_uses'.tr(args: [remaining.toString(), total.toString()]),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: remaining / total,
                    minHeight: 4,
                    backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      remaining == 0 ? AppColors.error : AppColors.gold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Photo Card ───────────────────────────────────────────────────────────────

class _PhotoCard extends StatelessWidget {
  final Uint8List? originalBytes;
  final Uint8List? resultBytes;
  final bool showResult;
  final bool isGenerating;
  final AnimationController shimmerController;
  final bool isDark;
  final VoidCallback onPickGallery;
  final VoidCallback onPickCamera;
  final VoidCallback onReset;
  final VoidCallback onDownload;

  const _PhotoCard({
    required this.originalBytes,
    required this.resultBytes,
    required this.showResult,
    required this.isGenerating,
    required this.shimmerController,
    required this.isDark,
    required this.onPickGallery,
    required this.onPickCamera,
    required this.onReset,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final displayBytes = showResult ? resultBytes : originalBytes;

    // Loading state is now handled by the full-screen overlay in parent
    if (isGenerating) return const SizedBox.shrink();

    if (displayBytes != null) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.memory(
              displayBytes,
              width: double.infinity,
              fit: BoxFit.fitWidth,
            ),
          ),
          if (showResult && resultBytes != null)
            Positioned(
              top: 10,
              left: 10,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.success.withOpacity(0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.auto_awesome, color: AppColors.success, size: 14),
                        const SizedBox(width: 4),
                        Text('ai_result'.tr(), style: const TextStyle(color: AppColors.success, fontSize: 12, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            top: 10,
            right: 10,
            child: Row(
              children: showResult
                  ? [
                      _OverlayBtn(icon: Icons.download_rounded, onTap: onDownload, tooltip: 'Yuklab olish'),
                      const SizedBox(width: 6),
                      _OverlayBtn(icon: Icons.refresh_rounded, onTap: onReset, tooltip: 'Yangi foto'),
                    ]
                  : [
                      _OverlayBtn(icon: Icons.photo_library_outlined, onTap: onPickGallery),
                      const SizedBox(width: 6),
                      _OverlayBtn(icon: Icons.camera_alt_outlined, onTap: onPickCamera),
                    ],
            ),
          ),
        ],
      );
    }

    // Empty state – compact size
    return GestureDetector(
      onTap: onPickGallery,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.add_photo_alternate_outlined, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ai_pick_photo'.tr(),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.darkText : AppColors.lightText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'ai_pick_photo_sub'.tr(),
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _PickerChip(icon: Icons.photo_library_outlined, label: 'ai_gallery'.tr(), onTap: onPickGallery, primary: primary),
                      const SizedBox(width: 8),
                      _PickerChip(icon: Icons.camera_alt_outlined, label: 'ai_camera'.tr(), onTap: onPickCamera, primary: primary),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverlayBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  const _OverlayBtn({required this.icon, required this.onTap, this.tooltip});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.45),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 18),
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color primary;

  const _PickerChip({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: primary.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: primary.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: primary),
            const SizedBox(width: 5),
            Text(label, style: TextStyle(fontSize: 12, color: primary, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// ─── Generate Button ──────────────────────────────────────────────────────────

class _GenerateButton extends StatelessWidget {
  final bool isEnabled;
  final bool isLoading;
  final AsyncValue<bool> canUseAsync;
  final VoidCallback onTap;

  const _GenerateButton({
    required this.isEnabled,
    required this.isLoading,
    required this.canUseAsync,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 54,
        decoration: BoxDecoration(
          gradient: isEnabled
              ? const LinearGradient(
                  colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : LinearGradient(colors: [Colors.grey.shade700, Colors.grey.shade600]),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isEnabled
              ? [BoxShadow(color: const Color(0xFF8B5CF6).withOpacity(0.4), blurRadius: 18, offset: const Offset(0, 6))]
              : [],
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'ai_generate'.tr(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// ─── Promo Code Field ─────────────────────────────────────────────────────────

class _PromoCodeField extends StatefulWidget {
  final VoidCallback onSuccess;
  final AiStylistService svc;
  const _PromoCodeField({required this.onSuccess, required this.svc});

  @override
  State<_PromoCodeField> createState() => _PromoCodeFieldState();
}

class _PromoCodeFieldState extends State<_PromoCodeField> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    if (_ctrl.text.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await widget.svc.redeemPromoCode(_ctrl.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (result == 'promo_success') {
      widget.onSuccess();
    } else {
      setState(() => _error = result.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _ctrl,
          textCapitalization: TextCapitalization.characters,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 17,
            letterSpacing: 3,
          ),
          decoration: InputDecoration(
            hintText: 'PROMO • CODE',
            hintStyle: TextStyle(
              letterSpacing: 2,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.lightTextTertiary,
            ),
            errorText: _error,
            filled: true,
            fillColor: isDark
                ? Colors.white.withOpacity(0.05)
                : Colors.black.withOpacity(0.03),
            contentPadding: const EdgeInsets.symmetric(vertical: 18),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: primary.withOpacity(0.25), width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: primary, width: 1.6),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.error, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.error, width: 1.6),
            ),
          ),
        ),
        const SizedBox(height: 16),
        GradientButton(
          text: 'common_confirm'.tr(),
          icon: Icons.redeem_rounded,
          isLoading: _loading,
          onTap: _loading ? null : _apply,
        ),
      ],
    );
  }
}
