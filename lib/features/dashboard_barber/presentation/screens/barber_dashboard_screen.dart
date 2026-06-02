import 'dart:ui';
import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/data/models/booking_model.dart';
import 'package:barberpro/features/dashboard_barber/presentation/providers/barber_dashboard_provider.dart';
import 'package:barberpro/features/dashboard_barber/presentation/screens/barber_bookings_page.dart';
import 'package:barberpro/features/dashboard_barber/presentation/screens/barber_profile_page.dart';
import 'package:barberpro/features/dashboard_barber/presentation/screens/barber_today_page.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BarberDashboardScreen extends ConsumerStatefulWidget {
  const BarberDashboardScreen({super.key});

  @override
  ConsumerState<BarberDashboardScreen> createState() => _BarberDashboardScreenState();
}

class _BarberDashboardScreenState extends ConsumerState<BarberDashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    BarberTodayPage(),
    BarberBookingsPage(),
    BarberProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bookingsAsync = ref.watch(barberBookingsProvider);

    int pendingCount = 0;
    bookingsAsync.whenData((list) {
      pendingCount = list.where((b) => b.status == BookingStatus.pending).length;
    });

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      extendBody: true,
      bottomNavigationBar: _BarberNavBar(
        selectedIndex: _selectedIndex,
        pendingBadge: pendingCount,
        onTap: (i) => setState(() => _selectedIndex = i),
        isDark: isDark,
      ),
    );
  }
}

class _BarberNavBar extends ConsumerWidget {
  final int selectedIndex;
  final int pendingBadge;
  final ValueChanged<int> onTap;
  final bool isDark;

  const _BarberNavBar({
    required this.selectedIndex,
    required this.pendingBadge,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primary = Theme.of(context).primaryColor;

    return Container(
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
                  icon: Icons.today_outlined,
                  activeIcon: Icons.today_rounded,
                  label: "barberDashboard_navToday".tr(),
                  isSelected: selectedIndex == 0,
                  onTap: () => onTap(0),
                  primary: primary,
                  isDark: isDark,
                ),
                // Bookings tab WITH badge
                _NavItemBadge(
                  icon: Icons.calendar_month_outlined,
                  activeIcon: Icons.calendar_month_rounded,
                  label: "barberDashboard_allBookings".tr(),
                  isSelected: selectedIndex == 1,
                  badge: pendingBadge,
                  onTap: () => onTap(1),
                  primary: primary,
                  isDark: isDark,
                ),
                _NavItem(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: "barberDashboard_navProfile".tr(),
                  isSelected: selectedIndex == 2,
                  onTap: () => onTap(2),
                  primary: primary,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Nav item with notification badge ────────────────────────────────────────

class _NavItemBadge extends StatefulWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final int badge;
  final VoidCallback onTap;
  final Color primary;
  final bool isDark;

  const _NavItemBadge({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.badge,
    required this.onTap,
    required this.primary,
    required this.isDark,
  });

  @override
  State<_NavItemBadge> createState() => _NavItemBadgeState();
}

class _NavItemBadgeState extends State<_NavItemBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
    if (widget.badge > 0 && !widget.isSelected) {
      _pulseCtrl.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(_NavItemBadge old) {
    super.didUpdateWidget(old);
    if (widget.badge > 0 && !widget.isSelected) {
      if (!_pulseCtrl.isAnimating) _pulseCtrl.repeat(reverse: true);
    } else {
      _pulseCtrl.stop();
      _pulseCtrl.reset();
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: widget.isSelected
                        ? widget.primary.withOpacity(0.15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    widget.isSelected ? widget.activeIcon : widget.icon,
                    size: 22,
                    color: widget.isSelected
                        ? widget.primary
                        : widget.isDark
                            ? Colors.white.withOpacity(0.55)
                            : AppColors.lightTextTertiary,
                  ),
                ),
                // Badge
                if (widget.badge > 0 && !widget.isSelected)
                  Positioned(
                    right: 6,
                    top: 0,
                    child: AnimatedBuilder(
                      animation: _pulseAnim,
                      builder: (_, child) => Transform.scale(
                        scale: _pulseAnim.value,
                        child: child,
                      ),
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x55FF3B30),
                              blurRadius: 6,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            widget.badge > 9 ? '9+' : '${widget.badge}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontSize: 10,
                fontWeight: widget.isSelected ? FontWeight.w700 : FontWeight.w400,
                color: widget.isSelected
                    ? widget.primary
                    : widget.isDark
                        ? Colors.white.withOpacity(0.55)
                        : AppColors.lightTextTertiary,
              ),
              child: Text(widget.label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Standard nav item ────────────────────────────────────────────────────────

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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? primary.withOpacity(0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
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
