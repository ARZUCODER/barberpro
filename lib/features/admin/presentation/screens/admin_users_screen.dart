import 'package:barberpro/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  String _searchQuery = '';
  String _roleFilter = 'all'; // all, barber, client

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Foydalanuvchilar Bazasi"),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DropdownButton<String>(
              value: _roleFilter,
              dropdownColor: Colors.grey[800],
              underline: const SizedBox(),
              style: const TextStyle(color: Colors.white),
              items: const [
                DropdownMenuItem(value: 'all', child: Text("Barchasi")),
                DropdownMenuItem(value: 'barber', child: Text("Sartaroshlar")),
                DropdownMenuItem(value: 'client', child: Text("Mijozlar")),
              ],
              onChanged: (v) => setState(() => _roleFilter = v!),
            ),
          )
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Ism yoki telefon orqali qidirish...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
            ),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text('Xatolik'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          var users = snapshot.data!.docs.map((doc) => UserModel.fromMap(doc.data() as Map<String, dynamic>)).toList();

          // Filterlash
          if (_roleFilter != 'all') {
            users = users.where((u) => u.role.name == _roleFilter).toList();
          }
          if (_searchQuery.isNotEmpty) {
            users = users.where((u) =>
            (u.name?.toLowerCase().contains(_searchQuery) ?? false) ||
                u.phoneNumber.contains(_searchQuery)).toList();
          }

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
                    child: user.photoUrl == null ? Text(user.name?[0] ?? '?') : null,
                  ),
                  title: Text(user.name ?? "Noma'lum"),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("${user.phoneNumber} • ${user.role.name.toUpperCase()}"),
                      if (user.isSalon)
                        const Text("Salon Egasi", style: TextStyle(color: Colors.amber, fontSize: 12)),
                    ],
                  ),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'verify', child: Text("Tasdiqlash (Verify)")),
                      const PopupMenuItem(value: 'delete', child: Text("O'chirish", style: TextStyle(color: Colors.red))),
                    ],
                    onSelected: (value) => _handleAction(value, user),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _handleAction(String action, UserModel user) async {
    if (action == 'delete') {
      // Cloud Function orqali o'chirish tavsiya etiladi
      await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
    } else if (action == 'verify') {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'selectedBadge': 'Verified'
      });
    }
  }
}