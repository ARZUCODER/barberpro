import 'package:barberpro/data/models/booking_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class DailyClientsScreen extends StatelessWidget {
  final List<BookingModel> bookings;
  const DailyClientsScreen({super.key, required this.bookings});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("dailyClients_title".tr()),
      ),
      body: ListView.builder(
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];
          return ListTile(
            title: Text(booking.clientName ?? "bookingDetails_unknownClient".tr()),
            subtitle: Text(booking.services.map((e) => e.name).join(", ")),
            trailing: Text(booking.status.name),
          );
        },
      ),
    );
  }
}