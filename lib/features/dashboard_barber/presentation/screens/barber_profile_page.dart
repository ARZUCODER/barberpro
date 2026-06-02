import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/core/providers/theme_provider.dart';
import 'package:barberpro/core/providers/user_data_provider.dart';
import 'package:barberpro/core/services/locale_service.dart';
import 'package:barberpro/core/services/money_service.dart';
import 'package:barberpro/features/authentication/data/repositories/auth_repository.dart';
import 'package:barberpro/features/authentication/presentation/screens/auth_wrapper.dart';
import 'package:barberpro/features/barber_portfolio/presentation/screens/edit_portfolio_screen.dart';
import 'package:barberpro/features/barber_premium/presentation/screens/badge_selection_screen.dart';
import 'package:barberpro/features/barber_premium/presentation/screens/background_selection_screen.dart';
import 'package:barberpro/features/barber_services/presentation/screens/edit_services_screen.dart';
import 'package:barberpro/features/barber_setup/presentation/screens/edit_work_hours_screen.dart';
import 'package:barberpro/features/dashboard_barber/presentation/screens/barber_my_reviews_screen.dart';
import 'package:barberpro/features/dashboard_barber/presentation/screens/barber_statistics_screen.dart';
import 'package:barberpro/features/dashboard_barber/presentation/screens/edit_barber_profile_screen.dart';
import 'package:barberpro/features/dashboard_barber/presentation/screens/edit_location_screen.dart';
import 'package:barberpro/features/profile_client/presentation/screens/about_app_screen.dart';
import 'package:barberpro/features/profile_client/presentation/screens/theme_selection_screen.dart';
import 'package:barberpro/features/security/presentation/screens/pin_management_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BarberProfilePage extends ConsumerWidget {
  const BarberProfilePage({super.key});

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
              if (context.mounted) _deleteAccount(context, ref);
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
    final barberAsync = ref.watch(barberUserProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: barberAsync.when(
        data: (barber) {
          if (barber == null) {
            return Center(child: Text("common_userNotFound".tr()));
          }
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                flexibleSpace: FlexibleSpaceBar(
                  background: _BarberProfileHeader(
                    name: barber.name,
                    phone: barber.phoneNumber,
                    shopName: barber.shopName,
                    photoUrl: barber.photoUrl,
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
                    // Personal section
                    _SectionLabel(label: "barberProfile_edit_personal".tr().toUpperCase()),
                    const SizedBox(height: 8),
                    _SettingsGroup(
                      isDark: isDark,
                      children: [
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.person_outline_rounded,
                          label: "barberProfile_edit_personal".tr(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const EditBarberProfileScreen()),
                          ),
                        ),
                        _Divider(isDark: isDark),
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.location_on_outlined,
                          label: "barberProfile_edit_address".tr(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const EditLocationScreen()),
                          ),
                        ),
                        _Divider(isDark: isDark),
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.bar_chart_rounded,
                          label: "barberProfile_myStats".tr(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const BarberStatisticsScreen()),
                          ),
                        ),
                        _Divider(isDark: isDark),
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.star_outline_rounded,
                          label: "barberProfile_myReviews".tr(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const BarberMyReviewsScreen()),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Work section
                    _SectionLabel(label: "barberProfile_edit_work".tr().toUpperCase()),
                    const SizedBox(height: 8),
                    _SettingsGroup(
                      isDark: isDark,
                      children: [
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.content_cut_rounded,
                          label: "barberProfile_edit_services".tr(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const EditServicesScreen()),
                          ),
                        ),
                        _Divider(isDark: isDark),
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.access_time_rounded,
                          label: "barberProfile_edit_workHours".tr(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const EditWorkHoursScreen()),
                          ),
                        ),
                        _Divider(isDark: isDark),
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.collections_bookmark_outlined,
                          label: "barberProfile_edit_portfolio".tr(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const EditPortfolioScreen()),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Premium section
                    _SectionLabel(label: "barberProfile_premiumSettings".tr().toUpperCase()),
                    const SizedBox(height: 8),
                    _SettingsGroup(
                      isDark: isDark,
                      children: [
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.verified_outlined,
                          label: "barberProfile_badge".tr(),
                          iconColor: AppColors.gold,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const BadgeSelectionScreen()),
                          ),
                        ),
                        _Divider(isDark: isDark),
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.image_outlined,
                          label: "barberProfile_background".tr(),
                          iconColor: AppColors.gold,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const BackgroundSelectionScreen()),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // App settings section
                    _SectionLabel(label: "barberProfile_edit_security".tr().toUpperCase()),
                    const SizedBox(height: 8),
                    _SettingsGroup(
                      isDark: isDark,
                      children: [
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.pin_outlined,
                          label: "barberProfile_edit_pin".tr(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const PinManagementScreen()),
                          ),
                        ),
                        _Divider(isDark: isDark),
                        _SettingsTile(
                          isDark: isDark,
                          icon: Icons.palette_outlined,
                          label: "barberProfile_theme".tr(),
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
                          label: "barberProfile_aboutApp".tr(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const AboutAppScreen()),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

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

class _BarberProfileHeader extends StatelessWidget {
  final String? name;
  final String phone;
  final String? shopName;
  final String? photoUrl;
  final Color primary;
  final bool isDark;

  const _BarberProfileHeader({
    required this.name,
    required this.phone,
    required this.shopName,
    required this.photoUrl,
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
                  width: 92,
                  height: 92,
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
                          ? Icon(Icons.person_rounded, size: 42,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)
                          : null,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      gradient: AppColors.goldGradient,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
                        width: 2,
                      ),
                    ),
                    child: const Icon(Icons.content_cut_rounded, size: 13, color: Colors.black87),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              name ?? "barberProfile_unknown".tr(),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: isDark ? AppColors.darkText : AppColors.lightText,
              ),
            ),
            if (shopName != null && shopName!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                shopName!,
                style: TextStyle(
                  fontSize: 15,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              phone,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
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
                color: value ? const Color(0xFF1A1A2E) : const Color(0xFFFFF8E1),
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
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              width: 52,
              height: 28,
              decoration: BoxDecoration(
                color: value
                    ? primary
                    : (isDark
                        ? AppColors.darkCardSecondary
                        : const Color(0xFFE0E0E0)),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Stack(
                children: [
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    alignment:
                        value ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.all(3),
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black26,
                              blurRadius: 4,
                              offset: Offset(0, 2)),
                        ],
                      ),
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
