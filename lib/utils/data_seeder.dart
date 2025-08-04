import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';

class DataSeeder {
  final FirebaseService _firebase = FirebaseService();

  // Seed comprehensive realistic products
  Future<void> seedProducts() async {
    final products = [
      // === GRAINS & CEREALS ===
      ProductModel(
        id: 'prod_001',
        name: 'Organic Jasmine Rice',
        description: 'Premium Thai jasmine rice with natural fragrance. Organically grown and perfectly aged for the best flavor and texture.',
        category: 'Grains',
        subCategory: 'Rice',
        price: 28.99,
        stockQuantity: 150,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=500',
          'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500',
        ],
        tags: ['organic', 'jasmine-rice', 'fragrant', 'premium', 'thailand'],
        isOrganic: true,
        isFeatured: true,
        isAvailable: true,
        averageRating: 4.8,
        reviewCount: 245,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'prod_002',
        name: 'Brown Basmati Rice',
        description: 'Whole grain basmati rice with nutty flavor and high fiber content. Perfect for healthy meals and weight management.',
        category: 'Grains',
        subCategory: 'Rice',
        price: 32.50,
        stockQuantity: 120,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1536304447766-da0ed4ce1b73?w=500',
        ],
        tags: ['brown-rice', 'basmati', 'whole-grain', 'fiber', 'healthy'],
        isOrganic: true,
        isFeatured: true,
        isAvailable: true,
        averageRating: 4.6,
        reviewCount: 189,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'prod_003',
        name: 'Premium Quinoa Seeds',
        description: 'Superfood quinoa seeds packed with complete proteins and essential amino acids. Gluten-free and perfect for modern diets.',
        category: 'Seeds',
        subCategory: 'Quinoa',
        price: 42.99,
        stockQuantity: 80,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1553621042-f6e147245754?w=500',
          'https://images.unsplash.com/photo-1567149877281-25ff2dd69a44?w=500',
        ],
        tags: ['quinoa', 'superfood', 'protein', 'gluten-free', 'amino-acids'],
        isOrganic: true,
        isFeatured: true,
        isAvailable: true,
        averageRating: 4.9,
        reviewCount: 167,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),

      // === LEGUMES & BEANS ===
      ProductModel(
        id: 'prod_004',
        name: 'Organic Black Beans',
        description: 'Premium black beans rich in protein, fiber, and antioxidants. Perfect for Latin dishes, salads, and healthy bowls.',
        category: 'Legumes',
        subCategory: 'Beans',
        price: 16.99,
        stockQuantity: 200,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1559181567-c3190ca9959b?w=500',
        ],
        tags: ['black-beans', 'protein', 'fiber', 'antioxidants', 'latin'],
        isOrganic: true,
        isFeatured: false,
        isAvailable: true,
        averageRating: 4.4,
        reviewCount: 134,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'prod_005',
        name: 'Red Kidney Beans',
        description: 'High-quality kidney beans perfect for stews, chili, and curry dishes. Rich in plant-based protein and minerals.',
        category: 'Legumes',
        subCategory: 'Beans',
        price: 14.50,
        stockQuantity: 180,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1590845947670-c009801ffa74?w=500',
        ],
        tags: ['kidney-beans', 'protein', 'stew', 'chili', 'minerals'],
        isOrganic: false,
        isFeatured: false,
        isAvailable: true,
        averageRating: 4.3,
        reviewCount: 98,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'prod_006',
        name: 'Green Lentils',
        description: 'Nutritious green lentils that cook quickly and hold their shape well. Excellent for soups, salads, and side dishes.',
        category: 'Legumes',
        subCategory: 'Lentils',
        price: 18.75,
        stockQuantity: 160,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1610030469983-98e550d6193c?w=500',
        ],
        tags: ['green-lentils', 'quick-cook', 'soup', 'salad', 'nutritious'],
        isOrganic: true,
        isFeatured: false,
        isAvailable: true,
        averageRating: 4.5,
        reviewCount: 112,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),

      // === SEEDS & NUTS ===
      ProductModel(
        id: 'prod_007',
        name: 'Raw Sunflower Seeds',
        description: 'Premium raw sunflower seeds packed with vitamin E, healthy fats, and minerals. Perfect for snacking or adding to meals.',
        category: 'Seeds',
        subCategory: 'Sunflower',
        price: 12.99,
        stockQuantity: 250,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1548039796-b3f64d43fd15?w=500',
        ],
        tags: ['sunflower-seeds', 'vitamin-e', 'healthy-fats', 'snack', 'minerals'],
        isOrganic: true,
        isFeatured: true,
        isAvailable: true,
        averageRating: 4.2,
        reviewCount: 87,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'prod_008',
        name: 'Chia Seeds',
        description: 'Superfood chia seeds loaded with omega-3 fatty acids, fiber, and protein. Great for smoothies, puddings, and baking.',
        category: 'Seeds',
        subCategory: 'Chia',
        price: 35.99,
        stockQuantity: 100,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1607893378714-3adec41bf262?w=500',
        ],
        tags: ['chia-seeds', 'omega-3', 'superfood', 'smoothie', 'pudding'],
        isOrganic: true,
        isFeatured: true,
        isAvailable: true,
        averageRating: 4.7,
        reviewCount: 203,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'prod_009',
        name: 'Pumpkin Seeds',
        description: 'Roasted pumpkin seeds rich in zinc, magnesium, and healthy fats. Perfect snack for immune support and heart health.',
        category: 'Seeds',
        subCategory: 'Pumpkin',
        price: 24.50,
        stockQuantity: 130,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1570991108351-a3a4b3e6f5c7?w=500',
        ],
        tags: ['pumpkin-seeds', 'zinc', 'magnesium', 'immune', 'heart-health'],
        isOrganic: true,
        isFeatured: false,
        isAvailable: true,
        averageRating: 4.3,
        reviewCount: 76,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),

      // === SPECIALTY GRAINS ===
      ProductModel(
        id: 'prod_010',
        name: 'Organic Oats',
        description: 'Whole grain rolled oats perfect for breakfast, baking, and smoothies. High in beta-glucan fiber for heart health.',
        category: 'Grains',
        subCategory: 'Oats',
        price: 19.99,
        stockQuantity: 220,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1544787219-7f47ccb76574?w=500',
        ],
        tags: ['oats', 'breakfast', 'beta-glucan', 'heart-health', 'fiber'],
        isOrganic: true,
        isFeatured: true,
        isAvailable: true,
        averageRating: 4.6,
        reviewCount: 156,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'prod_011',
        name: 'Ancient Grain Mix',
        description: 'Blend of ancient grains including spelt, amaranth, and millet. Rich in nutrients and perfect for diverse, healthy meals.',
        category: 'Grains',
        subCategory: 'Mixed',
        price: 38.75,
        stockQuantity: 90,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500',
        ],
        tags: ['ancient-grains', 'spelt', 'amaranth', 'millet', 'nutrients'],
        isOrganic: true,
        isFeatured: false,
        isAvailable: true,
        averageRating: 4.8,
        reviewCount: 64,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),

      // === NUTS ===
      ProductModel(
        id: 'prod_012',
        name: 'Raw Almonds',
        description: 'Premium California almonds rich in vitamin E, protein, and healthy fats. Perfect for snacking or making almond milk.',
        category: 'Nuts',
        subCategory: 'Almonds',
        price: 45.99,
        stockQuantity: 110,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1508747235299-0c8eb758ebf2?w=500',
        ],
        tags: ['almonds', 'vitamin-e', 'protein', 'california', 'almond-milk'],
        isOrganic: true,
        isFeatured: true,
        isAvailable: true,
        averageRating: 4.7,
        reviewCount: 192,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'prod_013',
        name: 'Cashew Nuts',
        description: 'Creamy cashew nuts perfect for cooking, baking, or snacking. Rich in copper, magnesium, and heart-healthy fats.',
        category: 'Nuts',
        subCategory: 'Cashews',
        price: 52.50,
        stockQuantity: 85,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1590348191974-81d5c8960504?w=500',
        ],
        tags: ['cashews', 'creamy', 'copper', 'magnesium', 'baking'],
        isOrganic: false,
        isFeatured: false,
        isAvailable: true,
        averageRating: 4.5,
        reviewCount: 128,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),

      // === SPECIALTY ITEMS ===
      ProductModel(
        id: 'prod_014',
        name: 'Organic Coconut Flour',
        description: 'Gluten-free coconut flour perfect for baking and cooking. High in fiber and adds natural sweetness to recipes.',
        category: 'Flours',
        subCategory: 'Coconut',
        price: 22.99,
        stockQuantity: 140,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1607830849149-8dd21b5a4b01?w=500',
        ],
        tags: ['coconut-flour', 'gluten-free', 'baking', 'fiber', 'natural-sweet'],
        isOrganic: true,
        isFeatured: false,
        isAvailable: true,
        averageRating: 4.4,
        reviewCount: 89,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      ProductModel(
        id: 'prod_015',
        name: 'Himalayan Pink Salt',
        description: 'Pure Himalayan pink salt with natural minerals. Perfect for cooking, seasoning, and adding flavor to any dish.',
        category: 'Spices',
        subCategory: 'Salt',
        price: 15.99,
        stockQuantity: 300,
        unit: 'kg',
        imageUrls: [
          'https://images.unsplash.com/photo-1576473420368-5415a15635ea?w=500',
        ],
        tags: ['himalayan-salt', 'pink-salt', 'minerals', 'seasoning', 'pure'],
        isOrganic: false,
        isFeatured: false,
        isAvailable: true,
        averageRating: 4.6,
        reviewCount: 176,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    final batch = _firebase.firestore.batch();
    
    for (final product in products) {
      final docRef = _firebase.products.doc(product.id);
      batch.set(docRef, product.toMap());
    }
    
    await batch.commit();
    // Successfully seeded ${products.length} products
  }

  // Seed realistic admin and sample users
  Future<void> seedAdminUser() async {
    final users = [
      // Admin user
      UserModel(
        id: 'admin_001',
        firstName: 'System',
        lastName: 'Administrator',
        email: 'admin@wacci.com',
        phoneNumber: '+233244567890',
        role: UserRole.admin,
        isEmailVerified: true,
        profileImageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
        addresses: [
          Address(
            id: 'addr_admin_001',
            title: 'WACCI Office',
            street: 'University of Ghana Campus',
            city: 'Accra',
            region: 'Greater Accra',
            country: 'Ghana',
            isDefault: true,
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      // Sample staff member (acting as farmer)
      UserModel(
        id: 'staff_001',
        firstName: 'Kwame',
        lastName: 'Asante',
        email: 'kwame.asante@wacci.com',
        phoneNumber: '+233245678901',
        role: UserRole.staff,
        isEmailVerified: true,
        profileImageUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=200',
        addresses: [
          Address(
            id: 'addr_staff_001',
            title: 'Ejisu Organic Farm',
            street: 'Ejisu Agricultural Zone',
            city: 'Kumasi',
            region: 'Ashanti',
            country: 'Ghana',
            isDefault: true,
            additionalInfo: 'Organic grains and legumes specialist - 50 acres',
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      UserModel(
        id: 'staff_002',
        firstName: 'Ama',
        lastName: 'Mensah',
        email: 'ama.mensah@wacci.com',
        phoneNumber: '+233246789012',
        role: UserRole.staff,
        isEmailVerified: true,
        profileImageUrl: 'https://images.unsplash.com/photo-1494790108755-2616b612b3fd?w=200',
        addresses: [
          Address(
            id: 'addr_staff_002',
            title: 'Northern Seeds Cooperative',
            street: 'Tamale Agricultural District',
            city: 'Tamale',
            region: 'Northern Region',
            country: 'Ghana',
            isDefault: true,
            additionalInfo: 'Seeds and nuts production specialist - 75 acres',
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      // Sample customers
      UserModel(
        id: 'customer_001',
        firstName: 'John',
        lastName: 'Doe',
        email: 'john.doe@gmail.com',
        phoneNumber: '+233247890123',
        role: UserRole.customer,
        isEmailVerified: true,
        profileImageUrl: 'https://images.unsplash.com/photo-1599566150163-29194dcaad36?w=200',
        addresses: [
          Address(
            id: 'addr_customer_001',
            title: 'Home',
            street: 'East Legon Hills',
            city: 'Accra',
            region: 'Greater Accra',
            country: 'Ghana',
            isDefault: true,
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      UserModel(
        id: 'customer_002',
        firstName: 'Sarah',
        lastName: 'Johnson',
        email: 'sarah.johnson@outlook.com',
        phoneNumber: '+233248901234',
        role: UserRole.customer,
        isEmailVerified: true,
        profileImageUrl: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200',
        addresses: [
          Address(
            id: 'addr_customer_002',
            title: 'Residence',
            street: 'Labone Beach Road',
            city: 'Accra',
            region: 'Greater Accra',
            country: 'Ghana',
            isDefault: true,
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      UserModel(
        id: 'customer_003',
        firstName: 'Michael',
        lastName: 'Osei',
        email: 'michael.osei@yahoo.com',
        phoneNumber: '+233249012345',
        role: UserRole.customer,
        isEmailVerified: true,
        profileImageUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200',
        addresses: [
          Address(
            id: 'addr_customer_003',
            title: 'Home Address',
            street: 'Airport Residential Area',
            city: 'Accra',
            region: 'Greater Accra',
            country: 'Ghana',
            isDefault: true,
          ),
        ],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    final batch = _firebase.firestore.batch();
    
    for (final user in users) {
      final docRef = _firebase.users.doc(user.id);
      batch.set(docRef, user.toMap());
    }
    
    await batch.commit();
    if (kDebugMode) {
      debugPrint('Successfully seeded ${users.length} users (admin, staff, customers)');
    }
  }

  // Seed comprehensive realistic categories
  Future<void> seedCategories() async {
    final categories = [
      {
        'id': 'cat_001',
        'name': 'Grains',
        'description': 'Premium quality grains including rice, wheat, oats, quinoa and ancient grains for nutritious meals',
        'imageUrl': 'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500',
        'isActive': true,
        'productCount': 8,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'cat_002',
        'name': 'Seeds',
        'description': 'Nutritious superfood seeds including chia, quinoa, sunflower, and pumpkin seeds for healthy living',
        'imageUrl': 'https://images.unsplash.com/photo-1553621042-f6e147245754?w=500',
        'isActive': true,
        'productCount': 6,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'cat_003',
        'name': 'Legumes',
        'description': 'Protein-rich beans, lentils, and legumes perfect for healthy, plant-based nutrition',
        'imageUrl': 'https://images.unsplash.com/photo-1559181567-c3190ca9959b?w=500',
        'isActive': true,
        'productCount': 5,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'cat_004',
        'name': 'Nuts',
        'description': 'Premium quality raw and roasted nuts packed with healthy fats, protein, and essential nutrients',
        'imageUrl': 'https://images.unsplash.com/photo-1508747235299-0c8eb758ebf2?w=500',
        'isActive': true,
        'productCount': 4,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'cat_005',
        'name': 'Flours',
        'description': 'Alternative and specialty flours for gluten-free baking and healthy cooking options',
        'imageUrl': 'https://images.unsplash.com/photo-1607830849149-8dd21b5a4b01?w=500',
        'isActive': true,
        'productCount': 3,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'cat_006',
        'name': 'Spices',
        'description': 'Natural herbs, spices, and seasonings to enhance flavor and provide health benefits',
        'imageUrl': 'https://images.unsplash.com/photo-1576473420368-5415a15635ea?w=500',
        'isActive': true,
        'productCount': 2,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'cat_007',
        'name': 'Organic',
        'description': 'Certified organic products grown without pesticides, chemicals, or artificial additives',
        'imageUrl': 'https://images.unsplash.com/photo-1542838132-92c53300491e?w=500',
        'isActive': true,
        'productCount': 12,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'cat_008',
        'name': 'Superfoods',
        'description': 'Nutrient-dense superfoods packed with vitamins, minerals, and antioxidants for optimal health',
        'imageUrl': 'https://images.unsplash.com/photo-1607893378714-3adec41bf262?w=500',
        'isActive': true,
        'productCount': 8,
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    final batch = _firebase.firestore.batch();
    
    for (final category in categories) {
      final docRef = _firebase.categories.doc(category['id'] as String);
      batch.set(docRef, category);
    }
    
    await batch.commit();
    // Successfully seeded ${categories.length} categories
  }

  // Seed all data with enhanced realism
  Future<void> seedAllData() async {
    try {
      if (kDebugMode) {
        debugPrint('🌱 Starting comprehensive data seeding...');
      }
      
      await seedCategories();
      if (kDebugMode) {
        debugPrint('✅ Categories seeded');
      }
      
      await seedProducts();
      if (kDebugMode) {
        debugPrint('✅ Products seeded');
      }
      
      await seedAdminUser();
      if (kDebugMode) {
        debugPrint('✅ Users seeded');
      }
      
      // Small delay to ensure data is available for sample orders
      await Future.delayed(const Duration(seconds: 1));
      
      await _seedSampleOrders();
      if (kDebugMode) {
        debugPrint('✅ Sample orders seeded');
      }
      
      await _seedProductReviews();
      if (kDebugMode) {
        debugPrint('✅ Product reviews seeded');
      }
      
      if (kDebugMode) {
        debugPrint('🎉 Data seeding completed successfully!');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error seeding data: $e');
      }
      rethrow;
    }
  }

  // Seed sample orders to make the system feel real
  Future<void> _seedSampleOrders() async {
    final orders = [
      {
        'id': 'order_001',
        'userId': 'customer_001',
        'userEmail': 'john.doe@gmail.com',
        'userName': 'John Doe',
        'items': [
          {
            'productId': 'prod_001',
            'productName': 'Organic Jasmine Rice',
            'quantity': 2,
            'price': 28.99,
            'subtotal': 57.98,
          },
          {
            'productId': 'prod_007',
            'productName': 'Raw Sunflower Seeds',
            'quantity': 1,
            'price': 12.99,
            'subtotal': 12.99,
          },
        ],
        'totalAmount': 70.97,
        'shippingCost': 5.00,
        'grandTotal': 75.97,
        'status': 'delivered',
        'paymentMethod': 'mobile_money',
        'paymentStatus': 'paid',
        'shippingAddress': {
          'street': 'East Legon Hills',
          'city': 'Accra',
          'region': 'Greater Accra',
          'country': 'Ghana',
        },
        'orderDate': DateTime.now().subtract(const Duration(days: 5)),
        'deliveryDate': DateTime.now().subtract(const Duration(days: 2)),
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'id': 'order_002',
        'userId': 'customer_002',
        'userEmail': 'sarah.johnson@outlook.com',
        'userName': 'Sarah Johnson',
        'items': [
          {
            'productId': 'prod_003',
            'productName': 'Premium Quinoa Seeds',
            'quantity': 1,
            'price': 42.99,
            'subtotal': 42.99,
          },
          {
            'productId': 'prod_008',
            'productName': 'Chia Seeds',
            'quantity': 1,
            'price': 35.99,
            'subtotal': 35.99,
          },
        ],
        'totalAmount': 78.98,
        'shippingCost': 5.00,
        'grandTotal': 83.98,
        'status': 'processing',
        'paymentMethod': 'credit_card',
        'paymentStatus': 'paid',
        'shippingAddress': {
          'street': 'Labone Beach Road',
          'city': 'Accra',
          'region': 'Greater Accra',
          'country': 'Ghana',
        },
        'orderDate': DateTime.now().subtract(const Duration(days: 1)),
        'estimatedDelivery': DateTime.now().add(const Duration(days: 2)),
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    final batch = _firebase.firestore.batch();
    
    for (final order in orders) {
      final docRef = _firebase.firestore.collection('orders').doc(order['id'] as String);
      batch.set(docRef, order);
    }
    
    await batch.commit();
  }

  // Seed product reviews to boost ratings
  Future<void> _seedProductReviews() async {
    final reviews = [
      {
        'productId': 'prod_001',
        'userId': 'customer_001',
        'userName': 'John Doe',
        'rating': 5,
        'comment': 'Excellent quality rice! Very fragrant and cooks perfectly. Will definitely order again.',
        'isVerifiedPurchase': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'productId': 'prod_003',
        'userId': 'customer_002',
        'userName': 'Sarah Johnson',
        'rating': 5,
        'comment': 'Amazing quinoa! Very clean, cooks well and tastes great. Perfect for my healthy meals.',
        'isVerifiedPurchase': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'productId': 'prod_007',
        'userId': 'customer_001',
        'userName': 'John Doe',
        'rating': 4,
        'comment': 'Good quality sunflower seeds. Fresh and crunchy. Great for snacking.',
        'isVerifiedPurchase': true,
        'createdAt': FieldValue.serverTimestamp(),
      },
      {
        'productId': 'prod_012',
        'userId': 'customer_003',
        'userName': 'Michael Osei',
        'rating': 5,
        'comment': 'Premium almonds! Very fresh and tasty. Perfect size and quality.',
        'isVerifiedPurchase': false,
        'createdAt': FieldValue.serverTimestamp(),
      },
    ];

    for (final review in reviews) {
      await _firebase.firestore.collection('reviews').add(review);
    }
  }

  // Clear all data (use with caution)
  Future<void> clearAllData() async {
    try {
      final batch = _firebase.firestore.batch();
      
      // Get all documents in each collection
      final productDocs = await _firebase.products.get();
      final userDocs = await _firebase.users.get();
      final categoryDocs = await _firebase.categories.get();
      
      // Delete all products
      for (final doc in productDocs.docs) {
        batch.delete(doc.reference);
      }
      
      // Delete all users (except current user)
      for (final doc in userDocs.docs) {
        if (doc.id != _firebase.currentUserId) {
          batch.delete(doc.reference);
        }
      }
      
      // Delete all categories
      for (final doc in categoryDocs.docs) {
        batch.delete(doc.reference);
      }
      
      await batch.commit();
      // All data cleared successfully
    } catch (e) {
      // Error clearing data: $e
      rethrow;
    }
  }
}
