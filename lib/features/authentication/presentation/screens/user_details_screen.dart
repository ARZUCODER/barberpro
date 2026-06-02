// lib/features/authentication/presentation/screens/user_details_screen.dart

import 'package:barberpro/data/models/user_model.dart';
import 'package:barberpro/features/authentication/data/repositories/auth_repository.dart';
import 'package:barberpro/features/barber_setup/presentation/screens/add_services_screen.dart';
import 'package:barberpro/features/security/presentation/screens/security_setup_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';

final salonSearchProvider =
FutureProvider.family<List<UserModel>, String>((ref, query) async {
  if (query.length < 2) return [];
  final snapshot = await FirebaseFirestore.instance
      .collection('users')
      .where('isSalon', isEqualTo: true)
      .where('shopName', isGreaterThanOrEqualTo: query)
      .where('shopName', isLessThanOrEqualTo: '$query\uf8ff')
      .limit(10)
      .get();
  return snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList();
});

class UserDetailsScreen extends ConsumerStatefulWidget {
  final UserRole selectedRole;
  final String? phoneNumber;
  const UserDetailsScreen({super.key, required this.selectedRole, this.phoneNumber});

  @override
  ConsumerState<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends ConsumerState<UserDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _shopNameController = TextEditingController();
  final _experienceController = TextEditingController();

  UserModel? _selectedSalon;
  int _workMode = 0;
  bool _isLoading = false;

  bool get _isBarber => widget.selectedRole == UserRole.barber;

  Future<void> _saveAndProceed() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isBarber && _workMode == 1 && _selectedSalon == null) {
      _showError("Iltimos, ishlaydigan saloningizni tanlang");
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (!_isBarber) {
        await ref.read(authRepositoryProvider).createClient(
          _nameController.text.trim(),
          phoneNumber: widget.phoneNumber,
        );
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const SecuritySetupScreen()), (route) => false);
        }
      } else {
        String shopName;
        String? salonId;
        String? salonName;
        bool isSalonOwner = (_workMode == 2);

        if (_workMode == 0) {
          shopName = _shopNameController.text.trim();
        } else if (_workMode == 1) {
          shopName = _selectedSalon!.shopName!;
          salonId = _selectedSalon!.uid;
          salonName = _selectedSalon!.shopName;
        } else {
          shopName = _shopNameController.text.trim();
        }

        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => AddServicesScreen(
            name: _nameController.text.trim(),
            shopName: shopName,
            experience: _experienceController.text.trim(),
            salonId: salonId,
            salonName: salonName,
            isSalonOwner: isSalonOwner,
            // phoneNumber ni keyingi ekranga uzatish shart emas, chunki u `createBarber`
            // chaqirilganda ishlatiladi, u esa eng oxirgi ekranda bo'ladi.
            // Biz bu ma'lumotni zanjir bo'ylab uzatib boramiz.
          ),
        ));
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) {
        // Agar AddServicesScreen ga o'tsak, bu yerda loadingni to'xtatishimiz kerak
        // chunki bu ekran orqada ochiq qoladi.
        if (widget.selectedRole == UserRole.barber) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  void _showError(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _openSalonSearch() async {
    final result = await showSearch<UserModel?>(
      context: context,
      delegate: SalonSearchDelegate(ref),
    );
    if (result != null) {
      setState(() {
        _selectedSalon = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isBarber ? "Sartarosh Profili" : "Mijoz Profili"),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(24.0),
                  children: [
                    Text(
                      _isBarber
                          ? "Karyerangizni boshlash uchun ma'lumotlarni to'ldiring"
                          : "Xizmatlardan foydalanish uchun o'zingizni tanishtiring",
                      style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    _buildCommonFields(),
                    if (_isBarber) _buildBarberSpecificFields(context),
                  ],
                ),
              ),
              _buildFooter(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommonFields() {
    return TextFormField(
      controller: _nameController,
      decoration: const InputDecoration(
        labelText: "Ism va Familiya",
        hintText: "Masalan: Alisher Zokirov",
        prefixIcon: Icon(Icons.person_outline),
      ),
      validator: (v) => (v == null || v.trim().length < 3) ? "To'liq ism kiriting" : null,
    );
  }

  Widget _buildBarberSpecificFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        TextFormField(
          controller: _experienceController,
          decoration: const InputDecoration(
            labelText: "Tajriba (yil)",
            prefixIcon: Icon(Icons.work_history_outlined),
          ),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (v) => (v == null || v.isEmpty) ? "Tajribani kiriting" : null,
        ),
        const SizedBox(height: 24),
        Text("Faoliyat turi", style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        _buildSelectionCard(
          title: "Mustaqil Sartarosh",
          subtitle: "O'z joyingizda yoki ijarada ishlaysiz",
          value: 0,
          icon: Icons.person,
        ),
        _buildSelectionCard(
          title: "Salonga Qo'shilish",
          subtitle: "Mavjud barbershop xodimi sifatida",
          value: 1,
          icon: Icons.group_add,
        ),
        _buildSelectionCard(
          title: "Yangi Salon Ochish",
          subtitle: "Barbershop egasi (Admin)",
          value: 2,
          icon: Icons.store,
        ),
        const SizedBox(height: 24),
        if (_workMode == 0 || _workMode == 2)
          TextFormField(
            controller: _shopNameController,
            decoration: InputDecoration(
              labelText: _workMode == 2 ? "Yangi Salon Nomi" : "Ishjoyi Nomi / Brand",
              prefixIcon: const Icon(Icons.branding_watermark),
              helperText: _workMode == 2
                  ? "Bu nom mijozlarga 'Salonlar' bo'limida ko'rinadi"
                  : "Mijozlar sizni shu nom orqali tanishadi",
            ),
            validator: (v) => (v == null || v.trim().isEmpty) ? "Nomini kiriting" : null,
          ),
        if (_workMode == 1)
          InkWell(
            onTap: _openSalonSearch,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: "Salonni Tanlang",
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              ),
              child: _selectedSalon == null
                  ? const Text("Salonni qidirish uchun bosing...", style: TextStyle(color: Colors.grey))
                  : Text(_selectedSalon!.shopName!, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
      ],
    );
  }

  Widget _buildSelectionCard({required String title, required String subtitle, required int value, required IconData icon}) {
    final isSelected = _workMode == value;
    return Card(
      elevation: isSelected ? 2 : 0,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
              color: isSelected ? Theme.of(context).primaryColor : Colors.grey.withOpacity(0.3),
              width: isSelected ? 1.5 : 1
          )
      ),
      color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.05) : Theme.of(context).cardColor,
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => setState(() {
          _workMode = value;
          _selectedSalon = null;
          _shopNameController.clear();
        }),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(icon, color: isSelected ? Theme.of(context).primaryColor : Colors.grey),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Theme.of(context).primaryColor : null
                    )),
                    Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
              ),
              if (isSelected) Icon(Icons.check_circle, color: Theme.of(context).primaryColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _saveAndProceed,
        child: _isLoading
            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 3, color: Colors.black))
            : Text(_isBarber ? "Keyingi bosqich" : "Saqlash"),
      ),
    );
  }
}

class SalonSearchDelegate extends SearchDelegate<UserModel?> {
  final WidgetRef ref;
  SalonSearchDelegate(this.ref);

  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
  ];

  @override
  Widget? buildLeading(BuildContext context) =>
      IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));

  @override
  Widget buildResults(BuildContext context) => _buildSuggestions(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildSuggestions(context);

  Widget _buildSuggestions(BuildContext context) {
    final salonsAsync = ref.watch(salonSearchProvider(query));
    return salonsAsync.when(
      data: (salons) {
        if (query.isEmpty) return const Center(child: Text("Salon nomini kiriting..."));
        if (salons.isEmpty) return const Center(child: Text("Salon topilmadi."));

        return ListView.builder(
          itemCount: salons.length,
          itemBuilder: (context, index) {
            final salon = salons[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: salon.photoUrl != null ? CachedNetworkImageProvider(salon.photoUrl!) : null,
                child: salon.photoUrl == null ? const Icon(Icons.store) : null,
              ),
              title: Text(salon.shopName ?? "Noma'lum salon"),
              subtitle: Text(salon.address ?? "Manzil kiritilmagan"),
              onTap: () => close(context, salon),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e,s) => const Center(child: Text("Xatolik!")),
    );
  }
}