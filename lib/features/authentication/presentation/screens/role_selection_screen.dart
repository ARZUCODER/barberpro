import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/data/models/user_model.dart';
import 'package:barberpro/features/authentication/presentation/screens/user_details_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class RoleSelectionScreen extends StatelessWidget {
  final String? phoneNumber;
  const RoleSelectionScreen({super.key, this.phoneNumber});

  void _onRoleSelected(BuildContext context, UserRole role) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UserDetailsScreen(
          selectedRole: role,
          phoneNumber: phoneNumber,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),

              // Icon
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.gold.withOpacity(0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(Icons.content_cut_rounded,
                    color: Colors.black87, size: 32),
              ),
              const SizedBox(height: 24),
              Text(
                "auth_roleSelectionTitle".tr(),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                "auth_roleSelectionSubtitle".tr(),
                style: TextStyle(
                  fontSize: 15,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 48),

              _RoleCard(
                isDark: isDark,
                primary: primary,
                icon: Icons.person_rounded,
                title: "auth_roleClient".tr(),
                subtitle: "auth_roleClientSubtitle".tr(),
                gradient: LinearGradient(
                  colors: [primary.withOpacity(0.08), primary.withOpacity(0.04)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                iconColor: primary,
                onTap: () => _onRoleSelected(context, UserRole.client),
              ),
              const SizedBox(height: 16),
              _RoleCard(
                isDark: isDark,
                primary: primary,
                icon: Icons.content_cut_rounded,
                title: "auth_roleBarber".tr(),
                subtitle: "auth_roleBarberSubtitle".tr(),
                gradient: AppColors.goldGradient,
                iconColor: Colors.black87,
                onTap: () => _onRoleSelected(context, UserRole.barber),
                isGold: true,
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final IconData icon;
  final String title;
  final String subtitle;
  final LinearGradient gradient;
  final Color iconColor;
  final VoidCallback onTap;
  final bool isGold;

  const _RoleCard({
    required this.isDark,
    required this.primary,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.iconColor,
    required this.onTap,
    this.isGold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: isGold ? gradient : null,
            color: isGold ? null : (isDark ? AppColors.darkCard : AppColors.lightCard),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isGold
                  ? Colors.transparent
                  : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
              width: 0.5,
            ),
            boxShadow: isGold
                ? [
                    BoxShadow(
                      color: AppColors.gold.withOpacity(0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isGold
                      ? Colors.black.withOpacity(0.12)
                      : primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: iconColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: isGold
                            ? Colors.black87
                            : (isDark ? AppColors.darkText : AppColors.lightText),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: isGold
                            ? Colors.black54
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: isGold ? Colors.black54 : (isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
