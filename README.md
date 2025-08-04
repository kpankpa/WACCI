# WACCI Agricultural E-Commerce App

A comprehensive Flutter e-commerce application for the West Africa Centre for Crop Improvement (WACCI), enabling farmers and agricultural stakeholders to browse, purchase, and receive premium agricultural seeds, grains, and commodities across Ghana and West Africa.

##  About WACCI

The West Africa Centre for Crop Improvement (WACCI) is dedicated to developing improved crop varieties and agricultural solutions for West Africa. This mobile application serves as a digital marketplace for WACCI's premium agricultural products, connecting farmers with quality seeds and grains.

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
- `flutter_riverpod: ^2.3.6` - State management
- `firebase_core: ^2.15.0` - Firebase integration
- `firebase_auth: ^4.7.2` - Authentication
- `cloud_firestore: ^4.8.4` - Database
- `cached_network_image: ^3.2.3` - Image optimization
- `iconly: ^1.0.1` - Professional icons
- `go_router: ^8.2.0` - Navigation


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
│   ├── assets.dart            # Asset management
│   └── routes.dart            # App routing
│
├── models/                     # Data models
│   ├── product_model.dart     # Product data structure
│   ├── user_model.dart        # User data structure
│   ├── cart_model.dart        # Shopping cart model
│   └── order_model.dart       # Order data structure
│
├── services/                   # External services
│   ├── auth_service.dart      # Authentication service
│   ├── product_service.dart   # Product management
│   ├── cart_service.dart      # Cart operations
│   └── order_service.dart     # Order processing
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
│   │   └── forgot_password_screen.dart
│   │
│   ├── home/
│   │   ├── enhanced_home_screen.dart     #  Enhanced with e-commerce features
│   │   └── dashboard_screen.dart
│   │
│   ├── search/
│   │   └── enhanced_search_screen.dart   #  Professional search interface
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
│   │   └── enhanced_checkout_screen.dart #  4-step checkout process
│   │
│   ├── orders/
│   │   ├── order_history_screen.dart
│   │   └── order_tracking_screen.dart
│   │
│   ├── profile/
│   │   └── profile_screen.dart
│   │
│   └── admin/
│       ├── admin_dashboard_screen.dart
│       └── product_management_screen.dart
│
├── widgets/                    # Reusable components
│   ├── enhanced_ui_components.dart  #  Professional e-commerce components
│   ├── product_card.dart           # Product display cards
│   ├── custom_button.dart          # Branded buttons
│   ├── loading_spinner.dart        # Loading indicators
│   ├── app_logo.dart              # WACCI logo component
│   └── wacci_error_screen.dart    # Error handling
│
└── utils/                      # Utilities
    ├── validators.dart         # Input validation
    ├── formatters.dart         # Data formatting
    ├── data_seeder.dart        # Sample data
    └── data_seeder.dart        # Comprehensive data seeding utilities
```


##  Getting Started

### Prerequisites
- Flutter SDK (>=3.7.2)
- Dart SDK (>=2.19.0)
- Firebase project setup
- Android Studio / VS Code with Flutter extensions

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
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
**Email**: kaylonprince@gmail.com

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

