import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/features/ai_stylist/data/models/promo_code_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shimmer/shimmer.dart';

class AdminPromoCodesScreen extends StatefulWidget {
  const AdminPromoCodesScreen({super.key});

  @override
  State<AdminPromoCodesScreen> createState() => _AdminPromoCodesScreenState();
}

class _AdminPromoCodesScreenState extends State<AdminPromoCodesScreen> {
  final _db = FirebaseFirestore.instance;
  final _dateFormat = DateFormat('dd.MM.yyyy');

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Promo Kodlar'),
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.icon(
              onPressed: _showCreateDialog,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Yangi Kod'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: Colors.black,
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _db
            .collection('promoCodes')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snap.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.error),
                  const SizedBox(height: 12),
                  Text('Xatolik: ${snap.error}'),
                  const SizedBox(height: 12),
                  const Text(
                    'Firestore indexni aktivlashtiring:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  const SelectableText(
                    'firebase deploy --only firestore:indexes',
                    style: TextStyle(fontFamily: 'monospace', color: AppColors.gold),
                  ),
                ],
              ),
            );
          }

          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.confirmation_number_outlined, size: 64, color: AppColors.gold),
                  const SizedBox(height: 16),
                  const Text(
                    'Hali promo kodlar yo\'q',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  const Text('Yangi kod yaratish uchun + tugmasini bosing'),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _showCreateDialog,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Yangi Promo Kod'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.gold,
                      foregroundColor: Colors.black,
                    ),
                  ),
                ],
              ),
            );
          }

          final codes = snap.data!.docs.map((doc) {
            return PromoCodeModel.fromMap(doc.id, doc.data() as Map<String, dynamic>);
          }).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: codes.length,
            itemBuilder: (_, i) => _PromoCodeCard(
              code: codes[i],
              dateFormat: _dateFormat,
              onToggle: () => _toggleActive(codes[i]),
              onDelete: () => _deleteCode(codes[i]),
              onEdit: () => _showEditDialog(codes[i]),
              onUsers: () => _showUsersSheet(codes[i]),
              onCopy: () {
                Clipboard.setData(ClipboardData(text: codes[i].code));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Kod nusxalandi: ${codes[i].code}'),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.all(16),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _toggleActive(PromoCodeModel code) async {
    await _db.collection('promoCodes').doc(code.id).update({
      'isActive': !code.isActive,
    });
  }

  void _showUsersSheet(PromoCodeModel code) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PromoUsersSheet(code: code, db: _db),
    );
  }

  Future<void> _deleteCode(PromoCodeModel code) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("O'chirishni tasdiqlang"),
        content: Text("'${code.code}' kodini o'chirmoqchimisiz?"),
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
      await _db.collection('promoCodes').doc(code.id).delete();
    }
  }

  void _showCreateDialog() {
    final codeCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final maxUsageCtrl = TextEditingController(text: '100');
    bool isUnlimited = true;
    DateTime? expiresAt;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialog) => Dialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.gold.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.confirmation_number_outlined, color: AppColors.gold),
                          ),
                          const SizedBox(width: 12),
                          const Text('Yangi Promo Kod',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(height: 20),

                      TextField(
                        controller: codeCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'Kod (masalan: PREMIUM2025)',
                          prefixIcon: Icon(Icons.tag_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),

                      TextField(
                        controller: descCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Tavsif (ixtiyoriy)',
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Checkbox(
                            value: isUnlimited,
                            onChanged: (v) => setStateDialog(() => isUnlimited = v ?? true),
                            activeColor: AppColors.gold,
                          ),
                          const Text('Cheksiz foydalanish'),
                        ],
                      ),

                      if (!isUnlimited) ...[
                        const SizedBox(height: 8),
                        TextField(
                          controller: maxUsageCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(
                            labelText: 'Maksimal foydalanish soni',
                            prefixIcon: Icon(Icons.people_outline),
                          ),
                        ),
                      ],

                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: DateTime.now().add(const Duration(days: 30)),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                          );
                          if (picked != null) {
                            setStateDialog(() => expiresAt = picked);
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.darkBorder),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_outlined, size: 20),
                              const SizedBox(width: 12),
                              Text(
                                expiresAt != null
                                    ? 'Amal qilish muddati: ${DateFormat('dd.MM.yyyy').format(expiresAt!)}'
                                    : 'Muddatsiz (ixtiyoriy)',
                                style: TextStyle(
                                  color: expiresAt != null ? null : Colors.grey,
                                ),
                              ),
                              if (expiresAt != null) ...[
                                const Spacer(),
                                GestureDetector(
                                  onTap: () => setStateDialog(() => expiresAt = null),
                                  child: const Icon(Icons.close, size: 18, color: Colors.grey),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Bekor qilish'),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: () async {
                              final code = codeCtrl.text.trim().toUpperCase();
                              if (code.isEmpty) return;
                              await _db.collection('promoCodes').add({
                                'code': code,
                                'description': descCtrl.text.trim(),
                                'isActive': true,
                                'isUnlimited': isUnlimited,
                                'maxUsage': isUnlimited ? -1 : int.tryParse(maxUsageCtrl.text) ?? 100,
                                'usageCount': 0,
                                'createdAt': Timestamp.now(),
                                'expiresAt': expiresAt != null ? Timestamp.fromDate(expiresAt!) : null,
                              });
                              if (ctx.mounted) Navigator.pop(ctx);
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: Colors.black,
                            ),
                            child: const Text('Yaratish'),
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
      },
    );
  }
  void _showEditDialog(PromoCodeModel existing) {
    final descCtrl = TextEditingController(text: existing.description);
    final maxUsageCtrl = TextEditingController(
      text: existing.isUnlimited ? '100' : existing.maxUsage.toString(),
    );
    bool isUnlimited = existing.isUnlimited;
    DateTime? expiresAt = existing.expiresAt;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.gold.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.edit_rounded, color: AppColors.gold),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Kodni tahrirlash',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                              Text(
                                existing.code,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    TextField(
                      controller: descCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Tavsif (ixtiyoriy)',
                        prefixIcon: Icon(Icons.description_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Checkbox(
                          value: isUnlimited,
                          onChanged: (v) => setStateDialog(() => isUnlimited = v ?? true),
                          activeColor: AppColors.gold,
                        ),
                        const Text('Cheksiz foydalanish'),
                      ],
                    ),

                    if (!isUnlimited) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: maxUsageCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(
                          labelText: 'Maksimal foydalanish soni',
                          prefixIcon: Icon(Icons.people_outline),
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: expiresAt ?? DateTime.now().add(const Duration(days: 30)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                        );
                        if (picked != null) setStateDialog(() => expiresAt = picked);
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.darkBorder),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, size: 20),
                            const SizedBox(width: 12),
                            Text(
                              expiresAt != null
                                  ? 'Muddat: ${DateFormat('dd.MM.yyyy').format(expiresAt!)}'
                                  : 'Muddatsiz (ixtiyoriy)',
                              style: TextStyle(color: expiresAt != null ? null : Colors.grey),
                            ),
                            if (expiresAt != null) ...[
                              const Spacer(),
                              GestureDetector(
                                onTap: () => setStateDialog(() => expiresAt = null),
                                child: const Icon(Icons.close, size: 18, color: Colors.grey),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Bekor qilish'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () async {
                            await _db.collection('promoCodes').doc(existing.id).update({
                              'description': descCtrl.text.trim(),
                              'isUnlimited': isUnlimited,
                              'maxUsage': isUnlimited ? -1 : int.tryParse(maxUsageCtrl.text) ?? 100,
                              'expiresAt': expiresAt != null ? Timestamp.fromDate(expiresAt!) : null,
                            });
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: Colors.black,
                          ),
                          child: const Text('Saqlash'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PromoCodeCard extends StatelessWidget {
  final PromoCodeModel code;
  final DateFormat dateFormat;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback onUsers;
  final VoidCallback onCopy;

  const _PromoCodeCard({
    required this.code,
    required this.dateFormat,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
    required this.onUsers,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = code.isActive
        ? (code.isExpired ? AppColors.warning : AppColors.success)
        : AppColors.error;
    final statusLabel = code.isActive
        ? (code.isExpired ? 'Muddati o\'tgan' : 'Faol')
        : 'O\'chirilgan';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: code.isActive
              ? (code.isExpired ? AppColors.warning.withOpacity(0.3) : AppColors.success.withOpacity(0.3))
              : AppColors.error.withOpacity(0.3),
          width: 0.8,
        ),
        boxShadow: isDark
            ? []
            : [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: onCopy,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.confirmation_number_outlined, size: 16, color: AppColors.gold),
                        const SizedBox(width: 6),
                        Text(
                          code.code,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            letterSpacing: 1.5,
                            color: AppColors.gold,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.copy_rounded, size: 14, color: AppColors.gold),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),

            if (code.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                code.description,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                ),
              ),
            ],

            const SizedBox(height: 12),
            Row(
              children: [
                _InfoChip(
                  icon: Icons.people_outline,
                  label: code.isUnlimited
                      ? 'Cheksiz'
                      : '${code.usageCount}/${code.maxUsage}',
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                if (code.expiresAt != null)
                  _InfoChip(
                    icon: Icons.calendar_today_outlined,
                    label: dateFormat.format(code.expiresAt!),
                    isDark: isDark,
                    color: code.isExpired ? AppColors.error : null,
                  ),
                const Spacer(),

                // Users who used it
                GestureDetector(
                  onTap: onUsers,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.group_outlined, color: AppColors.gold, size: 18),
                  ),
                ),
                const SizedBox(width: 8),

                // Edit
                GestureDetector(
                  onTap: onEdit,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.info.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.edit_rounded, color: AppColors.info, size: 17),
                  ),
                ),
                const SizedBox(width: 8),

                // Toggle
                GestureDetector(
                  onTap: onToggle,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: (code.isActive ? AppColors.success : AppColors.error).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      code.isActive ? Icons.toggle_on_rounded : Icons.toggle_off_rounded,
                      color: code.isActive ? AppColors.success : AppColors.error,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Delete
                GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.delete_outline_rounded, color: AppColors.error, size: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Promo foydalanuvchilar bottom sheet ──────────────────────────────────────

class _PromoUsersSheet extends StatelessWidget {
  final PromoCodeModel code;
  final FirebaseFirestore db;
  const _PromoUsersSheet({required this.code, required this.db});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Handle + header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Column(
              children: [
                Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkBorder : Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        code.code,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: AppColors.gold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'foydalanuvchilar',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isDark ? AppColors.darkText : AppColors.lightText,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.info.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${code.usageCount} ta',
                        style: const TextStyle(color: AppColors.info, fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, height: 1),
              ],
            ),
          ),

          // Users list
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: db
                  .collection('users')
                  .where('promoCode', isEqualTo: code.code)
                  .snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return Shimmer.fromColors(
                    baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                    highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: 5,
                      itemBuilder: (_, __) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  );
                }

                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.group_outlined, size: 52, color: isDark ? AppColors.darkTextTertiary : AppColors.lightTextTertiary),
                        const SizedBox(height: 12),
                        Text(
                          'Hali hech kim ishlatmagan',
                          style: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final uid = docs[index].id;
                    final name = data['name'] as String? ?? 'Noma\'lum';
                    final phone = data['phoneNumber'] as String? ?? '';
                    final photoUrl = data['photoUrl'] as String?;
                    final isBlocked = !(data['promoUnlocked'] as bool? ?? true);

                    return _UserRow(
                      uid: uid,
                      name: name,
                      phone: phone,
                      photoUrl: photoUrl,
                      isBlocked: isBlocked,
                      isDark: isDark,
                      db: db,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _UserRow extends StatelessWidget {
  final String uid;
  final String name;
  final String phone;
  final String? photoUrl;
  final bool isBlocked;
  final bool isDark;
  final FirebaseFirestore db;

  const _UserRow({
    required this.uid,
    required this.name,
    required this.phone,
    this.photoUrl,
    required this.isBlocked,
    required this.isDark,
    required this.db,
  });

  Future<void> _toggle(BuildContext context) async {
    final newVal = isBlocked; // toggle: if blocked → unblock (true), if not → block (false)
    await db.collection('users').doc(uid).update({'promoUnlocked': newVal});
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(newVal ? '$name — promo tiklandi' : '$name — promo bloklandi'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: newVal ? AppColors.success : AppColors.error,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isBlocked
              ? AppColors.error.withOpacity(0.3)
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          width: isBlocked ? 1 : 0.5,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundImage: photoUrl != null ? CachedNetworkImageProvider(photoUrl!) : null,
            backgroundColor: AppColors.gold.withOpacity(0.15),
            child: photoUrl == null
                ? Text(
                    name.isNotEmpty ? name[0].toUpperCase() : '?',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.gold),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                ),
                if (phone.isNotEmpty)
                  Text(
                    phone,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isBlocked)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('Bloklangan', style: TextStyle(fontSize: 11, color: AppColors.error, fontWeight: FontWeight.w600)),
            ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _toggle(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isBlocked
                    ? AppColors.success.withOpacity(0.12)
                    : AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                isBlocked ? 'Tiklash' : 'Bloklash',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isBlocked ? AppColors.success : AppColors.error,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;
  final Color? color;

  const _InfoChip({required this.icon, required this.label, required this.isDark, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardSecondary : AppColors.lightCardSecondary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: c),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: c, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
