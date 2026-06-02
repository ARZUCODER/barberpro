import 'package:barberpro/core/services/money_service.dart';
import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/core/providers/user_data_provider.dart';
import 'package:barberpro/data/models/booking_model.dart';
import 'package:barberpro/data/models/service_model.dart';
import 'package:barberpro/data/models/user_model.dart';
import 'package:barberpro/features/booking/data/repositories/booking_repository.dart';
import 'package:barberpro/features/booking/logic/booking_slot_generator.dart';
import 'package:barberpro/features/booking/presentation/providers/booking_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';

class _DailyBookingsKey {
  final String barberId;
  final int year;
  final int month;
  final int day;

  const _DailyBookingsKey({
    required this.barberId,
    required this.year,
    required this.month,
    required this.day,
  });

  @override
  bool operator ==(Object other) =>
      other is _DailyBookingsKey &&
      other.barberId == barberId &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(barberId, year, month, day);
}

final dailyBookingsProvider = FutureProvider.autoDispose
    .family<List<BookingModel>, _DailyBookingsKey>((ref, key) async {
  final repository = ref.watch(bookingRepositoryProvider);
  final date = DateTime(key.year, key.month, key.day);
  return repository
      .getBookingsForBarberOnDate(key.barberId, date)
      .timeout(const Duration(seconds: 10), onTimeout: () => []);
});

class BookingScreen extends ConsumerStatefulWidget {
  final UserModel barber;
  final List<ServiceModel> selectedServices;

  const BookingScreen({
    super.key,
    required this.barber,
    required this.selectedServices,
  });

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  DateTime? _selectedTime;

  late int _totalPrice;
  late int _totalDuration;

  @override
  void initState() {
    super.initState();
    _calculateTotals();
    _normalizeSelectedDay();
  }

  void _calculateTotals() {
    _totalPrice = widget.selectedServices.fold(0, (s, i) => s + i.price);
    _totalDuration = widget.selectedServices.fold(0, (s, i) => s + i.durationInMinutes);
  }

  void _normalizeSelectedDay() {
    final today = DateTime.now();
    final todayNorm = DateTime(today.year, today.month, today.day);
    if (_selectedDay.isBefore(todayNorm)) {
      _selectedDay = todayNorm;
      _focusedDay = todayNorm;
    }
  }

  bool _isDayAvailable(DateTime day) {
    if (day.isBefore(DateTime.now().subtract(const Duration(days: 1)))) return false;
    final workHours = widget.barber.workHours;
    if (workHours == null) return true;
    final daysMap = workHours['days'] as Map<String, dynamic>?;
    if (daysMap == null) return true;
    return daysMap[day.weekday.toString()] == true;
  }

  Future<void> _confirmBooking() async {
    if (_selectedTime == null) {
      _showSnack("booking_pleaseSelectTime".tr(), isError: true);
      return;
    }

    final client = ref.read(clientUserProvider).value;
    if (client == null) {
      _showSnack("booking_errorNoUser".tr(), isError: true);
      return;
    }

    try {
      await ref.read(bookingProvider.notifier).createBooking(
        barberId: widget.barber.uid,
        barberName: widget.barber.name ?? '',
        barberShopName: widget.barber.shopName ?? '',
        clientName: client.name ?? 'Noma\'lum',
        selectedDay: _selectedTime!,
        selectedTime: DateFormat('HH:mm').format(_selectedTime!),
        selectedServices: widget.selectedServices,
        totalPrice: _totalPrice,
        totalDuration: _totalDuration,
        coinsUsed: 0,
      );

      if (mounted) {
        _showSnack("booking_bookingSuccessTitle".tr(), isError: false);
        Navigator.of(context).popUntil((r) => r.isFirst);
      }
    } catch (e) {
      if (mounted) {
        _showSnack('Xatolik: $e', isError: true);
      }
    }
  }

  void _showSnack(String msg, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.w500)),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primary = theme.primaryColor;

    final bookingKey = _DailyBookingsKey(
      barberId: widget.barber.uid,
      year: _selectedDay.year,
      month: _selectedDay.month,
      day: _selectedDay.day,
    );
    final existingAsync = ref.watch(dailyBookingsProvider(bookingKey));
    final bookingState = ref.watch(bookingProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: Text(
          "booking_selectDate".tr(),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                width: 0.5,
              ),
            ),
            child: const Icon(Icons.arrow_back_ios_rounded, size: 18),
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                width: 0.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.content_cut_rounded, color: primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.selectedServices.map((s) => s.name).join(', '),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.schedule_rounded, size: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                          const SizedBox(width: 4),
                          Text(
                            '$_totalDuration ${"booking_minute".tr()}',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Text(
                  Money.fmt.format(_totalPrice),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: primary,
                  ),
                ),
              ],
            ),
          ),

          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                width: 0.5,
              ),
            ),
            child: TableCalendar(
              locale: context.locale.languageCode,
              firstDay: DateTime.now(),
              lastDay: DateTime.now().add(const Duration(days: 30)),
              focusedDay: _focusedDay,
              selectedDayPredicate: (d) => isSameDay(_selectedDay, d),
              enabledDayPredicate: _isDayAvailable,
              calendarFormat: CalendarFormat.week,
              onDaySelected: (selected, focused) {
                setState(() {
                  _selectedDay = selected;
                  _focusedDay = focused;
                  _selectedTime = null;
                });
              },
              calendarStyle: CalendarStyle(
                selectedDecoration: BoxDecoration(color: primary, shape: BoxShape.circle),
                todayDecoration: BoxDecoration(
                  color: primary.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                todayTextStyle: TextStyle(color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.w700),
                selectedTextStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.w700),
                disabledTextStyle: TextStyle(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                weekendTextStyle: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                defaultTextStyle: TextStyle(color: isDark ? AppColors.darkText : AppColors.lightText, fontWeight: FontWeight.w500),
                outsideDaysVisible: false,
              ),
              headerStyle: HeaderStyle(
                titleCentered: true,
                formatButtonVisible: false,
                titleTextStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: isDark ? AppColors.darkText : AppColors.lightText,
                ),
                leftChevronIcon: Icon(Icons.chevron_left_rounded, color: isDark ? AppColors.darkText : AppColors.lightText),
                rightChevronIcon: Icon(Icons.chevron_right_rounded, color: isDark ? AppColors.darkText : AppColors.lightText),
              ),
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                weekendStyle: TextStyle(
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                Icon(Icons.access_time_rounded, size: 18, color: primary),
                const SizedBox(width: 8),
                Text(
                  "booking_selectTime".tr(),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ],
            ),
          ),

          Expanded(
            child: existingAsync.when(
              data: (existing) {
                final slots = BookingSlotGenerator.generateSlots(
                  selectedDate: _selectedDay,
                  workHours: widget.barber.workHours ?? {
                    'startTime': '09:00',
                    'endTime': '18:00',
                    'days': {'1': true, '2': true, '3': true, '4': true, '5': true, '6': true, '7': true},
                  },
                  existingBookings: existing,
                  serviceDurationMinutes: _totalDuration,
                  intervalMinutes: 30,
                );

                if (slots.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: (isDark ? AppColors.darkCard : AppColors.lightCard),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.event_busy_rounded,
                            size: 40,
                            color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "booking_noSlotsToday".tr(),
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    childAspectRatio: 2.0,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: slots.length,
                  itemBuilder: (context, index) {
                    final time = slots[index];
                    final isSelected = _selectedTime != null && isSameDay(_selectedTime!, time) &&
                        _selectedTime!.hour == time.hour &&
                        _selectedTime!.minute == time.minute;

                    return GestureDetector(
                      onTap: () => setState(() => _selectedTime = time),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? primary
                              : isDark
                                  ? AppColors.darkCard
                                  : AppColors.lightCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? primary
                                : isDark
                                    ? AppColors.darkBorder
                                    : AppColors.lightBorder,
                            width: isSelected ? 1.5 : 0.5,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: primary.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : [],
                        ),
                        child: Text(
                          DateFormat('HH:mm').format(time),
                          style: TextStyle(
                            color: isSelected
                                ? Colors.black
                                : isDark
                                    ? AppColors.darkText
                                    : AppColors.lightText,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => Center(
                child: CircularProgressIndicator(
                  color: primary,
                  strokeWidth: 2.5,
                ),
              ),
              error: (e, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.error_outline_rounded, size: 40, color: AppColors.error),
                    const SizedBox(height: 12),
                    Text(
                      'Xatolik yuz berdi',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : AppColors.lightBackground,
          border: Border(
            top: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 0.5,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_selectedTime != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.check_circle_rounded, color: primary, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('dd MMM, HH:mm').format(_selectedTime!),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: primary,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '$_totalDuration ${"booking_minute".tr()}',
                      style: TextStyle(
                        color: primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            GradientButton(
              text: "booking_confirm".tr(),
              onTap: (_selectedTime != null && !bookingState.isLoading) ? _confirmBooking : null,
              isLoading: bookingState.isLoading,
              icon: Icons.check_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
