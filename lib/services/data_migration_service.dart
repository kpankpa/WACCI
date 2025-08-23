import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../data/wacci_product_data.dart';
import '../services/firebase_storage_service.dart';
import '../models/product_model.dart';

class DataMigrationService {
  static final DataMigrationService _instance = DataMigrationService._internal();
  factory DataMigrationService() => _instance;
  DataMigrationService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorageService _storageService = FirebaseStorageService();

  /// Migrate WACCI products to Firebase
  Future<bool> migrateWACCIProductsToFirebase() async {
    try {
      debugPrint('🚀 [MIGRATION] Starting WACCI products migration to Firebase...');
      
      final List<ProductModel> wacciProducts = WACCIProductData.wacciProducts;
      int successCount = 0;
      int errorCount = 0;
      
      for (int i = 0; i < wacciProducts.length; i++) {
        final product = wacciProducts[i];
        debugPrint('📦 [MIGRATION] Processing product ${i + 1}/${wacciProducts.length}: ${product.name}');
        
        try {
          // Download and upload images to Firebase Storage
          List<String> firebaseImageUrls = [];
          
          for (int imageIndex = 0; imageIndex < product.imageUrls.length; imageIndex++) {
            final imageUrl = product.imageUrls[imageIndex];
            
            try {
              debugPrint('📸 [MIGRATION] Downloading image ${imageIndex + 1}: $imageUrl');
              
              final response = await http.get(Uri.parse(imageUrl));
              if (response.statusCode == 200) {
                final Uint8List imageData = response.bodyBytes;
                
                final String? uploadedUrl = await _storageService.uploadProductImage(
                  productId: product.id,
                  imageData: imageData,
                  fileName: 'image_$imageIndex.jpg',
                  imageIndex: imageIndex,
                );
                
                if (uploadedUrl != null) {
                  firebaseImageUrls.add(uploadedUrl);
                  debugPrint('✅ [MIGRATION] Image uploaded successfully');
                } else {
                  debugPrint('❌ [MIGRATION] Failed to upload image');
                }
              } else {
                debugPrint('❌ [MIGRATION] Failed to download image: ${response.statusCode}');
              }
            } catch (e) {
              debugPrint('❌ [MIGRATION] Error processing image: $e');
              // Continue with other images
            }
          }
          
          // Create product data for Firestore
          final Map<String, dynamic> productData = {
            'id': product.id,
            'name': product.name,
            'description': product.description,
            'price': product.price,
            'category': product.category,
            'subCategory': product.subCategory,
            'imageUrls': firebaseImageUrls.isNotEmpty ? firebaseImageUrls : product.imageUrls,
            'stockQuantity': product.stockQuantity,
            'unit': product.unit,
            'isAvailable': product.isAvailable,
            'isFeatured': product.isFeatured,
            'isOrganic': product.isOrganic,
            'averageRating': product.averageRating,
            'reviewCount': product.reviewCount,
            'tags': product.tags,
            'weight': product.weight,
            'brand': product.brand,
            'origin': product.origin,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          };
          
          // Save to Firestore
          await _firestore.collection('products').doc(product.id).set(productData);
          
          successCount++;
          debugPrint('✅ [MIGRATION] Product migrated successfully: ${product.name}');
          
        } catch (e) {
          errorCount++;
          debugPrint('❌ [MIGRATION] Error migrating product ${product.name}: $e');
        }
        
        // Add a small delay to avoid overwhelming Firebase
        await Future.delayed(const Duration(milliseconds: 500));
      }
      
      debugPrint('🎉 [MIGRATION] Migration completed!');
      debugPrint('✅ Successfully migrated: $successCount products');
      debugPrint('❌ Failed to migrate: $errorCount products');
      
      return errorCount == 0;
      
    } catch (e) {
      debugPrint('❌ [MIGRATION] Migration failed: $e');
      return false;
    }
  }

  /// Migrate categories to Firebase
  Future<bool> migrateCategoriestoFirebase() async {
    try {
      debugPrint('🚀 [MIGRATION] Starting categories migration to Firebase...');
      
      final categories = [
        {
          'id': 'fruits',
          'name': 'Fruits',
          'description': 'Fresh tropical and seasonal fruits',
          'imageUrl': 'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=400&h=300&fit=crop',
          'subCategories': ['Citrus', 'Tropical', 'Berries', 'Stone Fruits'],
          'isActive': true,
          'sortOrder': 1,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'vegetables',
          'name': 'Vegetables',
          'description': 'Fresh vegetables and leafy greens',
          'imageUrl': 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=400&h=300&fit=crop',
          'subCategories': ['Leafy Greens', 'Root Vegetables', 'Peppers', 'Herbs'],
          'isActive': true,
          'sortOrder': 2,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'grains',
          'name': 'Grains & Cereals',
          'description': 'Local grains, rice, and cereals',
          'imageUrl': 'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=400&h=300&fit=crop',
          'subCategories': ['Rice', 'Millet', 'Maize', 'Wheat'],
          'isActive': true,
          'sortOrder': 3,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'legumes',
          'name': 'Legumes',
          'description': 'Beans, peas, and other legumes',
          'imageUrl': 'https://images.unsplash.com/photo-1583114887-0bac0e122b45?w=400&h=300&fit=crop',
          'subCategories': ['Beans', 'Peas', 'Lentils', 'Groundnuts'],
          'isActive': true,
          'sortOrder': 4,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'roots_tubers',
          'name': 'Roots & Tubers',
          'description': 'Yam, cassava, plantain, and other staples',
          'imageUrl': 'https://images.unsplash.com/photo-1582284540020-8acbe03f4924?w=400&h=300&fit=crop',
          'subCategories': ['Yam', 'Cassava', 'Plantain', 'Sweet Potato'],
          'isActive': true,
          'sortOrder': 5,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'spices',
          'name': 'Spices & Seasonings',
          'description': 'Local spices and seasonings',
          'imageUrl': 'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=400&h=300&fit=crop',
          'subCategories': ['Dried Spices', 'Fresh Herbs', 'Seasonings', 'Pepper'],
          'isActive': true,
          'sortOrder': 6,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'id': 'organic',
          'name': 'Organic Products',
          'description': 'Certified organic agricultural products',
          'imageUrl': 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=400&h=300&fit=crop',
          'subCategories': ['Organic Fruits', 'Organic Vegetables', 'Organic Grains'],
          'isActive': true,
          'sortOrder': 7,
          'createdAt': FieldValue.serverTimestamp(),
        },
      ];
      
      int successCount = 0;
      
      for (final category in categories) {
        try {
          await _firestore.collection('categories').doc(category['id'] as String).set(category);
          successCount++;
          debugPrint('✅ [MIGRATION] Category migrated: ${category['name']}');
        } catch (e) {
          debugPrint('❌ [MIGRATION] Error migrating category ${category['name']}: $e');
        }
      }
      
      debugPrint('🎉 [MIGRATION] Categories migration completed! Migrated $successCount categories');
      return successCount == categories.length;
      
    } catch (e) {
      debugPrint('❌ [MIGRATION] Categories migration failed: $e');
      return false;
    }
  }

  /// Check if products exist in Firebase
  Future<bool> checkFirebaseProductsExist() async {
    try {
      final snapshot = await _firestore.collection('products').limit(1).get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint('❌ [MIGRATION] Error checking Firebase products: $e');
      return false;
    }
  }

  /// Check if categories exist in Firebase
  Future<bool> checkFirebaseCategoriesExist() async {
    try {
      final snapshot = await _firestore.collection('categories').limit(1).get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint('❌ [MIGRATION] Error checking Firebase categories: $e');
      return false;
    }
  }

  /// Run complete migration with optional force flag
  Future<bool> runCompleteMigration({bool force = false}) async {
    try {
      debugPrint('🚀 [MIGRATION] Starting complete WACCI data migration...');
      if (force) {
        debugPrint('⚠️ [MIGRATION] Force mode enabled - will overwrite existing data');
      }
      
      // Check if data already exists
      final productsExist = await checkFirebaseProductsExist();
      final categoriesExist = await checkFirebaseCategoriesExist();
      
      bool success = true;
      
      // Migrate categories first
      if (!categoriesExist || force) {
        if (force && categoriesExist) {
          debugPrint('📂 [MIGRATION] Force migrating categories (overwriting existing)...');
        } else {
          debugPrint('📂 [MIGRATION] Migrating categories...');
        }
        success = await migrateCategoriestoFirebase() && success;
      } else {
        debugPrint('📂 [MIGRATION] Categories already exist, skipping...');
      }
      
      // Then migrate products
      if (!productsExist || force) {
        if (force && productsExist) {
          debugPrint('📦 [MIGRATION] Force migrating products (overwriting existing)...');
        } else {
          debugPrint('📦 [MIGRATION] Migrating products...');
        }
        success = await migrateWACCIProductsToFirebase() && success;
      } else {
        debugPrint('📦 [MIGRATION] Products already exist, skipping...');
      }
      
      if (success) {
        debugPrint('🎉 [MIGRATION] Complete migration successful!');
      } else {
        debugPrint('❌ [MIGRATION] Migration completed with some errors');
      }
      
      return success;
      
    } catch (e) {
      debugPrint('❌ [MIGRATION] Complete migration failed: $e');
      return false;
    }
  }
}
