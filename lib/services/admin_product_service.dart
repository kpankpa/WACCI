import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/product_model.dart';

class AdminProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<List<ProductModel>> getAllProducts() async {
    try {
      final querySnapshot = await _firestore.collection('products').get();
      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch products: $e');
    }
  }

  Future<String> addProduct({
    required String name,
    required String description,
    required double price,
    required String category,
    required String subCategory,
    required int stockQuantity,
    required String unit,
    List<String>? imageUrls,
    File? imageFile,
    ProductNutrition? nutrition,
    PlantingGuide? plantingGuide,
  }) async {
    try {
      List<String> finalImageUrls = imageUrls ?? [];
      
      // Upload image if provided
      if (imageFile != null) {
        final uploadedImageUrl = await _uploadImage(imageFile, name);
        finalImageUrls.add(uploadedImageUrl);
      }

      final product = ProductModel(
        id: '', // Will be set by Firestore
        name: name,
        description: description,
        price: price,
        category: category,
        subCategory: subCategory,
        imageUrls: finalImageUrls,
        stockQuantity: stockQuantity,
        unit: unit,
        isAvailable: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        nutrition: nutrition,
        plantingGuide: plantingGuide,
      );

      final docRef = await _firestore
          .collection('products')
          .add(product.toMap());

      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add product: $e');
    }
  }

  Future<void> updateProduct({
    required String productId,
    String? name,
    String? description,
    double? price,
    String? category,
    String? subCategory,
    int? stockQuantity,
    String? unit,
    bool? isAvailable,
    bool? isFeatured,
    bool? isOrganic,
    List<String>? existingImageUrls,
    File? newImageFile,
    List<String>? imagesToDelete,
    ProductNutrition? nutrition,
    PlantingGuide? plantingGuide,
  }) async {
    try {
      Map<String, dynamic> updateData = {};

      if (name != null) updateData['name'] = name;
      if (description != null) updateData['description'] = description;
      if (price != null) updateData['price'] = price;
      if (category != null) updateData['category'] = category;
      if (subCategory != null) updateData['subCategory'] = subCategory;
      if (stockQuantity != null) updateData['stockQuantity'] = stockQuantity;
      if (unit != null) updateData['unit'] = unit;
      if (isAvailable != null) updateData['isAvailable'] = isAvailable;
      if (isFeatured != null) updateData['isFeatured'] = isFeatured;
      if (isOrganic != null) updateData['isOrganic'] = isOrganic;
      if (nutrition != null) updateData['nutrition'] = nutrition.toMap();
      if (plantingGuide != null) updateData['plantingGuide'] = plantingGuide.toMap();

      // Handle image deletions first
      if (imagesToDelete != null && imagesToDelete.isNotEmpty) {
        for (final imageUrl in imagesToDelete) {
          await _deleteImage(imageUrl);
        }
      }

      // Handle new image upload
      List<String> finalImageUrls = existingImageUrls ?? [];
      if (newImageFile != null) {
        final uploadedImageUrl = await _uploadImage(newImageFile, name ?? productId);
        finalImageUrls.add(uploadedImageUrl);
      }

      // Update image URLs
      updateData['imageUrls'] = finalImageUrls;
      updateData['updatedAt'] = DateTime.now();

      await _firestore
          .collection('products')
          .doc(productId)
          .update(updateData);
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }

  Future<void> deleteProduct({required String productId}) async {
    try {
      final doc = await _firestore
          .collection('products')
          .doc(productId)
          .get();

      if (doc.exists) {
        final data = doc.data();
        final imageUrls = data?['imageUrls'] as List<dynamic>?;

        // Delete images from storage if they exist
        if (imageUrls != null && imageUrls.isNotEmpty) {
          for (final imageUrl in imageUrls) {
            if (imageUrl is String && imageUrl.isNotEmpty) {
              await _deleteImage(imageUrl);
            }
          }
        }

        await _firestore
            .collection('products')
            .doc(productId)
            .delete();
      }
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }

  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      final querySnapshot = await _firestore
          .collection('products')
          .where('category', isEqualTo: category)
          .get();

      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch products by category: $e');
    }
  }

  Future<Map<String, int>> getCategoriesWithStats() async {
    try {
      final querySnapshot = await _firestore.collection('products').get();
      final Map<String, int> categoryCounts = {};

      for (final doc in querySnapshot.docs) {
        final category = doc.data()['category'] as String?;
        if (category != null) {
          categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;
        }
      }

      return categoryCounts;
    } catch (e) {
      throw Exception('Failed to fetch category statistics: $e');
    }
  }

  Future<int> getTotalProductCount() async {
    try {
      final querySnapshot = await _firestore.collection('products').get();
      return querySnapshot.docs.length;
    } catch (e) {
      throw Exception('Failed to get total product count: $e');
    }
  }

  Future<List<ProductModel>> getLowStockProducts({int threshold = 10}) async {
    try {
      final querySnapshot = await _firestore
          .collection('products')
          .where('stockQuantity', isLessThanOrEqualTo: threshold)
          .get();

      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch low stock products: $e');
    }
  }

  Future<String> _uploadImage(File imageFile, String productName) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_$productName';
      final ref = _storage.ref().child('products/$fileName');
      
      final uploadTask = await ref.putFile(imageFile);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  Future<void> _deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      print('Failed to delete image: $e');
    }
  }
}
