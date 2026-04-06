// lib/services/storage_service.dart
// Handles image uploads to Firebase Storage

import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  // ─── Upload Single Image ──────────────────────────────────────────────────────
  /// Uploads an image file to Firebase Storage and returns the download URL
  Future<String> uploadProductImage({
    required File imageFile,
    required String sellerId,
  }) async {
    try {
      final fileName = '${_uuid.v4()}.jpg';
      final ref = _storage.ref().child('products/$sellerId/$fileName');

      // Upload with metadata
      final uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      // Wait for upload to complete
      final snapshot = await uploadTask;

      // Return download URL
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw 'Failed to upload image: $e';
    }
  }

  // ─── Upload Multiple Images ───────────────────────────────────────────────────
  /// Uploads multiple images and returns list of download URLs
  Future<List<String>> uploadMultipleImages({
    required List<File> imageFiles,
    required String sellerId,
  }) async {
    try {
      final List<Future<String>> uploadFutures = imageFiles
          .map((file) => uploadProductImage(imageFile: file, sellerId: sellerId))
          .toList();

      // Upload all concurrently
      return await Future.wait(uploadFutures);
    } catch (e) {
      throw 'Failed to upload images: $e';
    }
  }

  // ─── Upload Profile Image ─────────────────────────────────────────────────────
  Future<String> uploadProfileImage({
    required File imageFile,
    required String userId,
  }) async {
    try {
      final ref = _storage.ref().child('profiles/$userId/avatar.jpg');
      final uploadTask = ref.putFile(
        imageFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw 'Failed to upload profile image: $e';
    }
  }

  // ─── Delete Image ─────────────────────────────────────────────────────────────
  Future<void> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      // Silently fail if image doesn't exist
    }
  }
}
