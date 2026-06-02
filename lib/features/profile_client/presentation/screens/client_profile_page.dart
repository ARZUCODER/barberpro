import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/core/providers/theme_provider.dart';
import 'package:barberpro/core/providers/user_data_provider.dart';
import 'package:barberpro/core/services/locale_service.dart';
import 'package:barberpro/features/security/presentation/screens/pin_management_screen.dart';
import 'package:barberpro/features/ai_stylist/data/services/ai_stylist_service.dart';
import 'package:barberpro/features/authentication/data/repositories/auth_repository.dart';
import 'package:barberpro/features/authentication/presentation/screens/auth_wrapper.dart';
import 'package:barberpro/features/profile_client/presentation/screens/about_app_screen.dart';
import 'package:barberpro/features/profile_client/presentation/screens/edit_client_profile_screen.dart';
import 'package:barberpro/core/services/money_service.dart';
import 'package:barberpro/features/profile_client/presentation/screens/theme_selection_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ClientProfilePage extends ConsumerWidget {
  const ClientProfilePage({super.key});

  void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "profile_deleteAccountTitle".tr(),
          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.error),
        ),
        content: Text("profile_deleteAccountConfirm".tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text("common_no".tr()),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              if (context.mounted) {
                _deleteAccount(context, ref);
              }
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: Text("common_delete".tr()),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    messenger.showSnackBar(SnackBar(
      content: Text("profile_deleteAccountDeleting".tr()),
      duration: const Duration(seconds: 10),
      behavior: SnackBarBehavior.floating,
    ));

    try {
      await ref.read(authRepositoryProvider).requestAccountDeletion();
      messenger.hideCurrentSnackBar();
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthWrapper()),
        (route) => false,
      );
    } catch (e) {
      messenger.hideCurrentSnackBar();
      final msg = e is Exception ? e.toString().replaceFirst('Exception: ', '') : "common_error".tr();
      messenger.showSnackBar(SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      ));
    }
  }

  void _showPromoDialog(BuildContext context, WidgetRef ref) {
    final svc = AiStylistService(FirebaseFirestore.instance, FirebaseAuth.instance);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              // Gradient icon
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primary.withOpacity(0.8), AppColors.gold],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(color: primary.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6)),
                  ],
                ),
                child: const Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 34),
              ),
              const SizedBox(height: 18),
              Text(
                'promo_title'.tr(),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'promo_body'.tr(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 24),
              _PromoInputRow(
                svc: svc,
                onSuccess: () {
                  Navigator.pop(ctx);
                  ref.invalidate(clientUserProvider);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('promo_success'.tr()),
                    backgroundColor: AppColors.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                  ));
                },
                onCancel: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final langs = [
          ('uz', "O'zbekcha", '🇺🇿'),
          ('en', 'English', '🇬🇧'),
          ('ru', 'Русский', '🇷🇺'),
        ];
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text("clientProfile_language".tr(),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
              const SizedBox(height: 16),
              ...langs.map((l) => ListTile(
                leading: Text(l.$3, style: const TextStyle(fontSize: 28)),
                title: Text(l.$2, style: const TextStyle(fontWeight: FontWeight.w500)),
                trailing: context.locale.languageCode == l.$1
                    ? Icon(Icons.check_circle_rounded, color: Theme.of(ctx).primaryColor)
                    : null,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                onTap: () {
                  LocaleService.change(context, Locale(l.$1));
                  Navigator.of(ctx).pop();
                },
              )),
            ],
          ),
        );
      },
    );
  }

  void _showCurrencyDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final current = ref.read(currencyControllerProvider);
        final items = [
          (AppCurrency.uzs, "O'zbek so'mi", "so'm"),
          (AppCurrency.usd, "AQSh dollari", "\$"),
          (AppCurrency.rub, "Rossiya rubli", "₽"),
        ];
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Text("clientProfile_currency".tr(),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
              const SizedBox(height: 16),
              ...items.map((c) => ListTile(
                    leading: Text(c.$3,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w700)),
                    title: Text('${c.$2} (${c.$1.code})',
                        style: const TextStyle(fontWeight: FontWeight.w500)),
                    trailing: current == c.$1
                        ? Icon(Icons.check_circle_rounded,
                            color: Theme.of(ctx).primaryColor)
                        : null,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    onTap: () {
                      ref
                          .read(currencyControllerProvider.notifier)
                          .setCurrency(c.$1);
                      Navigator.of(ctx).pop();
                    },
                  )),
            ],
          ),
        );
      },
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("clientProfile_logout".tr(),
            style: const TextStyle(fontWeight: FontWeight.w700)),
        content: Text("clientProfile_logoutConfirm".tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text("common_no".tr()),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await ref.read(authRepositoryProvider).signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthWrapper()),
                  (route) => false,
                );
              }
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: Text("clientProfile_logout".tr()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.primaryColor;
    final currentThemeState = ref.watch(themeProvider);
    final clientAsync = ref.watch(clientUserProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: clientAsync.when(
        data: (client) {
          if (client == null) {
            return Center(child: Text("common_error".tr()));
          }
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 310,
                pinned: true,
                backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                flexibleSpace: FlexibleSpaceBar(
                  background: _ProfileHeader(
                    name: client.name,
                    phone: client.phoneNumber,
                    photoUrl: client.photoUrl,
                    bonusCoins: client.bonusCoins,
                    primary: primary,
                    isDark: isDark,
                  ),
                ),
                title: Text(
                  "clientProfile_profile".tr(),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                centerTitle: true,
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // AI Stylist section
                    _SectionLabel(label: "ai_stylist_title".tr().toUpperCase()),
                    const SizedBox(height: 8),
                    _SettingsGroup(
                      isDark: isDark,
                      children: [
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.auto_awesome_outlined,
                          iconColor: const Color(0xFF6A11CB),
                          label: "promo_title".tr(),
                          trailing: client.promoUnlocked
                              ? Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.success.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text('✅ Faol',
                                          style: TextStyle(fontSize: 12, color: AppColors.success, fontWeight: FontWeight.w600)),
                                    ),
                                  ],
                                )
                              : null,
                          onTap: () => _showPromoDialog(context, ref),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Settings section
                    _SectionLabel(label: "clientProfile_settings".tr().toUpperCase()),
                    const SizedBox(height: 8),
                    _SettingsGroup(
                      isDark: isDark,
                      children: [
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.person_outline_rounded,
                          label: "clientProfile_editProfile".tr(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const EditClientProfileScreen()),
                          ),
                        ),
                        _Divider(isDark: isDark),
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.lock_outline_rounded,
                          label: "barberProfile_edit_pin".tr(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const PinManagementScreen()),
                          ),
                        ),
                        _Divider(isDark: isDark),
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.palette_outlined,
                          label: "clientProfile_theme".tr(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ThemeSelectionScreen()),
                          ),
                        ),
                        _Divider(isDark: isDark),
                        _SwitchTile(
                          isDark: isDark,
                          icon: Icons.dark_mode_outlined,
                          label: "clientProfile_darkMode".tr(),
                          value: currentThemeState.themeMode == ThemeMode.dark,
                          onChanged: (v) => ref.read(themeProvider.notifier).setTheme(
                            themeMode: v ? ThemeMode.dark : ThemeMode.light,
                          ),
                          primary: primary,
                        ),
                        _Divider(isDark: isDark),
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.language_outlined,
                          label: "clientProfile_language".tr(),
                          trailing: Text(
                            _langName(context.locale.languageCode),
                            style: TextStyle(
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              fontSize: 14,
                            ),
                          ),
                          onTap: () => _showLanguageDialog(context),
                        ),
                        _Divider(isDark: isDark),
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.payments_outlined,
                          label: "clientProfile_currency".tr(),
                          trailing: Text(
                            ref.watch(currencyControllerProvider).code,
                            style: TextStyle(
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                              fontSize: 14,
                            ),
                          ),
                          onTap: () => _showCurrencyDialog(context, ref),
                        ),
                        _Divider(isDark: isDark),
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.info_outline_rounded,
                          label: "aboutApp_title".tr(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const AboutAppScreen()),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Logout button
                    _SettingsGroup(
                      isDark: isDark,
                      children: [
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.logout_rounded,
                          label: "clientProfile_logout".tr(),
                          iconColor: AppColors.error,
                          labelColor: AppColors.error,
                          showChevron: false,
                          onTap: () => _showLogoutDialog(context, ref),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Danger zone
                    _SettingsGroup(
                      isDark: isDark,
                      children: [
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.delete_forever_outlined,
                          label: "profile_deleteAccount".tr(),
                          iconColor: AppColors.error,
                          labelColor: AppColors.error,
                          showChevron: false,
                          onTap: () => _showDeleteAccountDialog(context, ref),
                        ),
                      ],
                    ),

                    const SizedBox(height: 80),
                  ]),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text("common_error".tr())),
      ),
    );
  }

  String _langName(String code) {
    switch (code) {
      case 'uz': return "O'zbek";
      case 'en': return 'English';
      case 'ru': return 'Русский';
      default: return code;
    }
  }
}

class _ProfileHeader extends StatelessWidget {
  final String? name;
  final String phone;
  final String? photoUrl;
  final int bonusCoins;
  final Color primary;
  final bool isDark;

  const _ProfileHeader({
    required this.name,
    required this.phone,
    required this.photoUrl,
    required this.bonusCoins,
    required this.primary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 50),
            Stack(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppColors.goldGradient,
                    boxShadow: [
                      BoxShadow(
                        color: primary.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: CircleAvatar(
                      backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
                      backgroundImage: photoUrl != null
                          ? CachedNetworkImageProvider(photoUrl!)
                          : null,
                      child: photoUrl == null
                          ? Icon(Icons.person_rounded, size: 40,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)
                          : null,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              name ?? "clientDashboard_hello".tr(),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.darkText : AppColors.lightText,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              phone,
              style: TextStyle(
                fontSize: 15,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 16),
            // Bonus coins badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                gradient: AppColors.goldGradient,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.monetization_on_rounded, color: Colors.black87, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '$bonusCoins ${"profile_bonusCoins".tr()}',
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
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

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
          color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;
  final bool isDark;

  const _SettingsGroup({required this.children, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? trailing;
  final Color? iconColor;
  final Color? labelColor;
  final bool showChevron;

  const _SettingsTile({
    required this.isDark,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.iconColor,
    this.labelColor,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: (iconColor ?? primary).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: iconColor ?? primary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: labelColor ?? (isDark ? AppColors.darkText : AppColors.lightText),
                  ),
                ),
              ),
              if (trailing != null) trailing!,
              if (showChevron) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color primary;

  const _SwitchTile({
    required this.isDark,
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: value
                    ? const Color(0xFF1A1A2E)
                    : const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) =>
                    RotationTransition(turns: anim, child: child),
                child: value
                    ? const Icon(Icons.nightlight_round,
                        key: ValueKey('moon'), size: 18, color: Color(0xFFD4A843))
                    : const Icon(Icons.wb_sunny_rounded,
                        key: ValueKey('sun'), size: 18, color: Color(0xFFFF8C00)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                ),
              ),
            ),
            // Animated pill toggle
            GestureDetector(
              onTap: () => onChanged(!value),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                width: 52,
                height: 28,
                decoration: BoxDecoration(
                  color: value ? primary : (isDark ? AppColors.darkCardSecondary : const Color(0xFFE0E0E0)),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Stack(
                  children: [
                    AnimatedAlign(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.all(3),
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  final bool isDark;
  const _Divider({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 64,
      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
    );
  }
}

class _PromoInputRow extends StatefulWidget {
  final AiStylistService svc;
  final VoidCallback onSuccess;
  final VoidCallback onCancel;
  const _PromoInputRow({required this.svc, required this.onSuccess, required this.onCancel});

  @override
  State<_PromoInputRow> createState() => _PromoInputRowState();
}

class _PromoInputRowState extends State<_PromoInputRow> {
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
    setState(() { _loading = true; _error = null; });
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
    final primary = Theme.of(context).primaryColor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _ctrl,
          textCapitalization: TextCapitalization.characters,
          style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.2),
          decoration: InputDecoration(
            hintText: 'PROMO-CODE',
            prefixIcon: const Icon(Icons.confirmation_number_outlined),
            errorText: _error,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: primary.withOpacity(0.3)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: primary, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _loading ? null : widget.onCancel,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text('common_cancel'.tr(), style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: _loading ? null : _apply,
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _loading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text('common_confirm'.tr(), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
