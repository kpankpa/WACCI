import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../config/constants.dart';
import 'firebase_service.dart';

class ProductService {
  final FirebaseService _firebase = FirebaseService();
  
  CollectionReference get products => _firebase.products;

  // Get all products with pagination
  Future<List<ProductModel>> getProducts({
    int limit = 20,
    DocumentSnapshot? lastDocument,
    String? category,
    String? searchQuery,
    double? minPrice,
    double? maxPrice,
    bool? isOrganic,
    bool onlyAvailable = true,
  }) async {
    print('🛍️ [PRODUCT_SERVICE] Getting products...');
    print('🛍️ [PRODUCT_SERVICE] Category: $category');
    print('🛍️ [PRODUCT_SERVICE] Search: $searchQuery');
    print('🛍️ [PRODUCT_SERVICE] Limit: $limit');
    
    try {
      Query query = _firebase.firestore.collection(AppConstants.productsCollection);

      // Apply filters
      if (onlyAvailable) {
        query = query.where('isAvailable', isEqualTo: true);
      }

      if (category != null && category != 'All') {
        query = query.where('category', isEqualTo: category);
      }

      if (isOrganic != null) {
        query = query.where('isOrganic', isEqualTo: isOrganic);
      }

      if (minPrice != null) {
        query = query.where('price', isGreaterThanOrEqualTo: minPrice);
      }

      if (maxPrice != null) {
        query = query.where('price', isLessThanOrEqualTo: maxPrice);
      }

      // Order by created date (newest first) - simplified to avoid complex indexes
      query = query.orderBy('createdAt', descending: true);

      // Apply pagination
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      query = query.limit(limit);

      final querySnapshot = await query.get();
      
      List<ProductModel> products = querySnapshot.docs
          .map((doc) => ProductModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();

      // Apply search filter if provided (done locally for better search experience)
      if (searchQuery != null && searchQuery.isNotEmpty) {
        final searchLower = searchQuery.toLowerCase();
        products = products.where((product) {
          return product.name.toLowerCase().contains(searchLower) ||
                 product.description.toLowerCase().contains(searchLower) ||
                 product.tags.any((tag) => tag.toLowerCase().contains(searchLower));
        }).toList();
      }

      return products;
    } catch (e) {
      throw ProductException('Failed to get products: $e');
    }
  }

  // Get featured products
  Future<List<ProductModel>> getFeaturedProducts({int limit = 10}) async {
    try {
      final querySnapshot = await _firebase.firestore
          .collection(AppConstants.productsCollection)
          .where('isFeatured', isEqualTo: true)
          .where('isAvailable', isEqualTo: true)
          .limit(limit)
          .get();

      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw ProductException('Failed to get featured products: $e');
    }
  }

  // Get products by category
  Future<List<ProductModel>> getProductsByCategory(
    String category, {
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firebase.firestore
          .collection(AppConstants.productsCollection)
          .where('category', isEqualTo: category)
          .where('isAvailable', isEqualTo: true)
          .orderBy('createdAt', descending: true);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      query = query.limit(limit);

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ProductException('Failed to get products by category: $e');
    }
  }

  // Search products
  Future<List<ProductModel>> searchProducts(
    String searchQuery, {
    int limit = 20,
    String? category,
  }) async {
    try {
      Query query = _firebase.firestore
          .collection(AppConstants.productsCollection)
          .where('isAvailable', isEqualTo: true)
          .where('stockQuantity', isGreaterThan: 0);

      if (category != null && category != 'All') {
        query = query.where('category', isEqualTo: category);
      }

      final querySnapshot = await query.limit(100).get(); // Get more for better search

      List<ProductModel> products = querySnapshot.docs
          .map((doc) => ProductModel.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();

      // Filter by search query
      final searchLower = searchQuery.toLowerCase();
      products = products.where((product) {
        return product.name.toLowerCase().contains(searchLower) ||
               product.description.toLowerCase().contains(searchLower) ||
               product.tags.any((tag) => tag.toLowerCase().contains(searchLower)) ||
               product.subCategory.toLowerCase().contains(searchLower);
      }).toList();

      // Sort by relevance (exact name matches first)
      products.sort((a, b) {
        final aNameMatch = a.name.toLowerCase().contains(searchLower);
        final bNameMatch = b.name.toLowerCase().contains(searchLower);
        
        if (aNameMatch && !bNameMatch) return -1;
        if (!aNameMatch && bNameMatch) return 1;
        
        return b.averageRating.compareTo(a.averageRating);
      });

      return products.take(limit).toList();
    } catch (e) {
      throw ProductException('Failed to search products: $e');
    }
  }

  // Get product by ID
  Future<ProductModel> getProductById(String productId) async {
    try {
      final doc = await _firebase.firestore
          .collection(AppConstants.productsCollection)
          .doc(productId)
          .get();

      if (!doc.exists) {
        throw ProductException('Product not found');
      }

      return ProductModel.fromMap(doc.id, doc.data()!);
    } catch (e) {
      throw ProductException('Failed to get product: $e');
    }
  }

  // Get related products
  Future<List<ProductModel>> getRelatedProducts(
    ProductModel product, {
    int limit = 6,
  }) async {
    try {
      final querySnapshot = await _firebase.firestore
          .collection(AppConstants.productsCollection)
          .where('category', isEqualTo: product.category)
          .where('isAvailable', isEqualTo: true)
          .where('stockQuantity', isGreaterThan: 0)
          .where(FieldPath.documentId, isNotEqualTo: product.id)
          .limit(limit)
          .get();

      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw ProductException('Failed to get related products: $e');
    }
  }

  // Get product categories
  Future<List<String>> getCategories() async {
    try {
      final querySnapshot = await _firebase.firestore
          .collection(AppConstants.productsCollection)
          .where('isAvailable', isEqualTo: true)
          .get();

      Set<String> categories = {};
      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        if (data['category'] != null) {
          categories.add(data['category'] as String);
        }
      }

      List<String> categoryList = categories.toList();
      categoryList.sort();
      categoryList.insert(0, 'All');
      
      return categoryList;
    } catch (e) {
      throw ProductException('Failed to get categories: $e');
    }
  }

  // Add product (admin only)
  Future<String> addProduct(ProductModel product) async {
    try {
      final docRef = await _firebase.firestore
          .collection(AppConstants.productsCollection)
          .add(product.toMap());

      // Update the product with the generated ID
      await docRef.update({'id': docRef.id});

      return docRef.id;
    } catch (e) {
      throw ProductException('Failed to add product: $e');
    }
  }

  // Update product (admin only)
  Future<void> updateProduct(ProductModel product) async {
    try {
      await _firebase.firestore
          .collection(AppConstants.productsCollection)
          .doc(product.id)
          .update(product.toMap());
    } catch (e) {
      throw ProductException('Failed to update product: $e');
    }
  }

  // Delete product (admin only)
  Future<void> deleteProduct(String productId) async {
    try {
      await _firebase.firestore
          .collection(AppConstants.productsCollection)
          .doc(productId)
          .delete();
    } catch (e) {
      throw ProductException('Failed to delete product: $e');
    }
  }

  // Update stock quantity
  Future<void> updateStock(String productId, int newQuantity) async {
    try {
      await _firebase.firestore
          .collection(AppConstants.productsCollection)
          .doc(productId)
          .update({
        'stockQuantity': newQuantity,
        'updatedAt': FieldValue.serverTimestamp(),
        'isAvailable': newQuantity > 0,
      });
    } catch (e) {
      throw ProductException('Failed to update stock: $e');
    }
  }

  // Get price range for filtering
  Future<Map<String, double>> getPriceRange() async {
    try {
      final querySnapshot = await _firebase.firestore
          .collection(AppConstants.productsCollection)
          .where('isAvailable', isEqualTo: true)
          .orderBy('price')
          .get();

      if (querySnapshot.docs.isEmpty) {
        return {'min': 0.0, 'max': 100.0};
      }

      final prices = querySnapshot.docs
          .map((doc) => (doc.data()['price'] as num).toDouble())
          .toList();

      return {
        'min': prices.first,
        'max': prices.last,
      };
    } catch (e) {
      return {'min': 0.0, 'max': 1000.0}; // Default range
    }
  }
}

class ProductException implements Exception {
  final String message;
  ProductException(this.message);

  @override
  String toString() => message;
}
