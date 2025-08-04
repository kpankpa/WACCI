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
  final productService = ref.watch(productServiceProvider);
  return await productService.getProducts(
    limit: filters.limit,
    category: filters.category,
    searchQuery: filters.searchQuery,
    minPrice: filters.minPrice,
    maxPrice: filters.maxPrice,
    isOrganic: filters.isOrganic,
  );
});

// Featured products provider
final featuredProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final productService = ref.watch(productServiceProvider);
  return await productService.getFeaturedProducts();
});

// Product categories provider
final categoriesProvider = FutureProvider<List<String>>((ref) async {
  final productService = ref.watch(productServiceProvider);
  return await productService.getCategories();
});

// Single product provider
final productProvider = FutureProvider.family<ProductModel, String>((ref, productId) async {
  final productService = ref.watch(productServiceProvider);
  return await productService.getProductById(productId);
});

// Related products provider
final relatedProductsProvider = FutureProvider.family<List<ProductModel>, ProductModel>((ref, product) async {
  final productService = ref.watch(productServiceProvider);
  return await productService.getRelatedProducts(product);
});

// Products by category provider
final productsByCategoryProvider = FutureProvider.family<List<ProductModel>, String>((ref, category) async {
  final productService = ref.watch(productServiceProvider);
  return await productService.getProductsByCategory(category);
});

// Search products provider
final searchProductsProvider = FutureProvider.family<List<ProductModel>, SearchParams>((ref, params) async {
  final productService = ref.watch(productServiceProvider);
  return await productService.searchProducts(
    params.query,
    category: params.category,
    limit: params.limit,
  );
});

// Price range provider
final priceRangeProvider = FutureProvider<Map<String, double>>((ref) async {
  final productService = ref.watch(productServiceProvider);
  return await productService.getPriceRange();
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
  final productService = ref.watch(productServiceProvider);
  
  return await productService.getProducts(
    limit: filters.limit,
    category: filters.category,
    searchQuery: filters.searchQuery,
    minPrice: filters.minPrice,
    maxPrice: filters.maxPrice,
    isOrganic: filters.isOrganic,
  );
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
      
      final productService = ref.read(productServiceProvider);
      final products = await productService.getProducts(
        limit: filters.limit,
        category: filters.category,
        searchQuery: filters.searchQuery,
        minPrice: filters.minPrice,
        maxPrice: filters.maxPrice,
        isOrganic: filters.isOrganic,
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
      
      final productService = ref.read(productServiceProvider);
      final newProducts = await productService.getProducts(
        limit: filters.limit,
        lastDocument: _lastDocument,
        category: filters.category,
        searchQuery: filters.searchQuery,
        minPrice: filters.minPrice,
        maxPrice: filters.maxPrice,
        isOrganic: filters.isOrganic,
      );
      
      if (newProducts.isEmpty) {
        _hasMore = false;
      } else {
        final updatedProducts = [...currentProducts, ...newProducts];
        state = AsyncValue.data(updatedProducts);
        _hasMore = newProducts.length >= filters.limit;
      }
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
