class AppConstants {
  // App Info
  static const String appName = 'WACCI Marketplace';
  static const String appVersion = '1.0.0';
  
  // API Endpoints (if using REST API alongside Firebase)
  // static const String baseUrl = 'https://api.wacci.com';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String ordersCollection = 'orders';
  static const String categoriesCollection = 'categories';
  static const String cartCollection = 'cart';
  
  // Storage Paths
  static const String productImagesPath = 'product_images';
  static const String userProfileImagesPath = 'user_profiles';
  
  // Shared Preferences Keys
  static const String userTokenKey = 'user_token';
  static const String userIdKey = 'user_id';
  static const String onboardingCompletedKey = 'onboarding_completed';
  static const String cartKey = 'cart_items';
  
  // WACCI Product Categories
  static const List<String> productCategories = [
    'All',
    'cereals',           // Cereals & Grains
    'legumes',           // Legumes & Pulses  
    'vegetables',        // Vegetables
    'root_crops',        // Root & Tuber Crops
    'improved_seeds',    // Improved Seeds
    'fertilizers',       // Fertilizers & Nutrients
    'tools',            // Farm Tools & Equipment
    'inputs',           // Agricultural Inputs
  ];
  
  // WACCI Product Category Display Names
  static const Map<String, String> categoryDisplayNames = {
    'All': 'All Products',
    'cereals': 'Cereals & Grains',
    'legumes': 'Legumes & Pulses',
    'vegetables': 'Vegetables',
    'root_crops': 'Root & Tuber Crops',
    'improved_seeds': 'Improved Seeds',
    'fertilizers': 'Fertilizers & Nutrients',
    'tools': 'Farm Tools & Equipment',
    'inputs': 'Agricultural Inputs',
  };
  
  // WACCI Cereal & Grain Types
  static const List<String> cerealTypes = [
    'Maize',
    'Rice', 
    'Sorghum',
    'Millet',
    'Oats',
    'Quinoa',
  ];
  
  // WACCI Vegetable Seeds
  static const List<String> vegetableSeeds = [
    'Tomato',
    'Pepper',
    'Onion',
    'Okra',
    'Lettuce',
    'Leafy Greens',
  ];
  
  // WACCI Legume & Pulse Types
  static const List<String> legumeTypes = [
    'Cowpeas',
    'Groundnuts',
    'Soybeans',
    'Bambara Beans',
    'Black Beans',
    'Kidney Beans',
    'Lentils',
  ];
  
  // WACCI Root & Tuber Crops
  static const List<String> rootCropTypes = [
    'Cassava',
    'Yam',
    'Sweet Potato', 
    'Cocoyam',
  ];
  
  // WACCI Product Tags for Search Enhancement
  static const List<String> commonProductTags = [
    'drought-tolerant',
    'high-yield',
    'disease-resistant',
    'improved-variety',
    'organic',
    'climate-smart',
    'nutritious',
    'pest-resistant',
    'premium',
    'wacci-certified',
  ];
  
  // Order Status
  static const String orderPending = 'pending';
  static const String orderProcessing = 'processing';
  static const String orderShipped = 'shipped';
  static const String orderDelivered = 'delivered';
  static const String orderCancelled = 'cancelled';
  
  // Payment Methods
  static const List<String> paymentMethods = [
    'Mobile Money',
    'Credit Card',
    'Bank Transfer',
    'Cash on Delivery',
  ];
  
  // Delivery Options
  static const List<String> deliveryOptions = [
    'Standard Delivery (3-5 days)',
    'Express Delivery (1-2 days)',
    'Same Day Delivery',
  ];
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxProductNameLength = 100;
  static const int maxDescriptionLength = 500;
  
  // Pagination
  static const int productsPerPage = 20;
  static const int ordersPerPage = 10;
  
  // Currency
  static const String currency = '₵';
  static const String currencyCode = 'GHS';
  
  // Contact Info
  static const String supportEmail = 'support@wacci.com';
  static const String supportPhone = '+233 123 456 789';
  static const String companyAddress = 'WACCI, University of Ghana, Legon';
  
  // Social Media
  static const String facebookUrl = 'https://facebook.com/wacci';
  static const String twitterUrl = 'https://twitter.com/wacci';
  static const String instagramUrl = 'https://instagram.com/wacci';
  
  // Error Messages
  static const String networkError = 'Please check your internet connection';
  static const String serverError = 'Server error. Please try again later';
  static const String unknownError = 'An unknown error occurred';
  static const String authError = 'Authentication failed';
  static const String permissionError = 'Permission denied';
}
