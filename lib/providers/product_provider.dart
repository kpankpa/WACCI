import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/product_service.dart';
import '../models/product_model.dart';
import '../config/constants.dart';

// Product service provider
final productServiceProvider = Provider<ProductService>((ref) {
  return ProductService();
});

// Product list provider with filters
final productsProvider = FutureProvider.family<List<ProductModel>, ProductFilters>((ref, filters) async {
  print('🛍️ [PRODUCT_PROVIDER] Fetching products with filters...');
  print('🛍️ [PRODUCT_PROVIDER] Filters: ${filters.toString()}');
  
  final productService = ref.read(productServiceProvider);
  
  try {
    print('🛍️ [PRODUCT_PROVIDER] Calling product service...');
    // Always fetch from Firebase
    List<ProductModel> products = await productService.getProducts();
    print('🛍️ [PRODUCT_PROVIDER] Received ${products.length} products from service');
    
    // Apply filters
    if (filters.category != null && filters.category != 'All') {
      print('🛍️ [PRODUCT_PROVIDER] Applying category filter: ${filters.category}');
      final beforeCount = products.length;
      products = products.where((p) => p.category == filters.category).toList();
      print('🛍️ [PRODUCT_PROVIDER] Category filter applied: $beforeCount → ${products.length}');
    }
    
    if (filters.searchQuery != null && filters.searchQuery!.isNotEmpty) {
      print('🛍️ [PRODUCT_PROVIDER] Applying search filter: ${filters.searchQuery}');
      final query = filters.searchQuery!.toLowerCase();
      final beforeCount = products.length;
      products = products.where((p) => 
        p.name.toLowerCase().contains(query) ||
        p.description.toLowerCase().contains(query) ||
        p.tags.any((tag) => tag.toLowerCase().contains(query))
      ).toList();
      print('🛍️ [PRODUCT_PROVIDER] Search filter applied: $beforeCount → ${products.length}');
    }
    
    if (filters.minPrice != null) {
      print('🛍️ [PRODUCT_PROVIDER] Applying min price filter: \$${filters.minPrice}');
      final beforeCount = products.length;
      products = products.where((p) => p.price >= filters.minPrice!).toList();
      print('🛍️ [PRODUCT_PROVIDER] Min price filter applied: $beforeCount → ${products.length}');
    }
    
    if (filters.maxPrice != null) {
      print('🛍️ [PRODUCT_PROVIDER] Applying max price filter: \$${filters.maxPrice}');
      final beforeCount = products.length;
      products = products.where((p) => p.price <= filters.maxPrice!).toList();
      print('🛍️ [PRODUCT_PROVIDER] Max price filter applied: $beforeCount → ${products.length}');
    }
    
    if (filters.isOrganic != null) {
      print('🛍️ [PRODUCT_PROVIDER] Applying organic filter: ${filters.isOrganic}');
      final beforeCount = products.length;
      products = products.where((p) => p.isOrganic == filters.isOrganic).toList();
      print('🛍️ [PRODUCT_PROVIDER] Organic filter applied: $beforeCount → ${products.length}');
    }
    
    // Apply limit
    if (products.length > filters.limit) {
      print('🛍️ [PRODUCT_PROVIDER] Applying limit: ${filters.limit}');
      products = products.take(filters.limit).toList();
      print('🛍️ [PRODUCT_PROVIDER] Limit applied: ${products.length} products returned');
    }
    
    return products;
  } catch (e) {
    print('❌ [PRODUCT_PROVIDER] Error fetching products from Firebase: $e');
    throw Exception('Failed to fetch products from Firebase: $e');
  }
});

// Featured products provider
final featuredProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  print('🛍️ [FEATURED_PROVIDER] Fetching featured products from Firebase...');
  final productService = ref.read(productServiceProvider);
  try {
    final products = await productService.getFeaturedProducts();
    print('🛍️ [FEATURED_PROVIDER] Received ${products.length} featured products');
    return products;
  } catch (e) {
    print('❌ [FEATURED_PROVIDER] Error fetching featured products: $e');
    throw Exception('Failed to fetch featured products from Firebase: $e');
  }
});

// Product categories provider
final categoriesProvider = FutureProvider<List<String>>((ref) async {
  print('🛍️ [CATEGORIES_PROVIDER] Fetching categories from Firebase...');
  final productService = ref.read(productServiceProvider);
  try {
    final categories = await productService.getCategories();
    print('🛍️ [CATEGORIES_PROVIDER] Received ${categories.length} categories');
    return categories;
  } catch (e) {
    print('❌ [CATEGORIES_PROVIDER] Error fetching categories: $e');
    throw Exception('Failed to fetch categories from Firebase: $e');
  }
});

// Single product provider
final productProvider = FutureProvider.family<ProductModel, String>((ref, productId) async {
  print('🛍️ [PRODUCT_PROVIDER] Fetching product $productId from Firebase...');
  final productService = ref.read(productServiceProvider);
  try {
    final product = await productService.getProductById(productId);
    print('🛍️ [PRODUCT_PROVIDER] Received product: ${product.name}');
    return product;
  } catch (e) {
    print('❌ [PRODUCT_PROVIDER] Error fetching product $productId: $e');
    throw Exception('Failed to fetch product from Firebase: $e');
  }
});

// Related products provider
final relatedProductsProvider = FutureProvider.family<List<ProductModel>, ProductModel>((ref, product) async {
  print('🛍️ [RELATED_PROVIDER] Fetching related products for category: ${product.category}');
  final productService = ref.read(productServiceProvider);
  try {
    final allCategoryProducts = await productService.getProductsByCategory(product.category, limit: 6);
    // Exclude the current product and limit to 5
    final relatedProducts = allCategoryProducts
        .where((p) => p.id != product.id)
        .take(5)
        .toList();
    print('🛍️ [RELATED_PROVIDER] Received ${relatedProducts.length} related products');
    return relatedProducts;
  } catch (e) {
    print('❌ [RELATED_PROVIDER] Error fetching related products: $e');
    throw Exception('Failed to fetch related products from Firebase: $e');
  }
});

// Products by category provider
final productsByCategoryProvider = FutureProvider.family<List<ProductModel>, String>((ref, category) async {
  print('🛍️ [CATEGORY_PROVIDER] Fetching products for category: $category');
  final productService = ref.read(productServiceProvider);
  try {
    final products = await productService.getProductsByCategory(category);
    print('🛍️ [CATEGORY_PROVIDER] Received ${products.length} products for category: $category');
    return products;
  } catch (e) {
    print('❌ [CATEGORY_PROVIDER] Error fetching products for category $category: $e');
    throw Exception('Failed to fetch products from Firebase: $e');
  }
});

// Search products provider
final searchProductsProvider = FutureProvider.family<List<ProductModel>, SearchParams>((ref, params) async {
  print('🛍️ [SEARCH_PROVIDER] Searching for: ${params.query}');
  final productService = ref.read(productServiceProvider);
  try {
    final products = await productService.getProducts(
      searchQuery: params.query,
      category: params.category,
      limit: params.limit,
    );
    print('🛍️ [SEARCH_PROVIDER] Received ${products.length} search results');
    return products;
  } catch (e) {
    print('❌ [SEARCH_PROVIDER] Error searching products: $e');
    throw Exception('Failed to search products from Firebase: $e');
  }
});

// Price range provider
final priceRangeProvider = FutureProvider<Map<String, double>>((ref) async {
  print('🛍️ [PRICE_PROVIDER] Fetching price range from Firebase...');
  final productService = ref.read(productServiceProvider);
  try {
    final priceRange = await productService.getPriceRange();
    print('🛍️ [PRICE_PROVIDER] Price range: \$${priceRange['min']} - \$${priceRange['max']}');
    return priceRange;
  } catch (e) {
    print('❌ [PRICE_PROVIDER] Error fetching price range: $e');
    throw Exception('Failed to fetch price range from Firebase: $e');
  }
});

// Product filters state notifier
class ProductFiltersNotifier extends StateNotifier<ProductFilters> {
  ProductFiltersNotifier() : super(ProductFilters());

  void updateCategory(String? category) {
    state = state.copyWith(category: category);
  }

  void updateSearchQuery(String? query) {
    state = state.copyWith(searchQuery: query);
  }

  void updatePriceRange({double? minPrice, double? maxPrice}) {
    state = state.copyWith(minPrice: minPrice, maxPrice: maxPrice);
  }

  void updateOrganic(bool? isOrganic) {
    state = state.copyWith(isOrganic: isOrganic);
  }

  void updateLimit(int limit) {
    state = state.copyWith(limit: limit);
  }

  void clearFilters() {
    state = ProductFilters();
  }

  void resetSearch() {
    state = state.copyWith(searchQuery: null);
  }
}

// Product filters provider
final productFiltersProvider = StateNotifierProvider<ProductFiltersNotifier, ProductFilters>((ref) {
  return ProductFiltersNotifier();
});

// Filtered products provider that depends on filters
final filteredProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final filters = ref.watch(productFiltersProvider);
  
  print('🛍️ [FILTERED_PROVIDER] Applying filters: ${filters.toString()}');
  
  // Use the main products provider with filters
  return ref.watch(productsProvider(filters).future);
});

// Infinite scroll products notifier
class InfiniteProductsNotifier extends StateNotifier<AsyncValue<List<ProductModel>>> {
  final Ref ref;
  DocumentSnapshot? _lastDocument;
  bool _hasMore = true;
  ProductFilters? _currentFilters;

  InfiniteProductsNotifier(this.ref) : super(const AsyncValue.loading()) {
    loadInitialProducts();
  }

  Future<void> loadInitialProducts() async {
    state = const AsyncValue.loading();
    _lastDocument = null;
    _hasMore = true;
    
    try {
      final filters = ref.read(productFiltersProvider);
      _currentFilters = filters;
      
      // Fetch products from Firebase
      final productService = ref.read(productServiceProvider);
      var products = await productService.getProducts(
        category: filters.category != 'All' ? filters.category : null,
        searchQuery: filters.searchQuery,
        minPrice: filters.minPrice,
        maxPrice: filters.maxPrice,
        isOrganic: filters.isOrganic,
        onlyAvailable: true,
        limit: filters.limit,
      );
      
      state = AsyncValue.data(products);
      _hasMore = products.length >= filters.limit;
    } catch (error, stack) {
      state = AsyncValue.error(error, stack);
    }
  }

  Future<void> loadMoreProducts() async {
    if (!_hasMore || state.isLoading) return;
    
    final currentProducts = state.value ?? [];
    
    try {
      final filters = ref.read(productFiltersProvider);
      
      // Check if filters changed, if so reload from beginning
      if (_filtersChanged(filters)) {
        await loadInitialProducts();
        return;
      }
      
      // For local data, we'll just mark as no more since we don't have pagination
      _hasMore = false;
    } catch (error, stack) {
      state = AsyncValue.error(error, stack);
    }
  }

  bool _filtersChanged(ProductFilters newFilters) {
    return _currentFilters?.category != newFilters.category ||
           _currentFilters?.searchQuery != newFilters.searchQuery ||
           _currentFilters?.minPrice != newFilters.minPrice ||
           _currentFilters?.maxPrice != newFilters.maxPrice ||
           _currentFilters?.isOrganic != newFilters.isOrganic;
  }

  void refresh() {
    loadInitialProducts();
  }

  bool get hasMore => _hasMore;
}

// Infinite products provider
final infiniteProductsProvider = StateNotifierProvider<InfiniteProductsNotifier, AsyncValue<List<ProductModel>>>((ref) {
  return InfiniteProductsNotifier(ref);
});

// Data classes
class ProductFilters {
  final String? category;
  final String? searchQuery;
  final double? minPrice;
  final double? maxPrice;
  final bool? isOrganic;
  final int limit;

  const ProductFilters({
    this.category,
    this.searchQuery,
    this.minPrice,
    this.maxPrice,
    this.isOrganic,
    this.limit = AppConstants.productsPerPage,
  });

  ProductFilters copyWith({
    String? category,
    String? searchQuery,
    double? minPrice,
    double? maxPrice,
    bool? isOrganic,
    int? limit,
  }) {
    return ProductFilters(
      category: category ?? this.category,
      searchQuery: searchQuery ?? this.searchQuery,
      minPrice: minPrice ?? this.minPrice,
      maxPrice: maxPrice ?? this.maxPrice,
      isOrganic: isOrganic ?? this.isOrganic,
      limit: limit ?? this.limit,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductFilters &&
        other.category == category &&
        other.searchQuery == searchQuery &&
        other.minPrice == minPrice &&
        other.maxPrice == maxPrice &&
        other.isOrganic == isOrganic &&
        other.limit == limit;
  }

  @override
  int get hashCode {
    return Object.hash(category, searchQuery, minPrice, maxPrice, isOrganic, limit);
  }
}

class SearchParams {
  final String query;
  final String? category;
  final int limit;

  const SearchParams({
    required this.query,
    this.category,
    this.limit = AppConstants.productsPerPage,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SearchParams &&
        other.query == query &&
        other.category == category &&
        other.limit == limit;
  }

  @override
  int get hashCode => Object.hash(query, category, limit);
}
