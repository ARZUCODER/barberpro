import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/data/models/booking_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const int _kPageSize = 20;

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  String _searchQuery = '';
  String _statusFilter = 'all';
  int _currentPage = 1;
  final _db = FirebaseFirestore.instance;

  static const _statuses = ['all', 'pending', 'confirmed', 'completed', 'cancelled'];
  static const _statusLabels = {
    'all': 'Barchasi',
    'pending': 'Kutmoqda',
    'confirmed': 'Tasdiqlangan',
    'completed': 'Yakunlangan',
    'cancelled': 'Bekor qilingan',
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        title: const Text('Buyurtmalar', style: TextStyle(fontWeight: FontWeight.w700)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Mijoz yoki sartarosh ismi bo\'yicha...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  onChanged: (val) => setState(() {
                    _searchQuery = val.toLowerCase();
                    _currentPage = 1;
                  }),
                ),
              ),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  itemCount: _statuses.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final s = _statuses[i];
                    final isSelected = _statusFilter == s;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _statusFilter = s;
                        _currentPage = 1;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.gold : (isDark ? AppColors.darkCard : AppColors.lightCard),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? AppColors.gold : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                          ),
                        ),
                        child: Text(
                          _statusLabels[s] ?? s,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.black : (isDark ? AppColors.darkText : AppColors.lightText),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _db
            .collection('bookings')
            .orderBy('createdAt', descending: true)
            .limit(500)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Xatolik: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var bookings = <BookingModel>[];
          for (final doc in snapshot.data!.docs) {
            try {
              bookings.add(BookingModel.fromMap(doc.data() as Map<String, dynamic>));
            } catch (_) {}
          }

          if (_statusFilter != 'all') {
            bookings = bookings.where((b) => b.status.name == _statusFilter).toList();
          }

          if (_searchQuery.isNotEmpty) {
            bookings = bookings.where((b) =>
              (b.clientName?.toLowerCase().contains(_searchQuery) ?? false) ||
              (b.barberName?.toLowerCase().contains(_searchQuery) ?? false) ||
              (b.barberShopName?.toLowerCase().contains(_searchQuery) ?? false) ||
              (b.clientPhoneNumber?.contains(_searchQuery) ?? false),
            ).toList();
          }

          if (bookings.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.calendar_month_outlined, size: 64, color: AppColors.gold.withOpacity(0.5)),
                  const SizedBox(height: 16),
                  const Text('Buyurtmalar topilmadi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }

          final totalPages = (bookings.length / _kPageSize).ceil();
          final safeCurrentPage = _currentPage.clamp(1, totalPages);
          final pageBookings = bookings
              .skip((safeCurrentPage - 1) * _kPageSize)
              .take(_kPageSize)
              .toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    Text(
                      'Jami: ${bookings.length} ta buyurtma',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: pageBookings.length,
                  itemBuilder: (context, index) {
                    final globalIndex = (safeCurrentPage - 1) * _kPageSize + index + 1;
                    return _BookingCard(
                      booking: pageBookings[index],
                      isDark: isDark,
                      rowNumber: globalIndex,
                    );
                  },
                ),
              ),
              if (totalPages > 1)
                _PaginationBar(
                  currentPage: safeCurrentPage,
                  totalPages: totalPages,
                  isDark: isDark,
                  onPageChanged: (p) => setState(() => _currentPage = p),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final BookingModel booking;
  final bool isDark;
  final int rowNumber;

  const _BookingCard({
    required this.booking,
    required this.isDark,
    required this.rowNumber,
  });

  Color _statusColor(BookingStatus s) {
    switch (s) {
      case BookingStatus.completed:
        return const Color(0xFF22C55E);
      case BookingStatus.confirmed:
        return AppColors.gold;
      case BookingStatus.cancelled:
      case BookingStatus.cancelledByBarber:
        return AppColors.error;
      case BookingStatus.pending:
        return Colors.blueAccent;
    }
  }

  String _statusLabel(BookingStatus s) {
    switch (s) {
      case BookingStatus.completed:
        return 'Yakunlangan';
      case BookingStatus.confirmed:
        return 'Tasdiqlangan';
      case BookingStatus.cancelled:
        return 'Bekor qilingan';
      case BookingStatus.cancelledByBarber:
        return 'Sartarosh bekor qildi';
      case BookingStatus.pending:
        return 'Kutmoqda';
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat('dd.MM.yyyy HH:mm');
    final statusColor = _statusColor(booking.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            alignment: Alignment.center,
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              '$rowNumber',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          booking.clientName ?? "Noma'lum mijoz",
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: statusColor.withOpacity(0.3)),
                        ),
                        child: Text(
                          _statusLabel(booking.status),
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: statusColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.content_cut_rounded, size: 13,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          booking.barberShopName ?? booking.barberName ?? "Noma'lum sartarosh",
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.access_time_rounded, size: 13,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                      const SizedBox(width: 4),
                      Text(
                        dateFmt.format(booking.dateTime),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${NumberFormat('#,###').format(booking.totalPrice)} so\'m',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaginationBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final bool isDark;
  final ValueChanged<int> onPageChanged;

  const _PaginationBar({
    required this.currentPage,
    required this.totalPages,
    required this.isDark,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final pages = _visiblePages();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 0.5,
          ),
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _PageBtn(
            icon: Icons.chevron_left_rounded,
            enabled: currentPage > 1,
            isDark: isDark,
            onTap: () => onPageChanged(currentPage - 1),
          ),
          const SizedBox(width: 4),
          ...pages.map((p) => p == -1
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text('...', style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                )
              : _PageNumBtn(
                  page: p,
                  isActive: p == currentPage,
                  isDark: isDark,
                  onTap: () => onPageChanged(p),
                )),
          const SizedBox(width: 4),
          _PageBtn(
            icon: Icons.chevron_right_rounded,
            enabled: currentPage < totalPages,
            isDark: isDark,
            onTap: () => onPageChanged(currentPage + 1),
          ),
        ],
        ),
      ),
    );
  }

  List<int> _visiblePages() {
    if (totalPages <= 7) {
      return List.generate(totalPages, (i) => i + 1);
    }
    final pages = <int>[];
    pages.add(1);
    if (currentPage > 3) pages.add(-1);
    for (int p = (currentPage - 1).clamp(2, totalPages - 1);
        p <= (currentPage + 1).clamp(2, totalPages - 1);
        p++) {
      pages.add(p);
    }
    if (currentPage < totalPages - 2) pages.add(-1);
    pages.add(totalPages);
    return pages;
  }
}

class _PageBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final bool isDark;
  final VoidCallback onTap;

  const _PageBtn({required this.icon, required this.enabled, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: enabled ? AppColors.gold.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: enabled
                ? AppColors.gold.withOpacity(0.3)
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled
              ? AppColors.gold
              : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
        ),
      ),
    );
  }
}

class _PageNumBtn extends StatelessWidget {
  final int page;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  const _PageNumBtn({required this.page, required this.isActive, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: isActive ? AppColors.gold : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive
                ? AppColors.gold
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
        ),
        child: Center(
          child: Text(
            '$page',
            style: TextStyle(
              fontSize: 13,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive
                  ? Colors.black
                  : (isDark ? AppColors.darkText : AppColors.lightText),
            ),
          ),
        ),
      ),
    );
  }
}
