import 'package:flutter/material.dart';
import '../views/auth/login_screen.dart';
import '../views/auth/register_screen.dart';
import '../views/home/main_screen.dart';
import '../views/search/search_screen.dart';
import '../views/cart/cart_screen.dart';
import '../views/profile/profile_screen.dart';
import '../views/product/product_detail_screen.dart';
import '../views/category/category_screen.dart';
import '../views/checkout/checkout_screen.dart';
import '../views/orders/order_tracking_screen.dart';
import '../views/admin/admin_main_screen.dart';
import '../views/admin/admin_dashboard_screen.dart';
import '../views/admin/admin_products_screen.dart';
import '../views/admin/admin_order_management_screen.dart';
import '../views/admin/admin_users_screen.dart';
import '../views/admin/admin_data_seeder_screen.dart';
import '../views/admin/admin_add_product_screen.dart';
import '../views/admin/admin_edit_product_screen.dart';
import '../models/product_model.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String main = '/main';
  static const String search = '/search';
  static const String cart = '/cart';
  static const String profile = '/profile';
  static const String productDetail = '/product-detail';
  static const String category = '/category';
  static const String checkout = '/checkout';
  
  // Profile sub-routes
  static const String settings = '/settings';
  static const String editProfile = '/edit-profile';
  static const String addresses = '/addresses';
  static const String paymentMethods = '/payment-methods';
  static const String orderHistory = '/order-history';
  static const String orderTracking = '/order-tracking';
  static const String wishlist = '/wishlist';
  static const String support = '/support';
  static const String terms = '/terms';
  
  // Admin routes
  static const String adminMain = '/admin-main';
  static const String adminDashboard = '/admin-dashboard';
  static const String adminProducts = '/admin-products';
  static const String adminOrderManagement = '/admin-order-management';
  static const String adminUsers = '/admin-users';
  static const String adminAddProduct = '/admin-add-product';
  static const String adminEditProduct = '/admin-edit-product';
  static const String adminDataSeeder = '/admin-data-seeder';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    print('🚀 [NAVIGATION] Generating route: ${settings.name}');
    if (settings.arguments != null) {
      print('🚀 [NAVIGATION] Route arguments: ${settings.arguments}');
    }
    
    switch (settings.name) {
      case AppRoutes.login:
        print('🚀 [NAVIGATION] → LoginScreen');
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );

      case AppRoutes.register:
        print('🚀 [NAVIGATION] → RegisterScreen');
        return MaterialPageRoute(
          builder: (_) => const RegisterScreen(),
          settings: settings,
        );

      case AppRoutes.home:
      case AppRoutes.main:
        print('🚀 [NAVIGATION] → MainScreen');
        return MaterialPageRoute(
          builder: (_) => const MainScreen(),
          settings: settings,
        );

      case AppRoutes.search:
        return MaterialPageRoute(
          builder: (_) => const SearchScreen(isInTabView: false),
          settings: settings,
        );

      case AppRoutes.cart:
        return MaterialPageRoute(
          builder: (_) => const CartScreen(isInTabView: false),
          settings: settings,
        );

      case AppRoutes.profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(isInTabView: false),
          settings: settings,
        );

      case AppRoutes.productDetail:
        if (settings.arguments is ProductModel) {
          return MaterialPageRoute(
            builder: (_) => ProductDetailScreen(
              product: settings.arguments as ProductModel,
            ),
            settings: settings,
          );
        }
        return _errorRoute();

      case AppRoutes.category:
        final args = settings.arguments as Map<String, String>?;
        if (args != null && args['category'] != null) {
          return MaterialPageRoute(
            builder: (_) => CategoryScreen(
              category: args['category']!,
              subCategory: args['subCategory'],
            ),
            settings: settings,
          );
        }
        return _errorRoute();

      case AppRoutes.checkout:
        return MaterialPageRoute(
          builder: (_) => const CheckoutScreen(),
          settings: settings,
        );

      // Admin routes
      case AppRoutes.adminMain:
        return MaterialPageRoute(
          builder: (_) => const AdminMainScreen(),
          settings: settings,
        );

      case AppRoutes.adminDashboard:
        return MaterialPageRoute(
          builder: (_) => const AdminDashboardScreen(),
          settings: settings,
        );

      case AppRoutes.adminProducts:
        return MaterialPageRoute(
          builder: (_) => const AdminProductsScreen(),
          settings: settings,
        );

      case AppRoutes.adminOrderManagement:
        return MaterialPageRoute(
          builder: (_) => const AdminOrderManagementScreen(),
          settings: settings,
        );

      case AppRoutes.adminUsers:
        return MaterialPageRoute(
          builder: (_) => const AdminUsersScreen(),
          settings: settings,
        );

      case AppRoutes.adminDataSeeder:
        return MaterialPageRoute(
          builder: (_) => const AdminDataSeederScreen(),
          settings: settings,
        );

      // Profile sub-routes (placeholder implementations)
      case AppRoutes.settings:
        return MaterialPageRoute(
          builder: (_) => const PlaceholderScreen(title: 'Settings'),
          settings: settings,
        );

      case AppRoutes.editProfile:
        return MaterialPageRoute(
          builder: (_) => const PlaceholderScreen(title: 'Edit Profile'),
          settings: settings,
        );

      case AppRoutes.addresses:
        return MaterialPageRoute(
          builder: (_) => const PlaceholderScreen(title: 'Addresses'),
          settings: settings,
        );

      case AppRoutes.paymentMethods:
        return MaterialPageRoute(
          builder: (_) => const PlaceholderScreen(title: 'Payment Methods'),
          settings: settings,
        );

      case AppRoutes.orderHistory:
        return MaterialPageRoute(
          builder: (_) => const PlaceholderScreen(title: 'Order History'),
          settings: settings,
        );

      case AppRoutes.orderTracking:
        return MaterialPageRoute(
          builder: (_) => const OrderTrackingScreen(),
          settings: settings,
        );

      case AppRoutes.wishlist:
        return MaterialPageRoute(
          builder: (_) => const PlaceholderScreen(title: 'Wishlist'),
          settings: settings,
        );

      case AppRoutes.support:
        return MaterialPageRoute(
          builder: (_) => const PlaceholderScreen(title: 'Support'),
          settings: settings,
        );

      case AppRoutes.terms:
        return MaterialPageRoute(
          builder: (_) => const PlaceholderScreen(title: 'Terms & Conditions'),
          settings: settings,
        );

      case AppRoutes.adminAddProduct:
        print('🚀 [NAVIGATION] → AdminAddProductScreen');
        return MaterialPageRoute(
          builder: (_) => const AdminAddProductScreen(),
          settings: settings,
        );

      case AppRoutes.adminEditProduct:
        print('🚀 [NAVIGATION] → AdminEditProductScreen');
        final product = settings.arguments as ProductModel?;
        if (product == null) {
          print('❌ [NAVIGATION] No product provided for edit');
          return _errorRoute();
        }
        return MaterialPageRoute(
          builder: (_) => AdminEditProductScreen(product: product),
          settings: settings,
        );

      default:
        print('❌ [NAVIGATION] Unknown route: ${settings.name}');
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute() {
    print('🚨 [NAVIGATION] Showing error route');
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(
          title: const Text('Error'),
        ),
        body: const Center(
          child: Text('Page not found'),
        ),
      ),
    );
  }
}

// Placeholder screen for unimplemented features
class PlaceholderScreen extends StatelessWidget {
  final String title;
  
  const PlaceholderScreen({
    super.key, 
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              '$title - Coming Soon',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This feature is under development',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
