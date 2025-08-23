import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/admin_product_service.dart';
import '../models/product_model.dart';

// Admin Product Service Provider
final adminProductServiceProvider = Provider<AdminProductService>((ref) {
  return AdminProductService();
});

// Admin Products List Provider
final adminProductsProvider = FutureProvider.autoDispose<List<ProductModel>>((ref) async {
  final adminService = ref.read(adminProductServiceProvider);
  try {
    return await adminService.getAllProducts();
  } catch (e) {
    debugPrint('🔴 [ADMIN_PRODUCTS_PROVIDER] Error: $e');
    throw Exception('Failed to load products: $e');
  }
});

// Add Product Provider
final addProductProvider = FutureProvider.autoDispose.family<String?, Map<String, dynamic>>((ref, productData) async {
  final adminService = ref.read(adminProductServiceProvider);
  try {
    return await adminService.addProduct(
      name: productData['name'] as String,
      description: productData['description'] as String,
      price: productData['price'] as double,
      category: productData['category'] as String,
      subCategory: productData['subCategory'] as String,
      stockQuantity: productData['stockQuantity'] as int,
      unit: productData['unit'] as String,
      imageUrls: productData['imageUrls'] as List<String>?,
      imageFile: productData['imageFile'] as File?,
      nutrition: productData['nutrition'] as ProductNutrition?,
      plantingGuide: productData['plantingGuide'] as PlantingGuide?,
    );
  } catch (e) {
    debugPrint('🔴 [ADD_PRODUCT_PROVIDER] Error: $e');
    throw Exception('Failed to add product: $e');
  }
});

// Update Product Provider
final updateProductProvider = FutureProvider.autoDispose.family<bool, Map<String, dynamic>>((ref, productData) async {
  final adminService = ref.read(adminProductServiceProvider);
  try {
    await adminService.updateProduct(
      productId: productData['productId'] as String,
      name: productData['name'] as String?,
      description: productData['description'] as String?,
      price: productData['price'] as double?,
      category: productData['category'] as String?,
      subCategory: productData['subCategory'] as String?,
      stockQuantity: productData['stockQuantity'] as int?,
      unit: productData['unit'] as String?,
      isAvailable: productData['isAvailable'] as bool?,
      isFeatured: productData['isFeatured'] as bool?,
      isOrganic: productData['isOrganic'] as bool?,
      existingImageUrls: productData['existingImageUrls'] as List<String>?,
      newImageFile: productData['newImageFile'] as File?,
      imagesToDelete: productData['imagesToDelete'] as List<String>?,
      nutrition: productData['nutrition'] as ProductNutrition?,
      plantingGuide: productData['plantingGuide'] as PlantingGuide?,
    );
    return true;
  } catch (e) {
    debugPrint('🔴 [UPDATE_PRODUCT_PROVIDER] Error: $e');
    throw Exception('Failed to update product: $e');
  }
});

// Delete Product Provider
final deleteProductProvider = FutureProvider.autoDispose.family<bool, String>((ref, productId) async {
  final adminService = ref.read(adminProductServiceProvider);
  try {
    await adminService.deleteProduct(productId: productId);
    return true;
  } catch (e) {
    debugPrint('🔴 [DELETE_PRODUCT_PROVIDER] Error: $e');
    throw Exception('Failed to delete product: $e');
  }
});

// Product Stats Provider
final productStatsProvider = FutureProvider.autoDispose((ref) async {
  final adminService = ref.read(adminProductServiceProvider);
  try {
    return await adminService.getCategoriesWithStats();
  } catch (e) {
    debugPrint('🔴 [PRODUCT_STATS_PROVIDER] Error: $e');
    throw Exception('Failed to load product stats: $e');
  }
});

// Low Stock Products Provider
final lowStockProductsProvider = FutureProvider.autoDispose((ref) async {
  final adminService = ref.read(adminProductServiceProvider);
  try {
    return await adminService.getLowStockProducts();
  } catch (e) {
    debugPrint('🔴 [LOW_STOCK_PROVIDER] Error: $e');
    throw Exception('Failed to load low stock products: $e');
  }
});

// Product Categories Provider with Stats
final productCategoriesWithStatsProvider = FutureProvider.autoDispose((ref) async {
  final adminService = ref.read(adminProductServiceProvider);
  try {
    return await adminService.getCategoriesWithStats();
  } catch (e) {
    debugPrint('🔴 [CATEGORIES_STATS_PROVIDER] Error: $e');
    throw Exception('Failed to load category stats: $e');
  }
});
