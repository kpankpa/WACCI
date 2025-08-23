import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class FirebaseStorageService {
  static final FirebaseStorageService _instance = FirebaseStorageService._internal();
  factory FirebaseStorageService() => _instance;
  FirebaseStorageService._internal();

  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Delete an image from Firebase Storage using its URL
  Future<void> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      debugPrint('🔴 Error deleting image: $e');
      throw Exception('Failed to delete image: $e');
    }
  }

  /// Upload product image to Firebase Storage
  Future<String?> uploadProductImage({
    required String productId,
    required Uint8List imageData,
    required String fileName,
    int imageIndex = 0,
  }) async {
    try {
      final String path = 'products/$productId/images/${imageIndex}_$fileName';
      final Reference ref = _storage.ref().child(path);
      
      // Set metadata for better file management
      final SettableMetadata metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'productId': productId,
          'imageIndex': imageIndex.toString(),
          'uploadedAt': DateTime.now().toIso8601String(),
        },
      );

      final UploadTask uploadTask = ref.putData(imageData, metadata);
      final TaskSnapshot snapshot = await uploadTask;
      
      if (snapshot.state == TaskState.success) {
        final String downloadUrl = await ref.getDownloadURL();
        debugPrint('✅ Image uploaded successfully: $downloadUrl');
        return downloadUrl;
      } else {
        debugPrint('❌ Upload failed with state: ${snapshot.state}');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Error uploading image: $e');
      return null;
    }
  }

  /// Upload multiple product images
  Future<List<String>> uploadProductImages({
    required String productId,
    required List<Uint8List> imagesData,
    required List<String> fileNames,
  }) async {
    final List<String> uploadedUrls = [];
    
    for (int i = 0; i < imagesData.length; i++) {
      final String? url = await uploadProductImage(
        productId: productId,
        imageData: imagesData[i],
        fileName: fileNames[i],
        imageIndex: i,
      );
      
      if (url != null) {
        uploadedUrls.add(url);
      }
    }
    
    return uploadedUrls;
  }

  /// Delete product image from Firebase Storage
  Future<bool> deleteProductImage(String imageUrl) async {
    try {
      final Reference ref = _storage.refFromURL(imageUrl);
      await ref.delete();
      debugPrint('✅ Image deleted successfully: $imageUrl');
      return true;
    } catch (e) {
      debugPrint('❌ Error deleting image: $e');
      return false;
    }
  }

  /// Delete all images for a product
  Future<bool> deleteAllProductImages(String productId) async {
    try {
      final Reference ref = _storage.ref().child('products/$productId/images');
      final ListResult result = await ref.listAll();
      
      // Delete all files in the directory
      for (final Reference fileRef in result.items) {
        await fileRef.delete();
      }
      
      debugPrint('✅ All images deleted for product: $productId');
      return true;
    } catch (e) {
      debugPrint('❌ Error deleting product images: $e');
      return false;
    }
  }

  /// Get all image URLs for a product
  Future<List<String>> getProductImageUrls(String productId) async {
    try {
      final Reference ref = _storage.ref().child('products/$productId/images');
      final ListResult result = await ref.listAll();
      
      final List<String> urls = [];
      for (final Reference fileRef in result.items) {
        final String url = await fileRef.getDownloadURL();
        urls.add(url);
      }
      
      return urls;
    } catch (e) {
      debugPrint('❌ Error getting product image URLs: $e');
      return [];
    }
  }

  /// Upload category image
  Future<String?> uploadCategoryImage({
    required String categoryId,
    required Uint8List imageData,
    required String fileName,
  }) async {
    try {
      final String path = 'categories/$categoryId/$fileName';
      final Reference ref = _storage.ref().child(path);
      
      final SettableMetadata metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'categoryId': categoryId,
          'uploadedAt': DateTime.now().toIso8601String(),
        },
      );

      final UploadTask uploadTask = ref.putData(imageData, metadata);
      final TaskSnapshot snapshot = await uploadTask;
      
      if (snapshot.state == TaskState.success) {
        final String downloadUrl = await ref.getDownloadURL();
        return downloadUrl;
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error uploading category image: $e');
      return null;
    }
  }

  /// Upload user profile image
  Future<String?> uploadUserProfileImage({
    required String userId,
    required Uint8List imageData,
    required String fileName,
  }) async {
    try {
      final String path = 'users/$userId/profile/$fileName';
      final Reference ref = _storage.ref().child(path);
      
      final SettableMetadata metadata = SettableMetadata(
        contentType: 'image/jpeg',
        customMetadata: {
          'userId': userId,
          'uploadedAt': DateTime.now().toIso8601String(),
        },
      );

      final UploadTask uploadTask = ref.putData(imageData, metadata);
      final TaskSnapshot snapshot = await uploadTask;
      
      if (snapshot.state == TaskState.success) {
        final String downloadUrl = await ref.getDownloadURL();
        return downloadUrl;
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error uploading profile image: $e');
      return null;
    }
  }

  /// Get storage usage statistics
  Future<Map<String, dynamic>> getStorageStats() async {
    try {
      final Reference root = _storage.ref();
      final ListResult result = await root.listAll();
      
      int totalFiles = 0;
      int totalSize = 0;
      
      // This is a simplified version - in production you'd want more detailed stats
      for (final Reference ref in result.items) {
        totalFiles++;
        try {
          final FullMetadata metadata = await ref.getMetadata();
          totalSize += metadata.size ?? 0;
        } catch (e) {
          // Skip files that can't be accessed
        }
      }
      
      return {
        'totalFiles': totalFiles,
        'totalSize': totalSize,
        'totalSizeMB': (totalSize / 1024 / 1024).toStringAsFixed(2),
      };
    } catch (e) {
      debugPrint('❌ Error getting storage stats: $e');
      return {
        'totalFiles': 0,
        'totalSize': 0,
        'totalSizeMB': '0.00',
      };
    }
  }
}
