import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../services/firebase_service.dart';

// Product Category model for WACCI data structure
class ProductCategory {
  final String id;
  final String name;
  final String description;
  final String image;
  final List<String> subcategories;

  ProductCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.image,
    required this.subcategories,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image': image,
      'subcategories': subcategories,
    };
  }
}

class WACCIProductData {
  static final FirebaseService _firebase = FirebaseService();

  // WACCI Real Product Categories
  static final List<ProductCategory> wacciCategories = [
    ProductCategory(
      id: 'cereals',
      name: 'Cereals & Grains',
      description: 'High-yield cereal varieties developed by WACCI',
      image: 'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=400',
      subcategories: ['Maize', 'Rice', 'Sorghum', 'Millet'],
    ),
    ProductCategory(
      id: 'legumes',
      name: 'Legumes & Pulses',
      description: 'Protein-rich legumes for improved nutrition',
      image: 'https://images.unsplash.com/photo-1506976785307-8732e854ad03?w=400',
      subcategories: ['Cowpeas', 'Groundnuts', 'Soybeans', 'Bambara Beans'],
    ),
    ProductCategory(
      id: 'vegetables',
      name: 'Vegetables',
      description: 'Climate-resilient vegetable varieties',
      image: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=400',
      subcategories: ['Tomatoes', 'Peppers', 'Onions', 'Okra', 'Leafy Greens'],
    ),
    ProductCategory(
      id: 'root_crops',
      name: 'Root & Tuber Crops',
      description: 'Improved cassava and yam varieties',
      image: 'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=400',
      subcategories: ['Cassava', 'Yam', 'Sweet Potato', 'Cocoyam'],
    ),
    ProductCategory(
      id: 'improved_seeds',
      name: 'Improved Seeds',
      description: 'WACCI-developed high-yield seed varieties',
      image: 'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=400',
      subcategories: ['Hybrid Seeds', 'Open Pollinated', 'Foundation Seeds'],
    ),
    ProductCategory(
      id: 'fertilizers',
      name: 'Fertilizers & Nutrients',
      description: 'Organic and inorganic fertilizers',
      image: 'https://images.unsplash.com/photo-1464207687429-7505649dae38?w=400',
      subcategories: ['NPK Fertilizers', 'Organic Compost', 'Micronutrients'],
    ),
    ProductCategory(
      id: 'tools',
      name: 'Farm Tools & Equipment',
      description: 'Agricultural tools and equipment',
      image: 'https://images.unsplash.com/photo-1605000797499-95a51c5269ae?w=400',
      subcategories: ['Hand Tools', 'Irrigation', 'Storage Equipment'],
    ),
    ProductCategory(
      id: 'inputs',
      name: 'Agricultural Inputs',
      description: 'Pesticides, herbicides, and crop protection',
      image: 'https://images.unsplash.com/photo-1464226184884-fa280b87c399?w=400',
      subcategories: ['Pesticides', 'Herbicides', 'Fungicides'],
    ),
  ];

  // WACCI Real Products Database
  static final List<ProductModel> wacciProducts = [
    // CEREALS & GRAINS
    ProductModel(
      id: 'wac_maize_001',
      name: 'WACCI Premium White Maize',
      description: 'High-yield drought-tolerant white maize variety developed by WACCI. Suitable for both human consumption and animal feed.',
      category: 'cereals',
      subCategory: 'Maize',
      price: 45.00,
      unit: 'kg',
      stockQuantity: 150,
      imageUrls: [
        'https://images.unsplash.com/photo-1551754655-cd27e38d2076?w=500&h=400&fit=crop&auto=format',
        'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format',
      ],
      tags: ['drought-tolerant', 'high-yield', 'improved-variety', 'dent-corn'],
      isOrganic: false,
      isFeatured: true,
      createdAt: DateTime.now(),
    ),
    ProductModel(
      id: 'wac_maize_002',
      name: 'WACCI Yellow Hybrid Maize',
      description: 'High-protein yellow maize hybrid with excellent storage quality and resistance to major pests.',
      category: 'cereals',
      subCategory: 'Maize',
      price: 50.00,
      unit: 'kg',
      stockQuantity: 120,
      imageUrls: [
        'https://images.unsplash.com/photo-1605000797499-95a51c5269ae?w=500&h=400&fit=crop&auto=format',
        'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format',
      ],
      tags: ['hybrid', 'high-protein', 'pest-resistant', 'yellow-corn'],
      isOrganic: false,
      isFeatured: true,
      createdAt: DateTime.now(),
    ),
    ProductModel(
      id: 'wac_rice_001',
      name: 'WACCI Jasmine Rice Seeds',
      description: 'Aromatic jasmine rice variety adapted to West African conditions with excellent grain quality.',
      category: 'cereals',
      subCategory: 'Rice',
      price: 65.00,
      unit: 'kg',
      stockQuantity: 80,
      imageUrls: [
        'https://images.unsplash.com/photo-1536304993881-ff6e9eefa2a6?w=500&h=400&fit=crop&auto=format',
        'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=500&h=400&fit=crop&auto=format',
      ],
      tags: ['aromatic', 'jasmine', 'long-grain', 'premium'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),
    ProductModel(
      id: 'wac_sorghum_001',
      name: 'WACCI Drought-Resistant Sorghum',
      description: 'Climate-smart sorghum variety with exceptional drought tolerance and high nutritional value.',
      category: 'cereals',
      subCategory: 'Sorghum',
      price: 35.00,
      unit: 'kg',
      stockQuantity: 200,
      imageUrls: [
        'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format',
        'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format',
      ],
      tags: ['drought-tolerant', 'climate-smart', 'nutritious', 'resilient'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),

    // LEGUMES & PULSES
    ProductModel(
      id: 'wac_cowpea_001',
      name: 'WACCI Black-eye Cowpea',
      description: 'High-protein cowpea variety with excellent cooking quality and market appeal.',
      category: 'legumes',
      subCategory: 'Cowpeas',
      price: 42.00,
      unit: 'kg',
      stockQuantity: 180,
      imageUrls: [
        'https://images.unsplash.com/photo-1506976785307-8732e854ad03?w=500&h=400&fit=crop&auto=format',
        'https://images.unsplash.com/photo-1590845947670-c009801ffa74?w=500&h=400&fit=crop&auto=format',
      ],
      tags: ['black-eye', 'high-protein', 'market-quality', 'cooking'],
      isOrganic: false,
      isFeatured: true,
      createdAt: DateTime.now(),
    ),
    ProductModel(
      id: 'wac_groundnut_001',
      name: 'WACCI Valencia Groundnuts',
      description: 'Premium valencia groundnut variety with high oil content and excellent taste.',
      category: 'legumes',
      subCategory: 'Groundnuts',
      price: 55.00,
      unit: 'kg',
      stockQuantity: 100,
      imageUrls: [
        'https://images.unsplash.com/photo-1582037928769-181f2644ecb7?w=500&h=400&fit=crop&auto=format',
        'https://images.unsplash.com/photo-1606787620819-8bdf0c44c293?w=500&h=400&fit=crop&auto=format',
      ],
      tags: ['valencia', 'high-oil', 'premium', 'aflatoxin-resistant'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),
    ProductModel(
      id: 'wac_soybean_001',
      name: 'WACCI High-Protein Soybeans',
      description: 'Premium soybean variety with exceptional protein content for food and feed applications.',
      category: 'legumes',
      subCategory: 'Soybeans',
      price: 48.00,
      unit: 'kg',
      stockQuantity: 140,
      imageUrls: ['https://images.unsplash.com/photo-1506197603052-3cc9c3a201bd?w=400'],
      tags: ['high-protein', 'food-grade', 'feed-grade', 'quality'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),

    // VEGETABLES
    ProductModel(
      id: 'wac_tomato_001',
      name: 'WACCI Heat-Tolerant Tomato',
      description: 'Heat and disease-resistant tomato variety perfect for tropical conditions.',
      category: 'vegetables',
      subCategory: 'Tomatoes',
      price: 85.00,
      unit: 'kg',
      stockQuantity: 60,
      imageUrls: ['https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=400'],
      tags: ['heat-tolerant', 'disease-resistant', 'tropical', 'hybrid'],
      isOrganic: false,
      isFeatured: true,
      createdAt: DateTime.now(),
    ),
    ProductModel(
      id: 'wac_pepper_001',
      name: 'WACCI Hot Pepper Seeds',
      description: 'Spicy hot pepper variety with high capsaicin content and excellent shelf life.',
      category: 'vegetables',
      subCategory: 'Peppers',
      price: 120.00,
      unit: 'kg',
      stockQuantity: 40,
      imageUrls: ['https://images.unsplash.com/photo-1583663848850-46af132dc08e?w=400'],
      tags: ['hot-pepper', 'spicy', 'capsaicin', 'birds-eye'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),
    ProductModel(
      id: 'wac_onion_001',
      name: 'WACCI Red Onion Bulbs',
      description: 'Premium red onion variety with good storage quality and strong flavor.',
      category: 'vegetables',
      subCategory: 'Onions',
      price: 38.00,
      unit: 'kg',
      stockQuantity: 250,
      imageUrls: ['https://images.unsplash.com/photo-1508313880080-c4bef43d8dd5?w=400'],
      tags: ['red-onion', 'storage', 'strong-flavor', 'creole'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),

    // ROOT & TUBER CROPS
    ProductModel(
      id: 'wac_cassava_001',
      name: 'WACCI High-Yield Cassava Stems',
      description: 'Disease-resistant cassava variety with high starch content and excellent processing quality.',
      category: 'root_crops',
      subCategory: 'Cassava',
      price: 25.00,
      unit: 'bundle',
      stockQuantity: 300,
      imageUrls: ['https://images.unsplash.com/photo-1571201635153-c6a4d3b85d9a?w=500&h=400&fit=crop&auto=format&q=80'],
      tags: ['cassava-stems', 'disease-resistant', 'high-starch', 'TME-419'],
      isOrganic: false,
      isFeatured: true,
      createdAt: DateTime.now(),
    ),
    ProductModel(
      id: 'wac_yam_001',
      name: 'WACCI Premium Yam Setts',
      description: 'High-quality yam setts from elite mother tubers with excellent sprouting rate.',
      category: 'root_crops',
      subCategory: 'Yam',
      price: 15.00,
      unit: 'piece',
      stockQuantity: 500,
      imageUrls: ['https://images.unsplash.com/photo-1543158266-0066955465d0?w=400'],
      tags: ['yam-setts', 'elite-tubers', 'high-sprouting', 'dioscorea'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),

    // FERTILIZERS & NUTRIENTS
    ProductModel(
      id: 'wac_fertilizer_001',
      name: 'WACCI NPK 15-15-15 Fertilizer',
      description: 'Balanced NPK fertilizer suitable for most crops with micronutrients added.',
      category: 'fertilizers',
      subCategory: 'NPK Fertilizers',
      price: 80.00,
      unit: '50kg bag',
      stockQuantity: 200,
      imageUrls: ['https://images.unsplash.com/photo-1464207687429-7505649dae38?w=400'],
      tags: ['NPK', 'balanced', 'micronutrients', 'quick-release'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),
    ProductModel(
      id: 'wac_compost_001',
      name: 'WACCI Organic Compost',
      description: 'Premium organic compost made from agricultural waste and livestock manure.',
      category: 'fertilizers',
      subCategory: 'Organic Compost',
      price: 35.00,
      unit: '25kg bag',
      stockQuantity: 150,
      imageUrls: ['https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=400'],
      tags: ['organic', 'compost', 'manure', 'soil-improvement'],
      isOrganic: true,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),

    // FARM TOOLS & EQUIPMENT
    ProductModel(
      id: 'wac_hoe_001',
      name: 'WACCI Premium Farm Hoe',
      description: 'Durable steel farm hoe with comfortable wooden handle for various farming operations.',
      category: 'tools',
      subCategory: 'Hand Tools',
      price: 45.00,
      unit: 'piece',
      stockQuantity: 100,
      imageUrls: ['https://images.unsplash.com/photo-1605000797499-95a51c5269ae?w=400'],
      tags: ['hoe', 'steel', 'wooden-handle', 'farming'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),
    ProductModel(
      id: 'wac_sprayer_001',
      name: 'WACCI Manual Knapsack Sprayer',
      description: 'Professional knapsack sprayer for pesticide and fertilizer application.',
      category: 'tools',
      subCategory: 'Hand Tools',
      price: 180.00,
      unit: 'piece',
      stockQuantity: 50,
      imageUrls: ['https://images.unsplash.com/photo-1464226184884-fa280b87c399?w=400'],
      tags: ['sprayer', 'knapsack', 'pesticide', 'manual'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),

    // Additional Cereals
    ProductModel(
      id: 'wac_millet_001',
      name: 'WACCI Pearl Millet Seeds',
      description: 'Drought-tolerant pearl millet variety suitable for arid regions.',
      category: 'cereals',
      subCategory: 'Millet',
      price: 40.00,
      unit: 'kg',
      stockQuantity: 120,
      imageUrls: ['https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=400'],
      tags: ['pearl-millet', 'drought-tolerant', 'arid', 'nutritious'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),

    // Additional Legumes
    ProductModel(
      id: 'wac_bambara_001',
      name: 'WACCI Bambara Groundnuts',
      description: 'Indigenous African legume with excellent drought tolerance and nutritional value.',
      category: 'legumes',
      subCategory: 'Bambara Beans',
      price: 60.00,
      unit: 'kg',
      stockQuantity: 80,
      imageUrls: ['https://images.unsplash.com/photo-1506976785307-8732e854ad03?w=400'],
      tags: ['bambara', 'indigenous', 'african', 'drought-tolerant'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),

    // Additional Vegetables
    ProductModel(
      id: 'wac_okra_001',
      name: 'WACCI Green Okra Seeds',
      description: 'High-yielding okra variety with tender pods and continuous harvest.',
      category: 'vegetables',
      subCategory: 'Okra',
      price: 95.00,
      unit: 'kg',
      stockQuantity: 45,
      imageUrls: ['https://images.unsplash.com/photo-1540420773420-3366772f4999?w=400'],
      tags: ['okra', 'green', 'high-yield', 'tender-pods'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),

    ProductModel(
      id: 'wac_lettuce_001',
      name: 'WACCI Butterhead Lettuce',
      description: 'Heat-tolerant lettuce variety perfect for tropical greenhouse production.',
      category: 'vegetables',
      subCategory: 'Leafy Greens',
      price: 150.00,
      unit: 'kg',
      stockQuantity: 25,
      imageUrls: ['https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?w=400'],
      tags: ['lettuce', 'butterhead', 'heat-tolerant', 'greenhouse'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),

    // Additional Root Crops
    ProductModel(
      id: 'wac_sweetpotato_001',
      name: 'WACCI Orange Sweet Potato Vines',
      description: 'Vitamin A-rich orange sweet potato variety with high beta-carotene content.',
      category: 'root_crops',
      subCategory: 'Sweet Potato',
      price: 20.00,
      unit: 'bundle',
      stockQuantity: 200,
      imageUrls: ['https://images.unsplash.com/photo-1581295119408-ef5f9b9b50df?w=500&h=400&fit=crop&auto=format&q=80'],
      tags: ['sweet-potato', 'orange', 'vitamin-a', 'beta-carotene'],
      isOrganic: false,
      isFeatured: true,
      createdAt: DateTime.now(),
    ),

    // Additional Tools
    ProductModel(
      id: 'wac_machete_001',
      name: 'WACCI Farm Machete',
      description: 'Sharp and durable machete for clearing weeds and harvesting crops.',
      category: 'tools',
      subCategory: 'Hand Tools',
      price: 35.00,
      unit: 'piece',
      stockQuantity: 150,
      imageUrls: ['https://images.unsplash.com/photo-1605000797499-95a51c5269ae?w=400'],
      tags: ['machete', 'sharp', 'durable', 'harvesting'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),

    ProductModel(
      id: 'wac_watering_001',
      name: 'WACCI Watering Can',
      description: 'Durable plastic watering can with removable rose for precision watering.',
      category: 'tools',
      subCategory: 'Irrigation',
      price: 25.00,
      unit: 'piece',
      stockQuantity: 80,
      imageUrls: ['https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=400'],
      tags: ['watering-can', 'plastic', 'irrigation', 'precision'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),

    // Additional Fertilizers
    ProductModel(
      id: 'wac_urea_001',
      name: 'WACCI Urea Fertilizer',
      description: 'High-nitrogen urea fertilizer for rapid vegetative growth.',
      category: 'fertilizers',
      subCategory: 'NPK Fertilizers',
      price: 70.00,
      unit: '50kg bag',
      stockQuantity: 180,
      imageUrls: ['https://images.unsplash.com/photo-1464207687429-7505649dae38?w=400'],
      tags: ['urea', 'nitrogen', 'quick-release', 'vegetative'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),

    ProductModel(
      id: 'wac_micronutrient_001',
      name: 'WACCI Micronutrient Mix',
      description: 'Complete micronutrient blend for correcting deficiencies in crops.',
      category: 'fertilizers',
      subCategory: 'Micronutrients',
      price: 120.00,
      unit: '5kg bag',
      stockQuantity: 60,
      imageUrls: ['https://images.unsplash.com/photo-1464207687429-7505649dae38?w=400'],
      tags: ['micronutrients', 'blend', 'deficiency', 'chelated'],
      isOrganic: false,
      isFeatured: false,
      createdAt: DateTime.now(),
    ),
  ];

  // Seed all WACCI data to Firestore
  static Future<void> seedWACCIData() async {
    try {
      final batch = FirebaseFirestore.instance.batch();

      // Seed categories
      for (final category in wacciCategories) {
        final categoryRef = _firebase.categories.doc(category.id);
        batch.set(categoryRef, category.toMap());
      }

      // Seed products
      for (final product in wacciProducts) {
        final productRef = _firebase.products.doc(product.id);
        batch.set(productRef, product.toMap());
      }

      await batch.commit();
      print('✅ WACCI data seeded successfully!');
    } catch (e) {
      print('❌ Error seeding WACCI data: $e');
      throw Exception('Failed to seed WACCI data: $e');
    }
  }

  // Get featured WACCI products
  static List<ProductModel> getFeaturedProducts() {
    return wacciProducts.where((product) => product.isFeatured).toList();
  }

  // Get products by category
  static List<ProductModel> getProductsByCategory(String categoryId) {
    return wacciProducts.where((product) => product.category == categoryId).toList();
  }

  // Get WACCI statistics
  static Map<String, dynamic> getWACCIStats() {
    return {
      'totalProducts': wacciProducts.length,
      'totalCategories': wacciCategories.length,
      'organicProducts': wacciProducts.where((p) => p.isOrganic).length,
      'featuredProducts': wacciProducts.where((p) => p.isFeatured).length,
      'totalValue': wacciProducts.fold<double>(0.0, (sum, p) => sum + (p.price * p.stockQuantity)),
      'averagePrice': wacciProducts.fold<double>(0.0, (sum, p) => sum + p.price) / wacciProducts.length,
    };
  }
}
