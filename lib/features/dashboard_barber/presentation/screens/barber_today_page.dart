import 'package:barberpro/core/services/money_service.dart';
import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/core/providers/user_data_provider.dart';
import 'package:barberpro/data/models/booking_model.dart';
import 'package:barberpro/features/booking/data/repositories/booking_repository.dart';
import 'package:barberpro/features/dashboard_barber/presentation/widgets/booking_card.dart';
import 'package:barberpro/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

final todayStatsProvider = StreamProvider.autoDispose<Map<String, dynamic>>((ref) {
  final bookingRepository = ref.watch(bookingRepositoryProvider);
  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);

  return bookingRepository.getMyBarberBookingsStream().map((bookings) {
    final todayBookings = bookings
        .where((b) =>
            b.dateTime.isAfter(startOfDay) &&
            b.dateTime.isBefore(startOfDay.add(const Duration(days: 1))) &&
            b.status != BookingStatus.cancelled &&
            b.status != BookingStatus.cancelledByBarber)
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    double todayIncome = 0;
    int completedCount = 0;
    int pendingCount = 0;
    BookingModel? nextClient;

    for (final booking in todayBookings) {
      if (booking.status == BookingStatus.completed) {
        todayIncome += booking.totalPrice;
        completedCount++;
      } else if (booking.status == BookingStatus.confirmed ||
          booking.status == BookingStatus.pending) {
        pendingCount++;
        if (booking.dateTime.isAfter(DateTime.now()) && nextClient == null) {
          nextClient = booking;
        }
      }
    }

    return {
      'bookings': todayBookings,
      'todayIncome': todayIncome,
      'completedCount': completedCount,
      'pendingCount': pendingCount,
      'nextClient': nextClient,
    };
  });
});

class BarberTodayPage extends ConsumerWidget {
  const BarberTodayPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final barberAsync = ref.watch(barberUserProvider);
    final statsAsync = ref.watch(todayStatsProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.primaryColor;
    const currencyFormat = Money.fmt;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: RefreshIndicator(
        color: primary,
        onRefresh: () async {
          ref.invalidate(todayStatsProvider);
          await ref.read(todayStatsProvider.future);
        },
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 16, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            barberAsync.when(
                              data: (barber) => Text(
                                "${"barberToday_welcome".tr()}, ${barber?.name?.split(' ').first ?? 'Ustoz'} 👋",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? AppColors.darkText : AppColors.lightText,
                                ),
                              ),
                              loading: () => const SizedBox(height: 26),
                              error: (_, __) => const SizedBox.shrink(),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormat('d MMMM, EEEE', context.locale.languageCode)
                                  .format(DateTime.now()),
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                        ),
                        icon: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkCard : AppColors.lightCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                              width: 0.5,
                            ),
                          ),
                          child: Icon(
                            Icons.notifications_none_rounded,
                            color: isDark ? AppColors.darkText : AppColors.lightText,
                            size: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Content
            SliverToBoxAdapter(
              child: statsAsync.when(
                data: (data) {
                  final todayIncome = data['todayIncome'] as double;
                  final completedCount = data['completedCount'] as int;
                  final pendingCount = data['pendingCount'] as int;
                  final bookings = data['bookings'] as List<BookingModel>;
                  final nextClient = data['nextClient'] as BookingModel?;

                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),

                        // Income card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: AppColors.goldGradient,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.gold.withOpacity(0.35),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "barberToday_todayIncome".tr(),
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.trending_up_rounded,
                                      color: Colors.black87,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                currencyFormat.format(todayIncome),
                                style: const TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.black,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  _StatChip(
                                    icon: Icons.check_circle_rounded,
                                    label: "$completedCount ${"barberToday_completed".tr()}",
                                  ),
                                  const SizedBox(width: 10),
                                  _StatChip(
                                    icon: Icons.schedule_rounded,
                                    label: "$pendingCount ${"barberToday_waiting".tr()}",
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Next client highlight
                        if (nextClient != null) ...[
                          _SectionLabel(
                            label: "barberToday_nextClient".tr().toUpperCase(),
                            isDark: isDark,
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkCard : AppColors.lightCard,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: primary, width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: primary.withOpacity(0.15),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: BookingCard(booking: nextClient),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // All today's bookings
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _SectionLabel(
                              label: "barberToday_todayQueue".tr().toUpperCase(),
                              isDark: isDark,
                            ),
                            Text(
                              "${bookings.length} ${"barberToday_orders".tr()}",
                              style: TextStyle(
                                fontSize: 13,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        if (bookings.isEmpty)
                          _EmptyState(isDark: isDark)
                        else
                          ...bookings.map((booking) {
                            if (booking.id == nextClient?.id) {
                              return const SizedBox.shrink();
                            }
                            return BookingCard(booking: booking);
                          }),

                        const SizedBox(height: 100),
                      ],
                    ),
                  );
                },
                loading: () => const _LoadingShimmer(),
                error: (e, s) => Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline_rounded,
                            size: 48, color: AppColors.error),
                        const SizedBox(height: 12),
                        Text("common_error".tr(),
                            style: const TextStyle(color: AppColors.error)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 15, color: Colors.black87),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final bool isDark;

  const _SectionLabel({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
        color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isDark;
  const _EmptyState({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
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
                Icons.event_note_rounded,
                size: 36,
                color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "barberToday_noBookings".tr(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? AppColors.darkText : AppColors.lightText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "barberToday_noBookingsSubtitle".tr(),
              style: TextStyle(
                fontSize: 14,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingShimmer extends StatelessWidget {
  const _LoadingShimmer();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            const SizedBox(height: 20),
            ...List.generate(3, (i) => Container(
              margin: const EdgeInsets.only(bottom: 16),
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
            )),
          ],
        ),
      ),
    );
  }
}
