import 'package:barberpro/core/config/constants.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Boshqaruv Paneli"),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Tizim Statistikasi", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            // Statistikalar qatori
            Row(
              children: [
                Expanded(child: _StatCard(
                  title: "Foydalanuvchilar",
                  icon: Icons.people,
                  color: Colors.blue,
                  stream: FirebaseFirestore.instance.collection('users').count().get().asStream(),
                )),
                const SizedBox(width: 16),
                Expanded(child: _StatCard(
                  title: "Sartaroshlar",
                  icon: Icons.content_cut,
                  color: AppColors.primary,
                  stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'barber').count().get().asStream(),
                )),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _StatCard(
                  title: "Bugungi Buyurtmalar",
                  icon: Icons.calendar_today,
                  color: Colors.green,
                  stream: _getTodayBookingsCount(),
                )),
                const SizedBox(width: 16),
                Expanded(child: _StatCard(
                  title: "Jami Salonlar",
                  icon: Icons.store,
                  color: Colors.orange,
                  stream: FirebaseFirestore.instance.collection('users').where('isSalon', isEqualTo: true).count().get().asStream(),
                )),
              ],
            ),

            const SizedBox(height: 32),
            const Text("Oxirgi Ro'yxatdan O'tganlar", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            // Oxirgi qo'shilgan userlar ro'yxati
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('users')
                  .orderBy('createdAt', descending: true)
                  .limit(5)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                return Card(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: snapshot.data!.docs.length,
                    separatorBuilder: (c, i) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                      final role = data['role'] == 'barber' ? 'Sartarosh' : (data['role'] == 'admin' ? 'Admin' : 'Mijoz');

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: data['photoUrl'] != null ? NetworkImage(data['photoUrl']) : null,
                          child: data['photoUrl'] == null ? Text(data['name']?[0] ?? '?') : null,
                        ),
                        title: Text(data['name'] ?? "Noma'lum"),
                        subtitle: Text(data['phoneNumber'] ?? ""),
                        trailing: Chip(
                          label: Text(role, style: const TextStyle(fontSize: 10, color: Colors.white)),
                          backgroundColor: role == 'Sartarosh' ? AppColors.primary : Colors.grey,
                          padding: EdgeInsets.zero,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Stream<AggregateQuerySnapshot> _getTodayBookingsCount() {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day).toIso8601String();

    return FirebaseFirestore.instance
        .collection('bookings')
        .where('dateTime', isGreaterThanOrEqualTo: startOfDay)
        .count()
        .get()
        .asStream();
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Stream<AggregateQuerySnapshot> stream;

  const _StatCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.stream,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AggregateQuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        final count = snapshot.data?.count ?? 0;
        final isLoading = snapshot.connectionState == ConnectionState.waiting;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.withOpacity(0.1)),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: color, size: 28),
                  if (isLoading)
                    const SizedBox(width: 10, height: 10, child: CircularProgressIndicator(strokeWidth: 2))
                ],
              ),
              const SizedBox(height: 16),
              Text(
                isLoading ? "-" : count.toString(),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            ],
          ),
        );
      },
    );
  }
}