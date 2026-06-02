import 'package:barberpro/core/services/money_service.dart';
import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/data/models/booking_model.dart';
import 'package:barberpro/features/booking/data/repositories/booking_repository.dart';
import 'package:barberpro/features/bookings_client/presentation/providers/client_bookings_provider.dart';
import 'package:barberpro/features/dashboard_client/presentation/providers/dashboard_provider.dart';
import 'package:barberpro/features/reviews/presentation/screens/add_review_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

class ClientBookingsPage extends ConsumerStatefulWidget {
  const ClientBookingsPage({super.key});

  @override
  ConsumerState<ClientBookingsPage> createState() => _ClientBookingsPageState();
}

class _ClientBookingsPageState extends ConsumerState<ClientBookingsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                  Navigator.of(context).canPop() ? 8 : 20, 16, 20, 0),
              child: Row(
                children: [
                  // Shown only when this page was opened on its own (e.g. from a
                  // notification tap); hidden when it lives inside the tab bar.
                  if (Navigator.of(context).canPop())
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios_new_rounded,
                          color: isDark ? AppColors.darkText : AppColors.lightText),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  Expanded(
                    child: Text(
                      "bookings_myBookings".tr(),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.darkText : AppColors.lightText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Pill tab bar — same style as home page Sartaroshlar/Salonlar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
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
                labelColor: Colors.white,
                unselectedLabelColor:
                    isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                dividerColor: Colors.transparent,
                labelStyle:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                unselectedLabelStyle:
                    const TextStyle(fontWeight: FontWeight.w400, fontSize: 13),
                padding: const EdgeInsets.all(4),
                tabs: [
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.upcoming_outlined, size: 15),
                        const SizedBox(width: 6),
                        Text("bookings_upcoming".tr()),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.history_rounded, size: 15),
                        const SizedBox(width: 6),
                        Text("bookings_history".tr()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _BookingsListView(isUpcoming: true, isDark: isDark),
                _BookingsListView(isUpcoming: false, isDark: isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingsListView extends ConsumerWidget {
  final bool isUpcoming;
  final bool isDark;

  const _BookingsListView({required this.isUpcoming, required this.isDark});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(clientBookingsProvider);
    final primary = Theme.of(context).primaryColor;

    return RefreshIndicator(
      color: primary,
      onRefresh: () async {
        ref.invalidate(clientBookingsProvider);
        await ref.read(clientBookingsProvider.future);
      },
      child: bookingsAsync.when(
        data: (bookings) {
          final now = DateTime.now();
          final filtered = isUpcoming
              ? bookings
                  .where((b) =>
                      b.dateTime.isAfter(now) &&
                      b.status != BookingStatus.cancelled &&
                      b.status != BookingStatus.cancelledByBarber)
                  .toList()
              : bookings
                  .where((b) =>
                      b.dateTime.isBefore(now) ||
                      b.status == BookingStatus.cancelled ||
                      b.status == BookingStatus.cancelledByBarber)
                  .toList();

          if (filtered.isEmpty) {
            return _EmptyState(
              isDark: isDark,
              isUpcoming: isUpcoming,
              onAction: () => ref.read(clientDashboardProvider.notifier).state = 0,
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            itemCount: filtered.length,
            itemBuilder: (context, index) =>
                _ClientBookingCard(booking: filtered[index], isDark: isDark),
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

class _ClientBookingCard extends ConsumerWidget {
  final BookingModel booking;
  final bool isDark;

  const _ClientBookingCard({required this.booking, required this.isDark});

  void _showCancelDialog(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String? selectedReason;
    final customCtrl = TextEditingController();

    final reasons = [
      'cancel_reason_timeChanged'.tr(),
      'cancel_reason_otherBarber'.tr(),
      'cancel_reason_personal'.tr(),
      'cancel_reason_notWell'.tr(),
      'cancel_reason_other'.tr(),
    ];

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (sbCtx, setDs) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(sbCtx).size.height * 0.8),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.cancel_outlined, color: AppColors.error, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "bookings_cancelConfirmTitle".tr(),
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'cancel_reason_selectLabel'.tr(),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                ...reasons.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: GestureDetector(
                    onTap: () => setDs(() => selectedReason = r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: selectedReason == r
                            ? AppColors.error.withOpacity(0.1)
                            : (isDark ? AppColors.darkCardSecondary : AppColors.lightCardSecondary),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selectedReason == r
                              ? AppColors.error.withOpacity(0.4)
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selectedReason == r ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                            size: 16,
                            color: selectedReason == r ? AppColors.error : (isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
                          ),
                          const SizedBox(width: 8),
                          Text(r, style: TextStyle(
                            fontSize: 13,
                            color: isDark ? AppColors.darkText : AppColors.lightText,
                            fontWeight: selectedReason == r ? FontWeight.w600 : FontWeight.normal,
                          )),
                        ],
                      ),
                    ),
                  ),
                )),
                const SizedBox(height: 8),
                TextField(
                  controller: customCtrl,
                  decoration: InputDecoration(
                    hintText: 'cancel_reason_commentHint'.tr(),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                  maxLines: 2,
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(dialogCtx).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text("common_no".tr()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: selectedReason == null ? null : () async {
                          final reason = selectedReason! +
                              (customCtrl.text.trim().isNotEmpty ? ': ${customCtrl.text.trim()}' : '');
                          Navigator.of(dialogCtx).pop();
                          try {
                            await ref
                                .read(bookingRepositoryProvider)
                                .updateBookingStatus(booking.id, BookingStatus.cancelled, reason: reason);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text("bookings_cancelSuccess".tr()),
                                backgroundColor: AppColors.success,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                              ));
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text("common_error".tr()),
                                backgroundColor: AppColors.error,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                              ));
                            }
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.error,
                          disabledBackgroundColor: AppColors.error.withOpacity(0.35),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text("common_yes".tr()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }

  Color _statusColor(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed: return AppColors.success;
      case BookingStatus.completed: return AppColors.info;
      case BookingStatus.cancelled:
      case BookingStatus.cancelledByBarber: return AppColors.error;
      default: return AppColors.warning;
    }
  }

  String _statusText(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed: return "barberDashboard_confirmed".tr();
      case BookingStatus.completed: return "barberDashboard_completed".tr();
      case BookingStatus.cancelled:
      case BookingStatus.cancelledByBarber: return "barberDashboard_cancelled".tr();
      default: return "barberDashboard_pending".tr();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primary = Theme.of(context).primaryColor;
    final isCancellable = booking.dateTime.isAfter(DateTime.now()) &&
        (booking.status == BookingStatus.pending ||
            booking.status == BookingStatus.confirmed);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shop name + status
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.content_cut_rounded, color: primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.barberShopName ?? booking.barberName ?? "Noma'lum",
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isDark ? AppColors.darkText : AppColors.lightText,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (booking.barberName != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          booking.barberName!,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: _statusColor(booking.status).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusText(booking.status),
                    style: TextStyle(
                      color: _statusColor(booking.status),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),
            Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            const SizedBox(height: 14),

            // Date + time row
            Row(
              children: [
                _InfoChip(
                  icon: Icons.calendar_today_rounded,
                  label: DateFormat('d MMM yyyy', context.locale.languageCode)
                      .format(booking.dateTime),
                  isDark: isDark,
                ),
                const SizedBox(width: 12),
                _InfoChip(
                  icon: Icons.access_time_rounded,
                  label: DateFormat('HH:mm').format(booking.dateTime),
                  isDark: isDark,
                ),
                const Spacer(),
                Text(
                  Money.fmt
                      .format(booking.totalPrice),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: primary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Services
            Text(
              "clientBookings_servicesLabel".tr(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              booking.services.map((s) => s.name).join(' · '),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),

            // Cancellation reason
            if (booking.cancellationReason != null &&
                booking.cancellationReason!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        booking.cancellationReason!,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Action buttons
            if (isCancellable || booking.status == BookingStatus.completed) ...[
              const SizedBox(height: 14),
              Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              const SizedBox(height: 10),
              if (isCancellable)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _showCancelDialog(context, ref),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: Text("bookings_cancelBooking".tr()),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.error,
                      side: const BorderSide(color: AppColors.error, width: 0.8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              if (booking.status == BookingStatus.completed)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => AddReviewScreen(booking: booking)),
                    ),
                    icon: const Icon(Icons.star_rounded, size: 16),
                    label: Text("clientBookings_addReview".tr()),
                    style: FilledButton.styleFrom(
                      backgroundColor: primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;

  const _InfoChip({required this.icon, required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 13,
            color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isDark;
  final bool isUpcoming;
  final VoidCallback onAction;

  const _EmptyState({
    required this.isDark,
    required this.isUpcoming,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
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
                isUpcoming ? Icons.event_available_rounded : Icons.history_rounded,
                size: 36,
                color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isUpcoming
                  ? "bookings_noUpcomingBookings".tr()
                  : "bookings_noBookingHistory".tr(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkText : AppColors.lightText,
              ),
              textAlign: TextAlign.center,
            ),
            if (isUpcoming) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.search_rounded, size: 18),
                label: Text("clientBookings_viewBarbers".tr()),
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ],
        ),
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
          height: 150,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}
