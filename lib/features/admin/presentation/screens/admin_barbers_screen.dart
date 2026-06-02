import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/data/models/user_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const int _kPageSize = 20;

class AdminBarbersScreen extends StatefulWidget {
  const AdminBarbersScreen({super.key});

  @override
  State<AdminBarbersScreen> createState() => _AdminBarbersScreenState();
}

class _AdminBarbersScreenState extends State<AdminBarbersScreen> {
  String _searchQuery = '';
  int _currentPage = 1;
  final _db = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        title: const Text('Sartaroshlar', style: TextStyle(fontWeight: FontWeight.w700)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Ism, salon yoki telefon orqali qidirish...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: isDark ? AppColors.darkCard : AppColors.lightCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (val) => setState(() {
                _searchQuery = val.toLowerCase();
                _currentPage = 1;
              }),
            ),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _db
            .collection('users')
            .where('role', isEqualTo: 'barber')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Xatolik: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var users = <UserModel>[];
          for (final doc in snapshot.data!.docs) {
            try {
              users.add(UserModel.fromMap(doc.data() as Map<String, dynamic>));
            } catch (_) {}
          }

          if (_searchQuery.isNotEmpty) {
            users = users.where((u) =>
              (u.name?.toLowerCase().contains(_searchQuery) ?? false) ||
              (u.shopName?.toLowerCase().contains(_searchQuery) ?? false) ||
              u.phoneNumber.contains(_searchQuery),
            ).toList();
          }

          users.sort((a, b) => b.averageRating.compareTo(a.averageRating));

          if (users.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.content_cut_outlined, size: 64, color: AppColors.gold),
                  SizedBox(height: 16),
                  Text('Sartaroshlar topilmadi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }

          final totalPages = (users.length / _kPageSize).ceil();
          final safeCurrentPage = _currentPage.clamp(1, totalPages);
          final pageUsers = users
              .skip((safeCurrentPage - 1) * _kPageSize)
              .take(_kPageSize)
              .toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(
                  children: [
                    Text(
                      'Jami: ${users.length} ta sartarosh',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: pageUsers.length,
                  itemBuilder: (context, index) {
                    final globalIndex = (safeCurrentPage - 1) * _kPageSize + index + 1;
                    return _BarberCard(
                      user: pageUsers[index],
                      isDark: isDark,
                      rowNumber: globalIndex,
                      onVerify: () => _verifyBarber(pageUsers[index]),
                      onDelete: () => _deleteUser(pageUsers[index]),
                    );
                  },
                ),
              ),
              if (totalPages > 1)
                _PaginationBar(
                  currentPage: safeCurrentPage,
                  totalPages: totalPages,
                  isDark: isDark,
                  onPageChanged: (p) => setState(() => _currentPage = p),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _verifyBarber(UserModel user) async {
    final isVerified = user.selectedBadge == 'Verified';
    await _db.collection('users').doc(user.uid).update({
      'selectedBadge': isVerified ? null : 'Verified',
    });
  }

  Future<void> _deleteUser(UserModel user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("O'chirishni tasdiqlang"),
        content: Text("'${user.name ?? user.phoneNumber}' sartaroshini o'chirmoqchimisiz?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Yo'q")),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text("O'chirish"),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _db.collection('users').doc(user.uid).delete();
    }
  }
}

class _PaginationBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final bool isDark;
  final ValueChanged<int> onPageChanged;

  const _PaginationBar({
    required this.currentPage,
    required this.totalPages,
    required this.isDark,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final pages = _visiblePages();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 0.5,
          ),
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _PageBtn(
            icon: Icons.chevron_left_rounded,
            enabled: currentPage > 1,
            isDark: isDark,
            onTap: () => onPageChanged(currentPage - 1),
          ),
          const SizedBox(width: 4),
          ...pages.map((p) => p == -1
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text('...', style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary)),
                )
              : _PageNumBtn(
                  page: p,
                  isActive: p == currentPage,
                  isDark: isDark,
                  onTap: () => onPageChanged(p),
                )),
          const SizedBox(width: 4),
          _PageBtn(
            icon: Icons.chevron_right_rounded,
            enabled: currentPage < totalPages,
            isDark: isDark,
            onTap: () => onPageChanged(currentPage + 1),
          ),
        ],
        ),
      ),
    );
  }

  List<int> _visiblePages() {
    if (totalPages <= 7) {
      return List.generate(totalPages, (i) => i + 1);
    }
    final pages = <int>[];
    pages.add(1);
    if (currentPage > 3) pages.add(-1);
    for (int p = (currentPage - 1).clamp(2, totalPages - 1);
        p <= (currentPage + 1).clamp(2, totalPages - 1);
        p++) {
      pages.add(p);
    }
    if (currentPage < totalPages - 2) pages.add(-1);
    pages.add(totalPages);
    return pages;
  }
}

class _PageBtn extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final bool isDark;
  final VoidCallback onTap;

  const _PageBtn({required this.icon, required this.enabled, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: enabled ? AppColors.gold.withOpacity(0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: enabled
                ? AppColors.gold.withOpacity(0.3)
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled
              ? AppColors.gold
              : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
        ),
      ),
    );
  }
}

class _PageNumBtn extends StatelessWidget {
  final int page;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  const _PageNumBtn({required this.page, required this.isActive, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: isActive ? AppColors.gold : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive
                ? AppColors.gold
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
        ),
        child: Center(
          child: Text(
            '$page',
            style: TextStyle(
              fontSize: 13,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              color: isActive
                  ? Colors.black
                  : (isDark ? AppColors.darkText : AppColors.lightText),
            ),
          ),
        ),
      ),
    );
  }
}

class _BarberCard extends StatelessWidget {
  final UserModel user;
  final bool isDark;
  final VoidCallback onVerify;
  final VoidCallback onDelete;
  final int rowNumber;

  const _BarberCard({
    required this.user,
    required this.isDark,
    required this.onVerify,
    required this.onDelete,
    required this.rowNumber,
  });

  @override
  Widget build(BuildContext context) {
    final isVerified = user.selectedBadge == 'Verified';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isVerified
              ? AppColors.gold.withOpacity(0.4)
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          width: isVerified ? 1 : 0.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            alignment: Alignment.center,
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              '$rowNumber',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ),
          Expanded(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              leading: Stack(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.gold.withOpacity(0.15),
                    backgroundImage: user.photoUrl != null
                        ? CachedNetworkImageProvider(user.photoUrl!)
                        : null,
                    child: user.photoUrl == null
                        ? Icon(
                            user.isSalon ? Icons.store_rounded : Icons.content_cut_rounded,
                            size: 22,
                            color: AppColors.gold,
                          )
                        : null,
                  ),
                  if (isVerified)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.gold,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? AppColors.darkCard : AppColors.lightCard,
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(Icons.check, size: 8, color: Colors.black),
                      ),
                    ),
                ],
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      user.shopName ?? user.name ?? "Noma'lum",
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ),
                  if (user.isSalon)
                    Container(
                      margin: const EdgeInsets.only(left: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF6B00).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text('Salon', style: TextStyle(fontSize: 10, color: Color(0xFFFF6B00), fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.phoneNumber,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                  if (user.averageRating > 0)
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 13, color: Color(0xFFFFB800)),
                        const SizedBox(width: 2),
                        Text(
                          '${user.averageRating.toStringAsFixed(1)} (${user.reviewCount})',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.info_outline_rounded, size: 18, color: AppColors.gold),
                    ),
                    onPressed: () => _showDetail(context),
                    tooltip: 'Batafsil',
                  ),
                  IconButton(
                    icon: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                    ),
                    onPressed: onDelete,
                    tooltip: "O'chirish",
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDetail(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFmt = DateFormat('dd.MM.yyyy');
    final isVerified = user.selectedBadge == 'Verified';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(
          24, 16, 24, 24 + MediaQuery.of(context).padding.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.gold.withOpacity(0.15),
                  backgroundImage: user.photoUrl != null
                      ? CachedNetworkImageProvider(user.photoUrl!)
                      : null,
                  child: user.photoUrl == null
                      ? Icon(
                          user.isSalon ? Icons.store_rounded : Icons.content_cut_rounded,
                          size: 28,
                          color: AppColors.gold,
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            user.shopName ?? user.name ?? "Noma'lum",
                            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                          ),
                          if (isVerified) ...[
                            const SizedBox(width: 6),
                            const Icon(Icons.verified_rounded, size: 16, color: AppColors.gold),
                          ],
                        ],
                      ),
                      if (user.name != null && user.shopName != null)
                        Text(
                          user.name!,
                          style: TextStyle(
                            fontSize: 13,
                            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          ),
                        ),
                      Text(
                        user.phoneNumber,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
            const SizedBox(height: 12),
            _DetailRow(label: "Tartib raqam", value: "#$rowNumber", isDark: isDark),
            if (user.address != null)
              _DetailRow(label: "Manzil", value: user.address!, isDark: isDark),
            _DetailRow(label: "Tur", value: user.isSalon ? "Salon" : "Sartarosh", isDark: isDark),
            if (user.averageRating > 0)
              _DetailRow(
                label: "Reyting",
                value: '${user.averageRating.toStringAsFixed(1)} ⭐ (${user.reviewCount} ta)',
                isDark: isDark,
              ),
            _DetailRow(label: "Badge", value: user.selectedBadge ?? "Yo'q", isDark: isDark),
            _DetailRow(label: "Ro'yxatdan o'tgan", value: dateFmt.format(user.createdAt), isDark: isDark),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  onVerify();
                },
                icon: Icon(isVerified ? Icons.remove_circle_outline_rounded : Icons.verified_rounded, size: 18),
                label: Text(isVerified ? "Verifikatsiyani olib tashlash" : "Verified badge berish"),
                style: FilledButton.styleFrom(
                  backgroundColor: isVerified ? AppColors.error : AppColors.gold,
                  foregroundColor: isVerified ? Colors.white : Colors.black,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _DetailRow({required this.label, required this.value, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(
            '$label:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
