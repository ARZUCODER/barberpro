import 'dart:ui';
import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/features/ai_stylist/presentation/screens/ai_stylist_screen.dart';
import 'package:barberpro/features/bookings_client/presentation/screens/client_bookings_page.dart';
import 'package:barberpro/features/dashboard_client/presentation/providers/dashboard_provider.dart';
import 'package:barberpro/features/home_client/presentation/screens/client_home_page.dart';
import 'package:barberpro/features/home_client/presentation/screens/client_map_page.dart';
import 'package:barberpro/features/profile_client/presentation/screens/client_profile_page.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ClientDashboardScreen extends ConsumerWidget {
  const ClientDashboardScreen({super.key});

  static const List<Widget> _pages = [
    ClientHomePage(),
    ClientMapPage(),
    AiStylistScreen(),
    ClientBookingsPage(),
    ClientProfilePage(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(clientDashboardProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: _pages,
      ),
      extendBody: true,
      bottomNavigationBar: _LiquidNavBar(
        selectedIndex: selectedIndex,
        onTap: (i) => ref.read(clientDashboardProvider.notifier).state = i,
        isDark: isDark,
      ),
    );
  }
}

class _LiquidNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final bool isDark;

  const _LiquidNavBar({
    required this.selectedIndex,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return SizedBox(
      height: 110,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Container(
                    height: 70,
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.black.withOpacity(0.78)
                          : Colors.white.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.10)
                            : Colors.white.withOpacity(0.9),
                        width: 0.8,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? Colors.black.withOpacity(0.5)
                              : Colors.black.withOpacity(0.12),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        _NavItem(
                          icon: Icons.home_outlined,
                          activeIcon: Icons.home_rounded,
                          label: "clientDashboard_navHome".tr(),
                          isSelected: selectedIndex == 0,
                          onTap: () => onTap(0),
                          primary: primary,
                          isDark: isDark,
                        ),
                        _NavItem(
                          icon: Icons.map_outlined,
                          activeIcon: Icons.map_rounded,
                          label: "clientDashboard_navMap".tr(),
                          isSelected: selectedIndex == 1,
                          onTap: () => onTap(1),
                          primary: primary,
                          isDark: isDark,
                        ),
                        const Expanded(child: SizedBox()),
                        _NavItem(
                          icon: Icons.calendar_today_outlined,
                          activeIcon: Icons.calendar_today_rounded,
                          label: "clientDashboard_navBookings".tr(),
                          isSelected: selectedIndex == 3,
                          onTap: () => onTap(3),
                          primary: primary,
                          isDark: isDark,
                        ),
                        _NavItem(
                          icon: Icons.person_outline_rounded,
                          activeIcon: Icons.person_rounded,
                          label: "clientDashboard_navProfile".tr(),
                          isSelected: selectedIndex == 4,
                          onTap: () => onTap(4),
                          primary: primary,
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 30,
            child: GestureDetector(
              onTap: () => onTap(2),
              child: _AiCenterButton(isSelected: selectedIndex == 2),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiCenterButton extends StatefulWidget {
  final bool isSelected;
  const _AiCenterButton({required this.isSelected});

  @override
  State<_AiCenterButton> createState() => _AiCenterButtonState();
}

class _AiCenterButtonState extends State<_AiCenterButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _pulseAnim = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    if (!widget.isSelected) _pulseCtrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_AiCenterButton old) {
    super.didUpdateWidget(old);
    if (widget.isSelected != old.isSelected) {
      if (widget.isSelected) {
        _pulseCtrl.stop();
        _pulseCtrl.animateTo(0);
      } else {
        _pulseCtrl.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (_, child) => Transform.scale(
        scale: widget.isSelected ? 1.0 : _pulseAnim.value,
        child: child,
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        width: widget.isSelected ? 64 : 58,
        height: widget.isSelected ? 64 : 58,
        decoration: BoxDecoration(
          gradient: widget.isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF8B5CF6), Color(0xFF3B82F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : const LinearGradient(
                  colors: [Color(0xFFEC4899), Color(0xFF8B5CF6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: widget.isSelected
                  ? const Color(0xFF8B5CF6).withOpacity(0.5)
                  : const Color(0xFFEC4899).withOpacity(0.4),
              blurRadius: widget.isSelected ? 20 : 16,
              spreadRadius: widget.isSelected ? 0 : 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white,
              size: widget.isSelected ? 26 : 22,
            ),
            const SizedBox(height: 1),
            const Text(
              'AI',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final Color primary;
  final bool isDark;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.primary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: isSelected ? primary.withOpacity(0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isSelected ? activeIcon : icon,
                size: 22,
                color: isSelected
                    ? primary
                    : isDark
                        ? Colors.white.withOpacity(0.55)
                        : AppColors.lightTextTertiary,
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                color: isSelected
                    ? primary
                    : isDark
                        ? Colors.white.withOpacity(0.55)
                        : AppColors.lightTextTertiary,
              ),
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}
