import 'package:barberpro/core/providers/user_data_provider.dart';
import 'package:barberpro/core/services/firestore_service.dart';
import 'package:barberpro/core/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:easy_localization/easy_localization.dart';

class BackgroundSelectionScreen extends ConsumerStatefulWidget {
  const BackgroundSelectionScreen({super.key});

  @override
  ConsumerState<BackgroundSelectionScreen> createState() =>
      _BackgroundSelectionScreenState();
}

class _BackgroundSelectionScreenState
    extends ConsumerState<BackgroundSelectionScreen> {
  bool _isLoading = false;

  Future<void> _uploadBackground() async {
    final barberId = ref.read(barberUserProvider).value?.uid;
    if (barberId == null) return;

    final imageFile = await ref.read(storageServiceProvider).pickImage();
    if (imageFile == null) return;

    setState(() => _isLoading = true);

    try {
      final imageUrl = await ref
          .read(storageServiceProvider)
          .uploadProfileBackgroundImage(barberId, imageFile);

      await ref
          .read(firestoreServiceProvider)
          .updateUser(barberId, {'profileBackgroundUrl': imageUrl});

      ref.invalidate(barberUserProvider);

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("common_success".tr())));
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("common_error".tr())));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("background_title".tr())),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator()
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: _uploadBackground,
              icon: const Icon(Icons.upload_file),
              label: Text("background_upload".tr()),
            ),
          ],
        ),
      ),
    );
  }
}