import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final String subCategory;
  final List<String> imageUrls;
  final int stockQuantity;
  final String unit; // kg, grams, pieces, etc.
  final double? weight;
  final String? brand;
  final String? origin;
  final List<String> tags;
  final bool isOrganic;
  final bool isAvailable;
  final bool isFeatured;
  final ProductNutrition? nutrition;
  final PlantingGuide? plantingGuide;
  final double averageRating;
  final int reviewCount;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? createdBy;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.subCategory,
    required this.imageUrls,
    required this.stockQuantity,
    required this.unit,
    this.weight,
    this.brand,
    this.origin,
    this.tags = const [],
    this.isOrganic = false,
    this.isAvailable = true,
    this.isFeatured = false,
    this.nutrition,
    this.plantingGuide,
    this.averageRating = 0.0,
    this.reviewCount = 0,
    required this.createdAt,
    this.updatedAt,
    this.createdBy,
  });

  String get displayPrice => '₵${price.toStringAsFixed(2)}';
  String get displayPriceWithUnit => '₵${price.toStringAsFixed(2)}/$unit';
  bool get isInStock => stockQuantity > 0;
  String get stockStatus => isInStock ? 'In Stock ($stockQuantity $unit)' : 'Out of Stock';
  
  Map<String, String> get specifications {
    final specs = <String, String>{};
    specs['Category'] = category;
    specs['Sub Category'] = subCategory;
    specs['Unit'] = unit;
    if (weight != null) specs['Weight'] = '${weight}g';
    if (brand != null) specs['Brand'] = brand!;
    if (origin != null) specs['Origin'] = origin!;
    specs['Organic'] = isOrganic ? 'Yes' : 'No';
    specs['Stock'] = stockStatus;
    return specs;
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      category: map['category'] ?? '',
      subCategory: map['subCategory'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      stockQuantity: map['stockQuantity'] ?? 0,
      unit: map['unit'] ?? 'kg',
      weight: map['weight']?.toDouble(),
      brand: map['brand'],
      origin: map['origin'],
      tags: List<String>.from(map['tags'] ?? []),
      isOrganic: map['isOrganic'] ?? false,
      isAvailable: map['isAvailable'] ?? true,
      isFeatured: map['isFeatured'] ?? false,
      nutrition: map['nutrition'] != null 
          ? ProductNutrition.fromMap(map['nutrition']) 
          : null,
      plantingGuide: map['plantingGuide'] != null 
          ? PlantingGuide.fromMap(map['plantingGuide']) 
          : null,
      averageRating: (map['averageRating'] ?? 0.0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null 
          ? (map['updatedAt'] as Timestamp).toDate() 
          : null,
      createdBy: map['createdBy'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'subCategory': subCategory,
      'imageUrls': imageUrls,
      'stockQuantity': stockQuantity,
      'unit': unit,
      'weight': weight,
      'brand': brand,
      'origin': origin,
      'tags': tags,
      'isOrganic': isOrganic,
      'isAvailable': isAvailable,
      'isFeatured': isFeatured,
      'nutrition': nutrition?.toMap(),
      'plantingGuide': plantingGuide?.toMap(),
      'averageRating': averageRating,
      'reviewCount': reviewCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'createdBy': createdBy,
    };
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? category,
    String? subCategory,
    List<String>? imageUrls,
    int? stockQuantity,
    String? unit,
    double? weight,
    String? brand,
    String? origin,
    List<String>? tags,
    bool? isOrganic,
    bool? isAvailable,
    bool? isFeatured,
    ProductNutrition? nutrition,
    PlantingGuide? plantingGuide,
    double? averageRating,
    int? reviewCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      imageUrls: imageUrls ?? this.imageUrls,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      unit: unit ?? this.unit,
      weight: weight ?? this.weight,
      brand: brand ?? this.brand,
      origin: origin ?? this.origin,
      tags: tags ?? this.tags,
      isOrganic: isOrganic ?? this.isOrganic,
      isAvailable: isAvailable ?? this.isAvailable,
      isFeatured: isFeatured ?? this.isFeatured,
      nutrition: nutrition ?? this.nutrition,
      plantingGuide: plantingGuide ?? this.plantingGuide,
      averageRating: averageRating ?? this.averageRating,
      reviewCount: reviewCount ?? this.reviewCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
    );
  }
}

class ProductNutrition {
  final double? protein;
  final double? carbohydrates;
  final double? fat;
  final double? fiber;
  final double? calories;
  final Map<String, double>? vitamins;
  final Map<String, double>? minerals;

  ProductNutrition({
    this.protein,
    this.carbohydrates,
    this.fat,
    this.fiber,
    this.calories,
    this.vitamins,
    this.minerals,
  });

  factory ProductNutrition.fromMap(Map<String, dynamic> map) {
    return ProductNutrition(
      protein: map['protein']?.toDouble(),
      carbohydrates: map['carbohydrates']?.toDouble(),
      fat: map['fat']?.toDouble(),
      fiber: map['fiber']?.toDouble(),
      calories: map['calories']?.toDouble(),
      vitamins: map['vitamins'] != null 
          ? Map<String, double>.from(map['vitamins'].map(
              (key, value) => MapEntry(key, value.toDouble()))) 
          : null,
      minerals: map['minerals'] != null 
          ? Map<String, double>.from(map['minerals'].map(
              (key, value) => MapEntry(key, value.toDouble()))) 
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'protein': protein,
      'carbohydrates': carbohydrates,
      'fat': fat,
      'fiber': fiber,
      'calories': calories,
      'vitamins': vitamins,
      'minerals': minerals,
    };
  }
}

class PlantingGuide {
  final String? plantingSeason;
  final String? soilType;
  final String? climate;
  final int? germination; // days
  final int? maturity; // days
  final String? spacing;
  final String? waterRequirement;
  final String? fertilizer;
  final List<String>? growingTips;

  PlantingGuide({
    this.plantingSeason,
    this.soilType,
    this.climate,
    this.germination,
    this.maturity,
    this.spacing,
    this.waterRequirement,
    this.fertilizer,
    this.growingTips,
  });

  factory PlantingGuide.fromMap(Map<String, dynamic> map) {
    return PlantingGuide(
      plantingSeason: map['plantingSeason'],
      soilType: map['soilType'],
      climate: map['climate'],
      germination: map['germination'],
      maturity: map['maturity'],
      spacing: map['spacing'],
      waterRequirement: map['waterRequirement'],
      fertilizer: map['fertilizer'],
      growingTips: map['growingTips'] != null 
          ? List<String>.from(map['growingTips']) 
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'plantingSeason': plantingSeason,
      'soilType': soilType,
      'climate': climate,
      'germination': germination,
      'maturity': maturity,
      'spacing': spacing,
      'waterRequirement': waterRequirement,
      'fertilizer': fertilizer,
      'growingTips': growingTips,
    };
  }
}
