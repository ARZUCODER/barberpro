// lib/features/dashboard_barber/presentation/screens/barber_statistics_screen.dart

import 'package:barberpro/core/services/money_service.dart';
import 'package:barberpro/data/models/booking_model.dart';
import 'package:barberpro/features/dashboard_barber/presentation/providers/barber_dashboard_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final barberStatsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final bookings = await ref.watch(barberBookingsProvider.future);

  final completed = bookings.where((b) => b.status == BookingStatus.completed).toList();
  double totalIncome = 0;
  List<double> weeklyIncome = List.filled(7, 0.0);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  for (var booking in completed) {
    totalIncome += booking.totalPrice;
    final bookingDate = DateTime(booking.dateTime.year, booking.dateTime.month, booking.dateTime.day);
    final diff = today.difference(bookingDate).inDays;
    if (diff >= 0 && diff < 7) {
      weeklyIncome[6 - diff] += booking.totalPrice.toDouble();
    }
  }

  final Map<String, int> serviceCounts = {};
  for (var booking in completed) {
    for (var service in booking.services) {
      serviceCounts[service.name] = (serviceCounts[service.name] ?? 0) + 1;
    }
  }

  var sortedServices = serviceCounts.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));

  return {
    'totalIncome': totalIncome,
    'totalClients': completed.length,
    'weeklyIncome': weeklyIncome,
    'recentBookings': completed.reversed.take(10).toList(),
    'topServices': sortedServices.take(3).toList(),
  };
});

class BarberStatisticsScreen extends ConsumerWidget {
  const BarberStatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(barberStatsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Statistika va Daromad"),
        centerTitle: true,
      ),
      body: statsAsync.when(
        data: (data) {
          final totalIncome = data['totalIncome'] as double;
          final totalClients = data['totalClients'] as int;
          final weeklyIncome = data['weeklyIncome'] as List<double>;
          final recentBookings = data['recentBookings'] as List<BookingModel>;
          final topServices = data['topServices'] as List<MapEntry<String, int>>;

          final currencyFormat = Money.fmt;

          return RefreshIndicator(
            onRefresh: () => ref.refresh(barberStatsProvider.future),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [theme.primaryColor, theme.primaryColor.withOpacity(0.7)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: theme.primaryColor.withOpacity(0.4),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Jami Daromad",
                            style: TextStyle(color: Colors.black.withOpacity(0.8), fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.3),
                                shape: BoxShape.circle
                            ),
                            child: const Icon(Icons.account_balance_wallet, color: Colors.black87),
                          )
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        currencyFormat.format(totalIncome),
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.people, size: 16, color: Colors.black87),
                                const SizedBox(width: 6),
                                Text(
                                  "$totalClients mijoz",
                                  style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                Text("Haftalik O'sish", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                AspectRatio(
                  aspectRatio: 1.7,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 24, 12, 12),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.withOpacity(0.1)),
                    ),
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                const days = ['D', 'S', 'C', 'P', 'J', 'S', 'Y'];
                                final index = value.toInt();
                                if (index >= 0 && index < days.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      days[index],
                                      style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                                    ),
                                  );
                                }
                                return const Text('');
                              },
                              interval: 1,
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        minX: 0,
                        maxX: 6,
                        minY: 0,
                        lineBarsData: [
                          LineChartBarData(
                            spots: List.generate(7, (index) => FlSpot(index.toDouble(), weeklyIncome[index])),
                            isCurved: true,
                            gradient: LinearGradient(colors: [theme.primaryColor, Colors.orange]),
                            barWidth: 4,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              gradient: LinearGradient(
                                colors: [
                                  theme.primaryColor.withOpacity(0.3),
                                  theme.primaryColor.withOpacity(0.0),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                            ),
                          ),
                        ],
                        lineTouchData: LineTouchData(
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipColor: (_) => theme.cardColor,
                            getTooltipItems: (touchedSpots) {
                              return touchedSpots.map((spot) {
                                return LineTooltipItem(
                                  currencyFormat.format(spot.y),
                                  TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold),
                                );
                              }).toList();
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                if (topServices.isNotEmpty) ...[
                  Text("Top Xizmatlar", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ...topServices.map((e) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    elevation: 0,
                    color: theme.cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey.withOpacity(0.1)),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: theme.primaryColor.withOpacity(0.1),
                        child: Icon(Icons.content_cut, color: theme.primaryColor, size: 18),
                      ),
                      title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                      trailing: Text("${e.value} marta", style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  )),
                  const SizedBox(height: 24),
                ],

                Text("Oxirgi Faollik", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ...recentBookings.map((booking) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: Colors.green.withOpacity(0.1),
                      child: const Icon(Icons.check, color: Colors.green),
                    ),
                    title: Text(
                      booking.clientName ?? "Noma'lum mijoz",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "${DateFormat('dd MMM, HH:mm').format(booking.dateTime)} • ${booking.services.map((s) => s.name).join(', ')}",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(
                      currencyFormat.format(booking.totalPrice),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                  ),
                )),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text("Xatolik yuz berdi: $e")),
      ),
    );
  }
}