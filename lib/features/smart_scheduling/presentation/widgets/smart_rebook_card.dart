// lib/features/smart_scheduling/presentation/widgets/smart_rebook_card.dart

import 'package:barberpro/features/bookings_client/presentation/providers/client_bookings_provider.dart';
import 'package:barberpro/data/models/booking_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:barberpro/features/barber_profile/presentation/screens/barber_profile_screen.dart';
import 'package:barberpro/core/services/firestore_service.dart';

class SmartRebookCard extends ConsumerWidget {
  const SmartRebookCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingHistoryAsync = ref.watch(clientBookingsProvider);

    return bookingHistoryAsync.when(
      data: (bookings) {
        final completedBookings = bookings.where((b) => b.status == BookingStatus.completed).toList();
        if (completedBookings.isEmpty) return const SizedBox.shrink();

        completedBookings.sort((a, b) => b.dateTime.compareTo(a.dateTime));
        final lastBooking = completedBookings.first;

        int avgDays = 20;
        if (completedBookings.length >= 2) {
          int totalDays = 0;
          for (int i = 0; i < completedBookings.length - 1; i++) {
            totalDays += completedBookings[i].dateTime.difference(completedBookings[i + 1].dateTime).inDays.abs();
          }
          avgDays = (totalDays / (completedBookings.length - 1)).round();
          if (avgDays < 1) avgDays = 20;
        }

        final nextVisitDate = lastBooking.dateTime.add(Duration(days: avgDays));
        final daysUntilNext = nextVisitDate.difference(DateTime.now()).inDays;

        if (daysUntilNext <= 7) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF11998e), Color(0xFF38ef7d)]),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  final barber = await ref.read(firestoreServiceProvider).getUser(lastBooking.barberId);
                  if (barber != null && context.mounted) {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => BarberProfileScreen(barber: barber)));
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.cut, color: Colors.white)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(daysUntilNext <= 0 ? "Soch oldirish vaqti keldi!" : "Soch oldirishga $daysUntilNext kun qoldi", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text("Odatda har $avgDays kunda kelasiz. ${lastBooking.barberName} ga yozilamizmi?", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
      loading: () => const SizedBox.shrink(),
      error: (e, s) => const SizedBox.shrink(),
    );
  }
}