import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category_model.dart';
import '../services/firebase_service.dart';

// Category service provider
final categoryServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

// Categories provider
final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final firebase = ref.read(categoryServiceProvider);
  
  try {
    // Fetch categories from Firebase
    final snapshot = await firebase.categories
        .where('isActive', isEqualTo: true)
        .orderBy('sortOrder')
        .get();
    
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return CategoryModel(
        id: doc.id,
        name: data['name'] ?? '',
        description: data['description'] ?? '',
        imageUrl: data['imageUrl'] ?? '',
        subCategories: List<String>.from(data['subCategories'] ?? []),
        isActive: data['isActive'] ?? true,
        sortOrder: data['sortOrder'] ?? 0,
      );
    }).toList();
  } catch (e) {
    // Fallback to default categories if Firebase fails
    return [
      CategoryModel(
        id: 'fruits',
        name: 'Fruits',
        description: 'Fresh tropical and seasonal fruits',
        imageUrl: 'https://images.unsplash.com/photo-1610832958506-aa56368176cf?w=400&h=300&fit=crop',
        subCategories: ['Citrus', 'Tropical', 'Berries', 'Stone Fruits'],
        isActive: true,
        sortOrder: 1,
      ),
      CategoryModel(
        id: 'vegetables',
        name: 'Vegetables',
        description: 'Fresh vegetables and leafy greens',
        imageUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=400&h=300&fit=crop',
        subCategories: ['Leafy Greens', 'Root Vegetables', 'Peppers', 'Herbs'],
        isActive: true,
        sortOrder: 2,
      ),
      CategoryModel(
        id: 'grains',
        name: 'Grains & Cereals',
        description: 'Local grains, rice, and cereals',
        imageUrl: 'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=400&h=300&fit=crop',
        subCategories: ['Rice', 'Millet', 'Maize', 'Wheat'],
        isActive: true,
        sortOrder: 3,
      ),
      CategoryModel(
        id: 'legumes',
        name: 'Legumes',
        description: 'Beans, peas, and other legumes',
        imageUrl: 'https://images.unsplash.com/photo-1583114887-0bac0e122b45?w=400&h=300&fit=crop',
        subCategories: ['Beans', 'Peas', 'Lentils', 'Groundnuts'],
        isActive: true,
        sortOrder: 4,
      ),
      CategoryModel(
        id: 'roots_tubers',
        name: 'Roots & Tubers',
        description: 'Yam, cassava, plantain, and other staples',
        imageUrl: 'https://images.unsplash.com/photo-1582284540020-8acbe03f4924?w=400&h=300&fit=crop',
        subCategories: ['Yam', 'Cassava', 'Plantain', 'Sweet Potato'],
        isActive: true,
        sortOrder: 5,
      ),
      CategoryModel(
        id: 'spices',
        name: 'Spices & Seasonings',
        description: 'Local spices and seasonings',
        imageUrl: 'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?w=400&h=300&fit=crop',
        subCategories: ['Dried Spices', 'Fresh Herbs', 'Seasonings', 'Pepper'],
        isActive: true,
        sortOrder: 6,
      ),
      CategoryModel(
        id: 'organic',
        name: 'Organic Products',
        description: 'Certified organic agricultural products',
        imageUrl: 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=400&h=300&fit=crop',
        subCategories: ['Organic Fruits', 'Organic Vegetables', 'Organic Grains'],
        isActive: true,
        sortOrder: 7,
      ),
    ];
  }
});

// Category by ID provider
final categoryByIdProvider = FutureProvider.family<CategoryModel?, String>((ref, categoryId) async {
  final categories = await ref.watch(categoriesProvider.future);
  return categories.firstWhere(
    (category) => category.id == categoryId,
    orElse: () => CategoryModel(
      id: categoryId,
      name: 'Unknown Category',
      description: '',
      imageUrl: '',
      subCategories: [],
      isActive: false,
      sortOrder: 0,
    ),
  );
});

// Products count by category provider
final productCountByCategoryProvider = FutureProvider.family<int, String>((ref, categoryId) async {
  final firebase = ref.read(categoryServiceProvider);
  
  try {
    final snapshot = await firebase.products
        .where('category', isEqualTo: categoryId)
        .where('isAvailable', isEqualTo: true)
        .count()
        .get();
    
    return snapshot.count ?? 0;
  } catch (e) {
    return 0;
  }
});

// Category names provider - for admin forms
final categoryNamesProvider = FutureProvider<List<String>>((ref) async {
  final categories = await ref.watch(categoriesProvider.future);
  return categories.map((category) => category.name).toList();
});
