# WACCI Agricultural E-Commerce App

A comprehensive Flutter e-commerce application for the West Africa Centre for Crop Improvement (WACCI), enabling farmers and agricultural stakeholders to browse, purchase, and receive premium agricultural seeds, grains, and commodities across Ghana and West Africa.

##  About WACCI

The West Africa Centre for Crop Improvement (WACCI### **Technical Excellence**
- **Clean Architecture** - Separation of concerns with models, services, providers
- **Code Generation** - Riverpod generators for type-safe state management
- **Firebase Integration** - Centralized FirebaseService for all database operations
- **Error Handling** - Comprehensive error screens and graceful failure handling
- **Performance Optimization** - Cached images, lazy loading, efficient state management
- **Responsive Design** - Mobile-first UI with Flutter best practices
- **Code Quality** - Zero compilation errors, Flutter lints compliance

### **Development Tools & Scripts**
- **Process Management Scripts** - PowerShell/Batch scripts for development cleanup
- **Build Configurations** - Android/iOS build setups
- **Testing Infrastructure** - Unit test support and debugging toolsdedicated to developing improved crop varieties and agricultural solutions for West Africa. This mobile application serves as a digital marketplace for WACCI's premium agricultural products, connecting farmers with quality seeds and grains.

##  User Story
**As a farmer/agricultural stakeholder**, I want to browse, search for, and purchase high-quality seeds and grains easily from WACCI using a mobile app, so that I can get reliable planting materials delivered without needing to visit a physical store.

## Features Implemented

###  Enhanced Home Screen
- **Visual hierarchy design** following e-commerce best practices
- **WACCI Agricultural Hub** branding with authentic messaging
- **Quick Actions Bar** with agricultural-specific actions:
  - Search Seeds
  - Scan QR (for product verification)
  - Wishlist management
  - Category browsing
- **Agricultural Categories**: Cereals, Legumes, Vegetables, Root Crops, Improved Seeds
- **Featured Products Grid** with professional product cards
- **Trust Indicators**: Secure Payment, Ghana-wide Delivery, WACCI Certified
- **Sales funnel optimization** for better conversion

###  Enhanced Search & Discovery
- **Professional search interface** with auto-focus functionality
- **Recent and popular search suggestions**
- **Category grid navigation**
- **Advanced filter bottom sheet**
- **WACCI-specific search** for seeds, grains, and legumes

###  Enhanced Checkout Process
- **4-step streamlined checkout** process
- **Progress tracking indicator**
- **Multiple delivery options**
- **Secure payment methods** (Mobile Money, Card payments)
- **Order confirmation** with tracking information
- **Security indicators** for user trust

###  Enhanced Admin Panel
- **Comprehensive Admin Dashboard** with real-time analytics
- **Product Management** - Add, edit, delete products with image uploads
- **Order Management** - Track and manage customer orders
- **User Management** - View and manage user accounts
- **Data Seeding Tools** - Populate database with realistic sample data
- **Real-time Statistics** - Live data from Firebase Firestore
- **Admin Authentication** - Secure admin-only access

###  Professional UI Components
- **Enhanced UI Components Library** with reusable widgets:
  - `QuickActionsBar`: Professional action buttons
  - `CategoryCard`: Stylish category selection cards
  - `TrustIndicators`: Configurable trust signals
- **WACCI branding integration** throughout the app
- **Responsive design** following Flutter best practices

## 🛠 Technical Implementation

### **Architecture & State Management**
- **Flutter 3.7.2** with latest Dart features
- **Riverpod** for state management
- **Clean architecture** with separation of concerns
- **Firebase backend** integration

### **Key Packages Used**
- `flutter_riverpod: ^2.6.1` - State management with code generation
- `firebase_core: ^3.8.0` - Firebase integration
- `firebase_auth: ^5.3.3` - Authentication
- `cloud_firestore: ^5.6.0` - Database
- `firebase_storage: ^12.3.6` - File storage
- `cached_network_image: ^3.4.1` - Image optimization
- `go_router: ^14.8.1` - Navigation
- `iconly: ^1.0.1` - Professional icons
- `google_fonts: ^6.2.1` - Typography
- `flutter_staggered_grid_view: ^0.7.0` - Grid layouts
- `shimmer: ^3.0.0` - Loading animations
- `image_picker: ^1.1.2` - Image selection
- `uuid: ^4.5.1` - Unique identifiers
- `shared_preferences: ^2.3.3` - Local storage


## Core Features & Requirements

###  Authentication System
1. Sign up, login, and logout using Firebase Authentication
2. User registration and login
3. Profile management
4. Secure session handling

###  Product Management
2. Display a list of farm products with images, prices, and descriptions
3. Categorize products by agricultural types
4. Allow users to search for products and filter by category or price
5. Product details with planting instructions and benefits

###  E-Commerce Functionality
5. Add/remove items from the cart
6. View total cost and proceed to checkout
7. Place orders and view order history
8. Multiple payment methods (Mobile Money, Card)

###  Admin Features
8. Admin panel to manage product listings and orders
9. Use Firestore for product and order data
10. Firebase Storage for product images

###  User Experience
11. Use Flutter widgets to create a clean and responsive interface
12. Publish the app to the Google Play Store

## Deliverables
*Browse Catalog

*Customers can view all available seeds and grains with name, image, price, and quantity info.

*Search & Filter

*Users can search by crop name (e.g., “maize”, “sorghum”).

*Filters for seed type (grain/vegetable), price range, and availability.

*Product Details

*Clicking an item shows details: description, benefits, planting instructions, pricing per kg, stock level.

*Add to Cart & Purchase

*Users can add products to a shopping cart.

*They can modify quantity and see total price.

*Proceed to checkout and make payment (e.g., via Mobile Money or Card).

*User Authentication

*Users can register and log in with email/phone.

*Logged-in users can view order history.

*Order Confirmation & Status Tracking

*After payment, users receive order confirmation.

*Track status: “Processing”, “Shipped”, or “Delivered”.

*Delivery Information

*User can add or select delivery address.

*Estimated delivery time shown.

*Admin Upload

WACCI staff can upload new seeds/products via dashboard (this can be handled via backend (firebase) or web admin).

##  App Screens Overview

###  **Enhanced Home Screen** 
- WACCI Agricultural Hub branding
- Quick actions for agricultural tasks
- Category-based navigation
- Featured products showcase
- Trust indicators for user confidence

###  **Enhanced Search Screen** 
- Professional search interface
- Auto-focus search functionality
- Recent and popular suggestions
- Category grid navigation
- Advanced filtering options

###  **Enhanced Checkout Screen** 
- 4-step streamlined process
- Progress tracking
- Multiple delivery options
- Secure payment integration
- Order confirmation

###  **Additional Screens**
- User authentication (Login/Register)
- Product detail pages
- Shopping cart management
- Order history and tracking
- User profile management
- Admin dashboard for product management

##  Project Structure

```
lib/
├── main.dart                   # App entry point
│
├── config/                     # Configuration files
│   ├── theme.dart             # WACCI brand theme
│   ├── constants.dart         # App constants
│   ├── admin_constants.dart   # Admin-specific constants
│   ├── assets.dart            # Asset management
│   ├── routes.dart            # App routing configuration
│   └── firebase_config.dart   # Firebase configuration
│
├── models/                     # Data models
│   ├── product_model.dart     # Product data structure
│   ├── user_model.dart        # User data structure
│   ├── cart_model.dart        # Shopping cart model
│   └── order_model.dart       # Order data structure
│
├── services/                   # External services
│   ├── auth_service.dart      # Authentication service
│   ├── firebase_service.dart  # Core Firebase operations
│   ├── product_service.dart   # Product management
│   ├── order_service.dart     # Order processing
│   └── firestore_test.dart    # Database testing utilities
│
├── providers/                  # State management
│   ├── auth_provider.dart     # Authentication state
│   ├── product_provider.dart  # Product state
│   ├── cart_provider.dart     # Cart state
│   └── order_provider.dart    # Order state
│
├── views/                      # UI Screens
│   ├── auth/
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── auth_wrapper.dart
│   │   ├── auth_test_screen.dart
│   │   └── simple_auth_test.dart
│   │
│   ├── home/
│   │   ├── enhanced_home_screen.dart     #  Enhanced with e-commerce features
│   │   ├── home_screen.dart
│   │   └── main_screen.dart
│   │
│   ├── search/
│   │   └── search_screen.dart            #  Professional search interface
│   │
│   ├── product/
│   │   ├── product_detail_screen.dart
│   │   ├── product_list_screen.dart
│   │   └── category_screen.dart
│   │
│   ├── cart/
│   │   └── cart_screen.dart
│   │
│   ├── checkout/
│   │   └── checkout_screen.dart          #  Streamlined checkout process
│   │
│   ├── category/
│   │   └── category_screen.dart
│   │
│   ├── profile/
│   │   └── profile_screen.dart
│   │
│   ├── admin/                            #  Comprehensive admin panel
│   │   ├── admin_main_screen.dart
│   │   ├── admin_dashboard_screen.dart   #  Real-time analytics dashboard
│   │   ├── admin_products_screen.dart    #  Product management
│   │   ├── admin_orders_screen.dart      #  Order management
│   │   ├── admin_users_screen.dart       #  User management
│   │   └── admin_data_seeder_screen.dart #  Data seeding interface
│   │
│   └── test/
│       └── test_screens/                 #  Development testing screens
│
├── widgets/                    # Reusable components
│   ├── enhanced_ui_components.dart  #  Professional e-commerce components
│   ├── product_card.dart           # Product display cards
│   ├── custom_button.dart          # Branded buttons
│   ├── loading_spinner.dart        # Loading indicators
│   ├── app_logo.dart              # WACCI logo component
│   ├── promo_banner.dart          # Promotional banners
│   └── wacci_error_screen.dart    # Error handling
│
├── theme/                      # Theme configuration
│   └── app_theme.dart         # Centralized theme management
│
└── utils/                      # Utilities
    ├── validators.dart         # Input validation
    ├── formatters.dart         # Data formatting
    └── data_seeder.dart        # Comprehensive data seeding with 15+ realistic products
```


##  Getting Started

### Prerequisites
- Flutter SDK (>=3.7.2)
- Dart SDK (>=3.7.2)
- Firebase project setup
- Android Studio / VS Code with Flutter extensions

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/kpankpa/WACCI.git
   cd wacci
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a new Firebase project at [Firebase Console](https://console.firebase.google.com)
   - Add Android/iOS apps to your Firebase project
   - Download and add configuration files:
     - `google-services.json` (Android)
     - `GoogleService-Info.plist` (iOS)
   - Enable Authentication, Firestore, and Storage

4. **Configure Firebase Services**
   - Enable Email/Password authentication
   - Set up Firestore database
   - Configure Firebase Storage for product images

5. **Run the application**
   ```bash
   flutter run
   ```

### **Admin Access**
- **Admin Dashboard**: Access via `/admin` route or through navigation
- **Data Seeding**: Use the admin panel to populate the database with sample data
- **Product Management**: Add, edit, and manage agricultural products
- **Real-time Analytics**: View live statistics and user data

### **Sample Data**
The app includes a comprehensive data seeder with:
- **15+ Realistic Products**: Grains, legumes, vegetables, seeds
- **8 Categories**: Organized agricultural product categories
- **6 Sample Users**: Including admin and customer accounts
- **Sample Orders & Reviews**: Complete e-commerce data set

##  Current Implementation Status

### ✅ **Fully Implemented & Working**
- **Complete Firebase Integration** - Authentication, Firestore, Storage
- **Admin Dashboard** - Real-time analytics with live data streaming
- **Product Management System** - Full CRUD operations for products
- **User Authentication** - Login, registration, secure session management
- **Data Seeding System** - 15+ realistic agricultural products with comprehensive data
- **Professional UI Components** - Reusable, branded components library
- **State Management** - Riverpod with code generation and providers
- **Navigation System** - Go Router with proper route management
- **Theme System** - Consistent WACCI branding throughout the app

### 🚧 **In Development**
- **Shopping Cart Functionality** - Add to cart, quantity management
- **Checkout Process** - Payment integration and order placement
- **Order Management** - Order history and tracking
- **Product Search & Filtering** - Advanced search capabilities
- **User Profile Management** - Profile editing and preferences

### 📋 **Planned Features**
- **Payment Integration** - Mobile Money and card payments
- **Order Tracking** - Real-time delivery status
- **Push Notifications** - Order updates and promotions
- **Image Upload** - Product image management for admin
- **Analytics Dashboard** - Advanced business intelligence

##  Key Achievements

###  **E-Commerce Best Practices Implementation**
- Professional visual hierarchy
- Sales funnel optimization
- User experience enhancement
- Mobile-first responsive design

###  **WACCI-Specific Customization**
- Authentic agricultural content
- Ghana-focused delivery options
- WACCI certification branding
- Agricultural category structure

###  **Technical Excellence**
- Clean, maintainable code architecture
- Comprehensive error handling
- Performance optimization
- Responsive UI components

###  **Quality Assurance**
- Zero compilation errors
- Flutter analysis compliance
- Code optimization and cleanup
- Comprehensive testing support

##  Firebase Configuration

**Firebase Project**: Create at [Firebase Console](https://console.firebase.google.com)
**Repository**: [GitHub - WACCI](https://github.com/kpankpa/WACCI.git)

### Required Firebase Services:
- **Authentication**: Email/Password, Phone (optional)
- **Firestore Database**: Product catalog, user data, orders
- **Firebase Storage**: Product images, user avatars
- **Cloud Functions**: Order processing, notifications (optional)

##  Deployment

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

### Google Play Store
- Follow Flutter's [deployment guide](https://docs.flutter.dev/deployment/android)
- Configure app signing
- Create store listing with WACCI branding

##  Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

##  License

This project is developed for educational purposes in collaboration with WACCI (West Africa Centre for Crop Improvement).

##  Acknowledgments

- **WACCI** - West Africa Centre for Crop Improvement
- **Flutter Team** - For the excellent framework
- **Firebase** - For backend services
- **Iconly** - For professional icons

---

**Built with love for African Agriculture** 🌾

