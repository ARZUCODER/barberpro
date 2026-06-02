import 'dart:ui';
import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/features/admin/presentation/screens/admin_barbers_screen.dart';
import 'package:barberpro/features/admin/presentation/screens/admin_bookings_screen.dart';
import 'package:barberpro/features/admin/presentation/screens/admin_clients_screen.dart';
import 'package:barberpro/features/admin/presentation/screens/admin_dashboard_screen.dart';
import 'package:barberpro/features/admin/presentation/screens/admin_notification_screen.dart';
import 'package:barberpro/features/admin/presentation/screens/admin_promo_codes_screen.dart';
import 'package:barberpro/features/admin/presentation/screens/admin_settings_screen.dart';
import 'package:barberpro/features/authentication/data/repositories/auth_repository.dart';
import 'package:barberpro/features/authentication/presentation/screens/auth_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminLayout extends ConsumerStatefulWidget {
  const AdminLayout({super.key});

  @override
  ConsumerState<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends ConsumerState<AdminLayout> {
  int _selectedIndex = 0;

  final List<_AdminNavItem> _navItems = const [
    _AdminNavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard_rounded, label: 'Dashboard'),
    _AdminNavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Mijozlar'),
    _AdminNavItem(icon: Icons.content_cut_outlined, activeIcon: Icons.content_cut_rounded, label: 'Sartaroshlar'),
    _AdminNavItem(icon: Icons.calendar_month_outlined, activeIcon: Icons.calendar_month_rounded, label: 'Buyurtmalar'),
    _AdminNavItem(icon: Icons.confirmation_number_outlined, activeIcon: Icons.confirmation_number_rounded, label: 'Promokod'),
    _AdminNavItem(icon: Icons.notifications_outlined, activeIcon: Icons.notifications_rounded, label: 'Xabar'),
    _AdminNavItem(icon: Icons.settings_outlined, activeIcon: Icons.settings_rounded, label: 'Sozlamalar'),
  ];

  final List<Widget> _screens = const [
    AdminDashboardScreen(),
    AdminClientsScreen(),
    AdminBarbersScreen(),
    AdminBookingsScreen(),
    AdminPromoCodesScreen(),
    AdminNotificationScreen(),
    AdminSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;
    final isCompact = size.width < 600;

    if (isCompact) {
      return _MobileAdminLayout(
        selectedIndex: _selectedIndex,
        onSelect: (i) => setState(() => _selectedIndex = i),
        navItems: _navItems,
        screens: _screens,
        onLogout: _logout,
      );
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Row(
        children: [
          _AdminSidebar(
            selectedIndex: _selectedIndex,
            navItems: _navItems,
            onSelect: (i) => setState(() => _selectedIndex = i),
            isDark: isDark,
            onLogout: _logout,
          ),
          Expanded(
            child: _screens[_selectedIndex],
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    await ref.read(authRepositoryProvider).signOut();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthWrapper()),
        (route) => false,
      );
    }
  }
}

class _AdminNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _AdminNavItem({required this.icon, required this.activeIcon, required this.label});
}

class _AdminSidebar extends StatelessWidget {
  final int selectedIndex;
  final List<_AdminNavItem> navItems;
  final ValueChanged<int> onSelect;
  final bool isDark;
  final VoidCallback onLogout;

  const _AdminSidebar({
    required this.selectedIndex,
    required this.navItems,
    required this.onSelect,
    required this.isDark,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: 200,
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : Colors.white.withOpacity(0.7),
            border: Border(
              right: BorderSide(
                color: isDark ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.8),
                width: 0.5,
              ),
            ),
          ),
          child: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: AppColors.goldGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.admin_panel_settings_rounded, color: Colors.black, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ADMIN',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                              color: isDark ? AppColors.darkText : AppColors.lightText,
                            ),
                          ),
                          Text(
                            'BarberPro',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Divider(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    thickness: 0.5,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 8),

                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    itemCount: navItems.length,
                    itemBuilder: (_, i) {
                      final item = navItems[i];
                      final isSelected = selectedIndex == i;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 2),
                        child: InkWell(
                          onTap: () => onSelect(i),
                          borderRadius: BorderRadius.circular(12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.gold.withOpacity(0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected ? item.activeIcon : item.icon,
                                  size: 20,
                                  color: isSelected
                                      ? AppColors.gold
                                      : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  item.label,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                                    color: isSelected
                                        ? AppColors.gold
                                        : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(12),
                  child: InkWell(
                    onTap: onLogout,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          const Icon(Icons.logout_rounded, size: 20, color: AppColors.error),
                          const SizedBox(width: 10),
                          Text(
                            'Chiqish',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileAdminLayout extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final List<_AdminNavItem> navItems;
  final List<Widget> screens;
  final VoidCallback onLogout;

  const _MobileAdminLayout({
    required this.selectedIndex,
    required this.onSelect,
    required this.navItems,
    required this.screens,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(navItems[selectedIndex].label),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.error),
            onPressed: onLogout,
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(gradient: AppColors.goldGradient),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: const [
                  Icon(Icons.admin_panel_settings_rounded, color: Colors.black, size: 36),
                  SizedBox(height: 8),
                  Text('ADMIN PANEL', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                ],
              ),
            ),
            ...navItems.asMap().entries.map((e) => ListTile(
              leading: Icon(e.value.icon),
              title: Text(e.value.label),
              selected: selectedIndex == e.key,
              onTap: () {
                onSelect(e.key);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
      body: screens[selectedIndex],
    );
  }
}
