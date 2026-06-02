import 'package:barberpro/core/services/money_service.dart';
import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/data/models/booking_model.dart';
import 'package:barberpro/features/dashboard_barber/presentation/providers/barber_dashboard_provider.dart';
import 'package:barberpro/features/dashboard_barber/presentation/screens/booking_details_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BookingCard extends ConsumerWidget {
  final BookingModel booking;
  const BookingCard({super.key, required this.booking});

  void _showCancelDialog(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final customCtrl = TextEditingController();
    String? selectedReason;

    final predefinedReasons = [
      'cancel_reason_noTime'.tr(),
      'cancel_reason_sick'.tr(),
      'cancel_reason_technical'.tr(),
      'cancel_reason_clientNoShow'.tr(),
      'cancel_reason_other'.tr(),
    ];

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (sbCtx, setDs) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.8),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                // Header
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
                        "bookingCard_cancelTitle".tr(),
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Predefined reasons
                ...predefinedReasons.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GestureDetector(
                    onTap: () => setDs(() => selectedReason = r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: selectedReason == r
                            ? AppColors.error.withOpacity(0.12)
                            : (isDark ? AppColors.darkCardSecondary : AppColors.lightCardSecondary),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selectedReason == r
                              ? AppColors.error.withOpacity(0.5)
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selectedReason == r ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                            size: 18,
                            color: selectedReason == r ? AppColors.error : (isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
                          ),
                          const SizedBox(width: 10),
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
                // Custom reason (optional)
                const SizedBox(height: 4),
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
                // Buttons at bottom
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(dialogCtx).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text("bookingCard_back".tr()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: selectedReason == null ? null : () {
                          final reason = selectedReason! +
                              (customCtrl.text.trim().isNotEmpty ? ': ${customCtrl.text.trim()}' : '');
                          ref.read(bookingActionProvider.notifier).updateStatus(
                            booking.id,
                            BookingStatus.cancelledByBarber,
                            reason: reason,
                          );
                          Navigator.of(dialogCtx).pop();
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.error,
                          disabledBackgroundColor: AppColors.error.withOpacity(0.35),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text("bookingCard_cancel".tr()),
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
      case BookingStatus.pending:
      default: return AppColors.warning;
    }
  }

  String _statusText(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed: return "barberDashboard_confirmed".tr();
      case BookingStatus.completed: return "barberDashboard_completed".tr();
      case BookingStatus.cancelled:
      case BookingStatus.cancelledByBarber: return "barberDashboard_cancelled".tr();
      case BookingStatus.pending:
      default: return "barberDashboard_pending".tr();
    }
  }

  String _formattedDate(BuildContext context, DateTime date) {
    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);
    final tomorrowNorm = todayNorm.add(const Duration(days: 1));
    final dateNorm = DateTime(date.year, date.month, date.day);

    if (dateNorm == todayNorm) return "common_today".tr();
    if (dateNorm == tomorrowNorm) return "common_tomorrow".tr();
    return DateFormat('d MMM, yyyy', context.locale.languageCode).format(date);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.primaryColor;
    final actionState = ref.watch(bookingActionProvider);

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
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
                builder: (_) => BookingDetailsScreen(booking: booking)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Client info + status
                Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: isDark ? AppColors.darkCardSecondary : AppColors.lightCardSecondary,
                          backgroundImage: booking.clientPhotoUrl != null
                              ? CachedNetworkImageProvider(booking.clientPhotoUrl!)
                              : null,
                          child: booking.clientPhotoUrl == null
                              ? Icon(Icons.person_rounded, size: 22,
                                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: _statusColor(booking.status),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isDark ? AppColors.darkCard : AppColors.lightCard,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            booking.clientName ?? "bookingDetails_unknownClient".tr(),
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: isDark ? AppColors.darkText : AppColors.lightText,
                            ),
                          ),
                          if (booking.clientPhoneNumber != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              booking.clientPhoneNumber!,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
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

                // Date + price row
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 14,
                        color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
                    const SizedBox(width: 6),
                    Text(
                      "${_formattedDate(context, booking.dateTime)}, ${DateFormat('HH:mm').format(booking.dateTime)}",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.payments_outlined, size: 14,
                        color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
                    const SizedBox(width: 6),
                    Text(
                      Money.fmt
                          .format(booking.totalPrice),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: primary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Services
                Text(
                  booking.services.map((s) => s.name).join(' · '),
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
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
                if (booking.status == BookingStatus.pending ||
                    booking.status == BookingStatus.confirmed) ...[
                  const SizedBox(height: 14),
                  Divider(height: 1, color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  const SizedBox(height: 10),
                  if (actionState.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  else
                    _buildActionButtons(context, ref, isDark, primary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref, bool isDark, Color primary) {
    final notifier = ref.read(bookingActionProvider.notifier);

    if (booking.status == BookingStatus.pending) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _showCancelDialog(context, ref),
              icon: const Icon(Icons.close_rounded, size: 16),
              label: Text("common_cancel".tr()),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error, width: 0.8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: () => notifier.updateStatus(booking.id, BookingStatus.confirmed),
              icon: const Icon(Icons.check_rounded, size: 16),
              label: Text("common_confirm".tr()),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.success,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      );
    }

    if (booking.status == BookingStatus.confirmed) {
      return Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _showCancelDialog(context, ref),
              icon: const Icon(Icons.close_rounded, size: 16),
              label: Text("common_cancel".tr()),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error, width: 0.8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: () => notifier.updateStatus(booking.id, BookingStatus.completed),
              icon: const Icon(Icons.done_all_rounded, size: 16),
              label: Text("barberDashboard_completed".tr()),
              style: FilledButton.styleFrom(
                backgroundColor: primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}
