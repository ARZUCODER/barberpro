import 'dart:io';
import 'package:barberpro/core/providers/user_data_provider.dart';
import 'package:barberpro/core/services/firestore_service.dart';
import 'package:barberpro/core/services/storage_service.dart';
import 'package:barberpro/features/home_client/presentation/providers/home_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditBarberProfileScreen extends ConsumerStatefulWidget {
  const EditBarberProfileScreen({super.key});

  @override
  ConsumerState<EditBarberProfileScreen> createState() =>
      _EditBarberProfileScreenState();
}

class _EditBarberProfileScreenState
    extends ConsumerState<EditBarberProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _shopNameController;
  File? _imageFile;
  String? _networkImageUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final barber = ref.read(barberUserProvider).value;
    _nameController = TextEditingController(text: barber?.name ?? '');
    _shopNameController = TextEditingController(text: barber?.shopName ?? '');
    _networkImageUrl = barber?.photoUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _shopNameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await ref.read(storageServiceProvider).pickImage();
    if (image != null) {
      setState(() {
        _imageFile = image;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final barberId = ref.read(barberUserProvider).value?.uid;
    if (barberId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      String? newImageUrl = _networkImageUrl;

      if (_imageFile != null) {
        newImageUrl = await ref
            .read(storageServiceProvider)
            .uploadProfileImage(barberId, _imageFile!);
      }

      final dataToUpdate = {
        'name': _nameController.text.trim(),
        'shopName': _shopNameController.text.trim(),
        if (newImageUrl != null) 'photoUrl': newImageUrl,
      };

      await ref
          .read(firestoreServiceProvider)
          .updateUser(barberId, dataToUpdate);

      ref.invalidate(barberUserProvider);
      ref.invalidate(barbersProvider);

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("common_success".tr())));
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("common_error".tr() + ": $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("barberProfile_edit_personal".tr()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundImage: _imageFile != null
                          ? FileImage(_imageFile!)
                          : (_networkImageUrl != null
                          ? CachedNetworkImageProvider(_networkImageUrl!)
                          : null) as ImageProvider?,
                      child: _imageFile == null && _networkImageUrl == null
                          ? const Icon(Icons.person, size: 60)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: IconButton(
                        icon: CircleAvatar(
                          backgroundColor: Theme.of(context).primaryColor,
                          child: const Icon(Icons.edit,
                              size: 20, color: Colors.black),
                        ),
                        onPressed: _pickImage,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _nameController,
                decoration:
                InputDecoration(labelText: "barberSetup_yourName".tr()),
                validator: (v) =>
                v!.trim().isEmpty ? "auth_nameRequiredError".tr() : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _shopNameController,
                decoration:
                InputDecoration(labelText: "barberSetup_shopName".tr()),
                validator: (v) => v!.trim().isEmpty
                    ? "barberSetup_shopNameRequired".tr()
                    : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveProfile,
                child: _isLoading
                    ? const SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                        strokeWidth: 3, color: Colors.black))
                    : Text("common_save".tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}