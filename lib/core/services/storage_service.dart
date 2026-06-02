import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService(FirebaseStorage.instance);
});

class StorageService {
  final FirebaseStorage _storage;
  StorageService(this._storage);

  Future<File?> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 1024,
    );
    if (pickedFile != null) {
      return File(pickedFile.path);
    }
    return null;
  }

  Future<String> uploadProfileImage(String uid, File image) async {
    final ref = _storage.ref('profile_pictures/$uid.jpg');
    final uploadTask = await ref.putFile(image);
    return await uploadTask.ref.getDownloadURL();
  }

  Future<String> uploadProfileBackgroundImage(String uid, File image) async {
    final ref = _storage.ref('profile_backgrounds/$uid.jpg');
    final uploadTask = await ref.putFile(image);
    return await uploadTask.ref.getDownloadURL();
  }

  Future<String> uploadPortfolioImage(String barberId, File image) async {
    final imageId = const Uuid().v4();
    final ref = _storage.ref('portfolio/$barberId/$imageId.jpg');
    final uploadTask = await ref.putFile(image);
    return await uploadTask.ref.getDownloadURL();
  }

  Future<void> deleteImage(String imageUrl) async {
    if (imageUrl.startsWith('gs://') ||
        imageUrl.startsWith('https://firebasestorage.googleapis.com')) {
      try {
        await _storage.refFromURL(imageUrl).delete();
      } catch (e) {
      }
    }
  }
}