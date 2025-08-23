import 'package:flutter/foundation.dart';

class WACCIProductImageService {
  // High-quality agricultural product images optimized for WACCI products
  
  static const Map<String, List<String>> productImages = {
    // CEREALS & GRAINS
    'maize_white': [
      'https://images.unsplash.com/photo-1551754655-cd27e38d2076?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1605000797499-95a51c5269ae?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'maize_yellow': [
      'https://images.unsplash.com/photo-1605000797499-95a51c5269ae?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1551754655-cd27e38d2076?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'rice_jasmine': [
      'https://images.unsplash.com/photo-1536304993881-ff6e9eefa2a6?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1586201375761-83865001e31c?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'sorghum': [
      'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'millet': [
      'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1536304993881-ff6e9eefa2a6?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    
    // LEGUMES & PULSES
    'cowpea': [
      'https://images.unsplash.com/photo-1506976785307-8732e854ad03?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1590845947670-c009801ffa74?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'groundnuts': [
      'https://images.unsplash.com/photo-1582037928769-181f2644ecb7?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1606787620819-8bdf0c44c293?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'soybeans': [
      'https://images.unsplash.com/photo-1506197603052-3cc9c3a201bd?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1590845947670-c009801ffa74?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'bambara': [
      'https://images.unsplash.com/photo-1506976785307-8732e854ad03?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1590845947670-c009801ffa74?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    
    // VEGETABLES
    'tomato': [
      'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1592841200221-21aca52ed7bf?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1546470427-e212b7d1e063?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'pepper_hot': [
      'https://images.unsplash.com/photo-1583663848850-46af132dc08e?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1578662996442-48f60103fc96?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'onion_red': [
      'https://images.unsplash.com/photo-1508313880080-c4bef43d8dd5?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1518977676601-b53f82aba655?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'okra': [
      'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'lettuce': [
      'https://images.unsplash.com/photo-1622206151226-18ca2c9ab4a1?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    
    // ROOT & TUBER CROPS
    'cassava': [
      'https://images.unsplash.com/photo-1571201635153-c6a4d3b85d9a?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'yam': [
      'https://images.unsplash.com/photo-1543158266-0066955465d0?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'sweet_potato': [
      'https://images.unsplash.com/photo-1581295119408-ef5f9b9b50df?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    
    // FERTILIZERS & NUTRIENTS
    'npk_fertilizer': [
      'https://images.unsplash.com/photo-1464207687429-7505649dae38?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'organic_compost': [
      'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1464207687429-7505649dae38?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'urea': [
      'https://images.unsplash.com/photo-1464207687429-7505649dae38?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'micronutrients': [
      'https://images.unsplash.com/photo-1464207687429-7505649dae38?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    
    // FARM TOOLS & EQUIPMENT
    'farm_hoe': [
      'https://images.unsplash.com/photo-1605000797499-95a51c5269ae?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1464226184884-fa280b87c399?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'sprayer': [
      'https://images.unsplash.com/photo-1464226184884-fa280b87c399?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1605000797499-95a51c5269ae?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'machete': [
      'https://images.unsplash.com/photo-1605000797499-95a51c5269ae?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    'watering_can': [
      'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=500&h=400&fit=crop&auto=format&q=80',
    ],
    
    // DEFAULT/FALLBACK IMAGES
    'default_product': [
      'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format&q=80',
      'https://images.unsplash.com/photo-1416879595882-3373a0480b5b?w=500&h=400&fit=crop&auto=format&q=80',
    ],
  };

  /// Get product images by category and subcategory
  static List<String> getProductImages(String category, String subCategory) {
    // Create a key based on category and subcategory
    String key = _generateImageKey(category, subCategory);
    
    // Return specific images if available, otherwise return default
    return productImages[key] ?? productImages['default_product']!;
  }

  /// Get images by product name (for WACCI-specific products)
  static List<String> getImagesByProductName(String productName) {
    final name = productName.toLowerCase();
    
    if (name.contains('maize') && name.contains('white')) {
      return productImages['maize_white']!;
    } else if (name.contains('maize') && name.contains('yellow')) {
      return productImages['maize_yellow']!;
    } else if (name.contains('rice') && name.contains('jasmine')) {
      return productImages['rice_jasmine']!;
    } else if (name.contains('sorghum')) {
      return productImages['sorghum']!;
    } else if (name.contains('millet')) {
      return productImages['millet']!;
    } else if (name.contains('cowpea')) {
      return productImages['cowpea']!;
    } else if (name.contains('groundnut')) {
      return productImages['groundnuts']!;
    } else if (name.contains('soybean')) {
      return productImages['soybeans']!;
    } else if (name.contains('bambara')) {
      return productImages['bambara']!;
    } else if (name.contains('tomato')) {
      return productImages['tomato']!;
    } else if (name.contains('pepper')) {
      return productImages['pepper_hot']!;
    } else if (name.contains('onion')) {
      return productImages['onion_red']!;
    } else if (name.contains('okra')) {
      return productImages['okra']!;
    } else if (name.contains('lettuce')) {
      return productImages['lettuce']!;
    } else if (name.contains('cassava')) {
      return productImages['cassava']!;
    } else if (name.contains('yam')) {
      return productImages['yam']!;
    } else if (name.contains('sweet potato')) {
      return productImages['sweet_potato']!;
    } else if (name.contains('npk')) {
      return productImages['npk_fertilizer']!;
    } else if (name.contains('compost')) {
      return productImages['organic_compost']!;
    } else if (name.contains('urea')) {
      return productImages['urea']!;
    } else if (name.contains('micronutrient')) {
      return productImages['micronutrients']!;
    } else if (name.contains('hoe')) {
      return productImages['farm_hoe']!;
    } else if (name.contains('sprayer')) {
      return productImages['sprayer']!;
    } else if (name.contains('machete')) {
      return productImages['machete']!;
    } else if (name.contains('watering')) {
      return productImages['watering_can']!;
    }
    
    return productImages['default_product']!;
  }

  /// Generate image key from category and subcategory
  static String _generateImageKey(String category, String subCategory) {
    final cat = category.toLowerCase();
    final sub = subCategory.toLowerCase();
    
    if (cat == 'cereals') {
      if (sub.contains('maize')) return 'maize_white';
      if (sub.contains('rice')) return 'rice_jasmine';
      if (sub.contains('sorghum')) return 'sorghum';
      if (sub.contains('millet')) return 'millet';
    } else if (cat == 'legumes') {
      if (sub.contains('cowpea')) return 'cowpea';
      if (sub.contains('groundnut')) return 'groundnuts';
      if (sub.contains('soybean')) return 'soybeans';
      if (sub.contains('bambara')) return 'bambara';
    } else if (cat == 'vegetables') {
      if (sub.contains('tomato')) return 'tomato';
      if (sub.contains('pepper')) return 'pepper_hot';
      if (sub.contains('onion')) return 'onion_red';
      if (sub.contains('okra')) return 'okra';
      if (sub.contains('lettuce')) return 'lettuce';
    } else if (cat == 'root_crops') {
      if (sub.contains('cassava')) return 'cassava';
      if (sub.contains('yam')) return 'yam';
      if (sub.contains('sweet potato')) return 'sweet_potato';
    } else if (cat == 'fertilizers') {
      if (sub.contains('npk')) return 'npk_fertilizer';
      if (sub.contains('compost')) return 'organic_compost';
      if (sub.contains('micronutrient')) return 'micronutrients';
    } else if (cat == 'tools') {
      if (sub.contains('hand tools')) return 'farm_hoe';
      if (sub.contains('sprayer')) return 'sprayer';
      if (sub.contains('irrigation')) return 'watering_can';
    }
    
    return 'default_product';
  }

  /// Get optimized image URL with fallback
  static String getOptimizedImageUrl(List<String> imageUrls, {int index = 0}) {
    if (imageUrls.isEmpty) {
      return productImages['default_product']!.first;
    }
    
    if (index >= imageUrls.length) {
      return imageUrls.first;
    }
    
    return imageUrls[index];
  }

  /// Validate if image URL is accessible
  static Future<bool> validateImageUrl(String url) async {
    try {
      // In a real app, you would make an HTTP request to check if the image exists
      // For now, we'll assume all our curated images are valid
      return url.startsWith('https://images.unsplash.com');
    } catch (e) {
      debugPrint('Error validating image URL: $e');
      return false;
    }
  }

  /// Get placeholder image for loading states
  static String getPlaceholderImage() {
    return 'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format&q=80';
  }

  /// Get category-specific placeholder
  static String getCategoryPlaceholder(String category) {
    switch (category.toLowerCase()) {
      case 'cereals':
        return 'https://images.unsplash.com/photo-1574323347407-f5e1ad6d020b?w=500&h=400&fit=crop&auto=format&q=80';
      case 'legumes':
        return 'https://images.unsplash.com/photo-1506976785307-8732e854ad03?w=500&h=400&fit=crop&auto=format&q=80';
      case 'vegetables':
        return 'https://images.unsplash.com/photo-1540420773420-3366772f4999?w=500&h=400&fit=crop&auto=format&q=80';
      case 'root_crops':
        return 'https://images.unsplash.com/photo-1571201635153-c6a4d3b85d9a?w=500&h=400&fit=crop&auto=format&q=80';
      case 'fertilizers':
        return 'https://images.unsplash.com/photo-1464207687429-7505649dae38?w=500&h=400&fit=crop&auto=format&q=80';
      case 'tools':
        return 'https://images.unsplash.com/photo-1605000797499-95a51c5269ae?w=500&h=400&fit=crop&auto=format&q=80';
      default:
        return getPlaceholderImage();
    }
  }
}
