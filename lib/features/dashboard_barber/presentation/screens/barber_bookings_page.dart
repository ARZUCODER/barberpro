import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/data/models/booking_model.dart';
import 'package:barberpro/features/dashboard_barber/presentation/providers/barber_dashboard_provider.dart';
import 'package:barberpro/features/dashboard_barber/presentation/widgets/booking_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

class BarberBookingsPage extends ConsumerStatefulWidget {
  const BarberBookingsPage({super.key});

  @override
  ConsumerState<BarberBookingsPage> createState() => _BarberBookingsPageState();
}

class _BarberBookingsPageState extends ConsumerState<BarberBookingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).primaryColor;
    final bookingsAsync = ref.watch(barberBookingsProvider);

    int pendingCount = 0;
    int confirmedCount = 0;
    bookingsAsync.whenData((list) {
      pendingCount = list.where((b) => b.status == BookingStatus.pending).length;
      confirmedCount = list.where((b) => b.status == BookingStatus.confirmed).length;
    });

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        title: Text(
          "barberDashboard_allBookings".tr(),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(58),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 0.5,
                ),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                dividerColor: Colors.transparent,
                labelColor: Colors.black,
                unselectedLabelColor: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                unselectedLabelStyle:
                    const TextStyle(fontWeight: FontWeight.w400, fontSize: 12),
                padding: const EdgeInsets.all(3),
                tabs: [
                  _BadgeTab(
                    label: "barberDashboard_pending".tr(),
                    count: pendingCount,
                    isSelected: _tabController.index == 0,
                  ),
                  _BadgeTab(
                    label: "barberDashboard_confirmed".tr(),
                    count: confirmedCount,
                    isSelected: _tabController.index == 1,
                  ),
                  Tab(text: "barberBookings_history".tr()),
                ],
              ),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _BookingsListView(status: BookingStatus.pending, isDark: isDark),
          _BookingsListView(status: BookingStatus.confirmed, isDark: isDark),
          _BookingsListView(status: null, isDark: isDark),
        ],
      ),
    );
  }
}

class _BadgeTab extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;

  const _BadgeTab({
    required this.label,
    required this.count,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
          if (count > 0) ...[
            const SizedBox(width: 5),
            Container(
              constraints: const BoxConstraints(minWidth: 18),
              height: 18,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.black.withOpacity(0.3)
                    : AppColors.error,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Center(
                child: Text(
                  count > 99 ? '99+' : count.toString(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _BookingsListView extends ConsumerWidget {
  final BookingStatus? status;
  final bool isDark;

  const _BookingsListView({this.status, required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(barberBookingsProvider);

    return RefreshIndicator(
      color: Theme.of(context).primaryColor,
      onRefresh: () async {
        ref.invalidate(barberBookingsProvider);
        await ref.read(barberBookingsProvider.future);
      },
      child: bookingsAsync.when(
        data: (bookings) {
          final filtered = status != null
              ? bookings.where((b) => b.status == status).toList()
              : bookings
                  .where((b) =>
                      b.status == BookingStatus.completed ||
                      b.status == BookingStatus.cancelled ||
                      b.status == BookingStatus.cancelledByBarber)
                  .toList();

          if (filtered.isEmpty) {
            return _EmptyState(
              isDark: isDark,
              isHistory: status == null,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: filtered.length,
            itemBuilder: (context, index) => BookingCard(booking: filtered[index]),
          );
        },
        loading: () => _LoadingShimmer(isDark: isDark),
        error: (e, s) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.error),
              const SizedBox(height: 12),
              Text("common_error".tr(), style: const TextStyle(color: AppColors.error)),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isDark;
  final bool isHistory;
  const _EmptyState({required this.isDark, required this.isHistory});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                width: 0.5,
              ),
            ),
            child: Icon(
              isHistory ? Icons.history_rounded : Icons.event_busy_rounded,
              size: 36,
              color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "common_noData".tr(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkText : AppColors.lightText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isHistory
                ? "barberBookings_noHistorySubtitle".tr()
                : "barberBookings_noBookingsSubtitle".tr(),
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _LoadingShimmer extends StatelessWidget {
  final bool isDark;
  const _LoadingShimmer({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 4,
        itemBuilder: (_, i) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 130,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
