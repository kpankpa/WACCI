import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'firebase_service.dart';

class StorageService {
  final FirebaseService _firebase = FirebaseService();
  
  FirebaseStorage get _storage => _firebase.storage;

  // Upload product image
  Future<String> uploadProductImage(File imageFile, String productId) async {
    try {
      final ref = _storage.ref().child('product_images').child('$productId.jpg');
      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw StorageException('Failed to upload product image: $e');
    }
  }

  // Upload multiple product images
  Future<List<String>> uploadProductImages(List<File> imageFiles, String productId) async {
    try {
      List<String> downloadUrls = [];
      
      for (int i = 0; i < imageFiles.length; i++) {
        final ref = _storage.ref().child('product_images').child('${productId}_$i.jpg');
        final uploadTask = ref.putFile(imageFiles[i]);
        final snapshot = await uploadTask;
        final downloadUrl = await snapshot.ref.getDownloadURL();
        downloadUrls.add(downloadUrl);
      }
      
      return downloadUrls;
    } catch (e) {
      throw StorageException('Failed to upload product images: $e');
    }
  }

  // Upload user profile image
  Future<String> uploadUserProfileImage(File imageFile, String userId) async {
    try {
      final ref = _storage.ref().child('user_profiles').child('$userId.jpg');
      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw StorageException('Failed to upload profile image: $e');
    }
  }

  // Upload category image
  Future<String> uploadCategoryImage(File imageFile, String categoryName) async {
    try {
      final ref = _storage.ref().child('category_images').child('$categoryName.jpg');
      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw StorageException('Failed to upload category image: $e');
    }
  }

  // Delete product image
  Future<void> deleteProductImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      throw StorageException('Failed to delete product image: $e');
    }
  }

  // Delete multiple product images
  Future<void> deleteProductImages(List<String> imageUrls) async {
    try {
      for (String imageUrl in imageUrls) {
        final ref = _storage.refFromURL(imageUrl);
        await ref.delete();
      }
    } catch (e) {
      throw StorageException('Failed to delete product images: $e');
    }
  }

  // Delete user profile image
  Future<void> deleteUserProfileImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      throw StorageException('Failed to delete profile image: $e');
    }
  }

  // Get download URL from path
  Future<String> getDownloadUrl(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getDownloadURL();
    } catch (e) {
      throw StorageException('Failed to get download URL: $e');
    }
  }

  // Upload file with custom path
  Future<String> uploadFile(File file, String path) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw StorageException('Failed to upload file: $e');
    }
  }

  // For web uploads (using Uint8List)
  Future<String> uploadWebFile(Uint8List data, String path, String contentType) async {
    try {
      final ref = _storage.ref().child(path);
      final metadata = SettableMetadata(contentType: contentType);
      final uploadTask = ref.putData(data, metadata);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw StorageException('Failed to upload web file: $e');
    }
  }

  // Get storage reference
  Reference getStorageRef(String path) {
    return _storage.ref().child(path);
  }

  // List files in a directory
  Future<List<Reference>> listFiles(String path) async {
    try {
      final ref = _storage.ref().child(path);
      final result = await ref.listAll();
      return result.items;
    } catch (e) {
      throw StorageException('Failed to list files: $e');
    }
  }

  // Get file metadata
  Future<FullMetadata> getFileMetadata(String path) async {
    try {
      final ref = _storage.ref().child(path);
      return await ref.getMetadata();
    } catch (e) {
      throw StorageException('Failed to get file metadata: $e');
    }
  }
}

// Custom storage exception
class StorageException implements Exception {
  final String message;
  
  StorageException(this.message);
  
  @override
  String toString() => 'StorageException: $message';
}
