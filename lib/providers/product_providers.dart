import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

// Product service provider
final productServiceProvider = Provider<ProductService>((ref) {
  return ProductService();
});

// All products provider
final allProductsProvider = FutureProvider<List<ProductModel>>((ref) {
  final productService = ref.watch(productServiceProvider);
  return productService.getProducts();
});

// Featured products provider
final featuredProductsProvider = FutureProvider<List<ProductModel>>((ref) {
  final productService = ref.watch(productServiceProvider);
  return productService.getProducts(limit: 10);
});

// Products by category provider
final productsByCategoryProvider = FutureProvider.family<List<ProductModel>, String>((ref, category) {
  final productService = ref.watch(productServiceProvider);
  return productService.getProducts(category: category);
});

// Search products provider
final searchProductsProvider = FutureProvider.family<List<ProductModel>, String>((ref, query) {
  final productService = ref.watch(productServiceProvider);
  return productService.getProducts(searchQuery: query);
});

// Related products provider
final relatedProductsProvider = FutureProvider.family<List<ProductModel>, Map<String, String>>((ref, params) {
  final productService = ref.watch(productServiceProvider);
  return productService.getProducts(category: params['category']!, limit: 5);
});

// Low stock products provider (admin)
final lowStockProductsProvider = FutureProvider<List<ProductModel>>((ref) {
  final productService = ref.watch(productServiceProvider);
  return productService.getProducts();
});

// Product by ID provider
final productByIdProvider = FutureProvider.family<ProductModel?, String>((ref, productId) {
  final productService = ref.watch(productServiceProvider);
  return productService.getProductById(productId);
});
