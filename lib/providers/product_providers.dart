import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

// Product service provider
final productServiceProvider = Provider<ProductService>((ref) {
  return ProductService();
});

// All products provider
final allProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  print('🛍️ [ALL_PRODUCTS] Fetching all products from Firebase...');
  final productService = ref.read(productServiceProvider);
  try {
    final products = await productService.getProducts();
    print('🛍️ [ALL_PRODUCTS] Received ${products.length} products');
    return products;
  } catch (e) {
    print('❌ [ALL_PRODUCTS] Error fetching products: $e');
    throw Exception('Failed to fetch products from Firebase: $e');
  }
});

// Featured products provider
final featuredProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  print('🛍️ [FEATURED_PRODUCTS] Fetching featured products from Firebase...');
  final productService = ref.read(productServiceProvider);
  try {
    final products = await productService.getFeaturedProducts();
    print('🛍️ [FEATURED_PRODUCTS] Received ${products.length} featured products');
    return products;
  } catch (e) {
    print('❌ [FEATURED_PRODUCTS] Error fetching featured products: $e');
    throw Exception('Failed to fetch featured products from Firebase: $e');
  }
});

// Products by category provider
final productsByCategoryProvider = FutureProvider.family<List<ProductModel>, String>((ref, category) async {
  print('🛍️ [PRODUCTS_BY_CATEGORY] Fetching products for category: $category');
  final productService = ref.read(productServiceProvider);
  try {
    final products = await productService.getProductsByCategory(category);
    print('🛍️ [PRODUCTS_BY_CATEGORY] Received ${products.length} products for category: $category');
    return products;
  } catch (e) {
    print('❌ [PRODUCTS_BY_CATEGORY] Error fetching products for category $category: $e');
    throw Exception('Failed to fetch products from Firebase: $e');
  }
});

// Search products provider
final searchProductsProvider = FutureProvider.family<List<ProductModel>, String>((ref, query) async {
  print('🛍️ [SEARCH_PRODUCTS] Searching for: $query');
  final productService = ref.read(productServiceProvider);
  try {
    final products = await productService.getProducts(searchQuery: query);
    print('🛍️ [SEARCH_PRODUCTS] Received ${products.length} search results');
    return products;
  } catch (e) {
    print('❌ [SEARCH_PRODUCTS] Error searching products: $e');
    throw Exception('Failed to search products from Firebase: $e');
  }
});

// Related products provider
final relatedProductsProvider = FutureProvider.family<List<ProductModel>, ProductModel>((ref, product) async {
  print('🛍️ [RELATED_PRODUCTS] Fetching related products for category: ${product.category}');
  final productService = ref.read(productServiceProvider);
  try {
    final allCategoryProducts = await productService.getProductsByCategory(product.category, limit: 6);
    // Exclude the current product and limit to 5
    final relatedProducts = allCategoryProducts
        .where((p) => p.id != product.id)
        .take(5)
        .toList();
    print('🛍️ [RELATED_PRODUCTS] Received ${relatedProducts.length} related products');
    return relatedProducts;
  } catch (e) {
    print('❌ [RELATED_PRODUCTS] Error fetching related products: $e');
    throw Exception('Failed to fetch related products from Firebase: $e');
  }
});

// Low stock products provider (admin)
final lowStockProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  print('🛍️ [LOW_STOCK] Fetching low stock products from Firebase...');
  final productService = ref.read(productServiceProvider);
  try {
    final allProducts = await productService.getProducts(limit: 100);
    final lowStockProducts = allProducts.where((p) => p.stockQuantity < 10).toList();
    print('🛍️ [LOW_STOCK] Found ${lowStockProducts.length} low stock products');
    return lowStockProducts;
  } catch (e) {
    print('❌ [LOW_STOCK] Error fetching low stock products: $e');
    throw Exception('Failed to fetch low stock products from Firebase: $e');
  }
});

// Product by ID provider
final productByIdProvider = FutureProvider.family<ProductModel?, String>((ref, productId) async {
  print('🛍️ [PRODUCT_BY_ID] Fetching product $productId from Firebase...');
  final productService = ref.read(productServiceProvider);
  try {
    final product = await productService.getProductById(productId);
    print('🛍️ [PRODUCT_BY_ID] Found product: ${product.name}');
    return product;
  } catch (e) {
    print('❌ [PRODUCT_BY_ID] Error fetching product $productId: $e');
    return null;
  }
});
