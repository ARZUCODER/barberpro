import 'package:barberpro/data/models/booking_model.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class DailyIncomeScreen extends StatelessWidget {
  final List<BookingModel> bookings;
  const DailyIncomeScreen({super.key, required this.bookings});

  @override
  Widget build(BuildContext context) {
    final completedBookings =
    bookings.where((b) => b.status == BookingStatus.completed).toList();
    final totalIncome =
    completedBookings.fold(0, (sum, b) => sum + b.totalPrice);

    return Scaffold(
      appBar: AppBar(
        title: Text("dailyIncome_title".tr()),
      ),
      body: ListView.builder(
        itemCount: completedBookings.length + 1,
        itemBuilder: (context, index) {
          if (index == completedBookings.length) {
            return ListTile(
              title: Text("dailyIncome_total".tr(),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              trailing: Text(
                NumberFormat.compactCurrency(
                    symbol: 'common_sum'.tr(), locale: 'uz_UZ')
                    .format(totalIncome),
                style:
                const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            );
          }
          final booking = completedBookings[index];
          return ListTile(
            title: Text(booking.clientName ?? "bookingDetails_unknownClient".tr()),
            trailing: Text(
                "+ ${NumberFormat.decimalPattern(context.locale.languageCode).format(booking.totalPrice)} ${"common_sum".tr()}"),
          );
        },
      ),
    );
  }
}