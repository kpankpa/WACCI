import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../config/routes.dart';

class ProfileNavigationHelper {
  static void navigateToEditProfile(BuildContext context) {
    // TODO: Navigate to edit profile screen
    _showComingSoonSnackBar(context, 'Edit Profile');
  }

  static void navigateToAddresses(BuildContext context) {
    // TODO: Navigate to addresses screen
    _showComingSoonSnackBar(context, 'Address Management');
  }

  static void navigateToPaymentMethods(BuildContext context) {
    // TODO: Navigate to payment methods screen
    _showComingSoonSnackBar(context, 'Payment Methods');
  }

  static void navigateToOrderHistory(BuildContext context) {
    // Navigate to existing order tracking screen
    Navigator.pushNamed(context, AppRoutes.orderTracking);
  }

  static void navigateToWishlist(BuildContext context) {
    // TODO: Navigate to wishlist screen
    _showComingSoonSnackBar(context, 'Wishlist');
  }

  static void navigateToTrackOrders(BuildContext context) {
    // Navigate to existing order tracking screen
    Navigator.pushNamed(context, AppRoutes.orderTracking);
  }

  static void navigateToAdminDashboard(BuildContext context) {
    // Navigate to existing admin dashboard
    Navigator.pushNamed(context, AppRoutes.adminMain);
  }

  static void navigateToProductManagement(BuildContext context) {
    // Navigate to existing admin products
    Navigator.pushNamed(context, AppRoutes.adminProducts);
  }

  static void navigateToOrderManagement(BuildContext context) {
    // Navigate to existing admin orders  
    Navigator.pushNamed(context, AppRoutes.adminOrderManagement);
  }

  static void navigateToUserManagement(BuildContext context) {
    // Navigate to existing admin users screen
    Navigator.pushNamed(context, AppRoutes.adminUsers);
  }

  static void navigateToNotificationSettings(BuildContext context) {
    // TODO: Navigate to notification settings
    _showComingSoonSnackBar(context, 'Notification Settings');
  }

  static void navigateToPrivacySecurity(BuildContext context) {
    // TODO: Navigate to privacy & security settings
    _showComingSoonSnackBar(context, 'Privacy & Security');
  }

  static void navigateToHelpSupport(BuildContext context) {
    // TODO: Navigate to help & support
    _showComingSoonSnackBar(context, 'Help & Support');
  }

  static void navigateToAbout(BuildContext context) {
    // TODO: Navigate to about screen
    _showAboutDialog(context);
  }

  static void _showComingSoonSnackBar(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature is coming soon!'),
        backgroundColor: const Color(0xFF3B82F6),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  static void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('About WACCI'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('WACCI - Your trusted shopping companion'),
            SizedBox(height: 8),
            Text('Version: 1.0.0'),
            SizedBox(height: 8),
            Text('Developed with  for Ghana'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // Helper method to get appropriate navigation based on user role
  static Map<String, VoidCallback> getNavigationActions(
    BuildContext context, 
    UserModel user,
  ) {
    final baseActions = <String, VoidCallback>{
      'editProfile': () => navigateToEditProfile(context),
      'addresses': () => navigateToAddresses(context),
      'notifications': () => navigateToNotificationSettings(context),
      'privacy': () => navigateToPrivacySecurity(context),
      'help': () => navigateToHelpSupport(context),
      'about': () => navigateToAbout(context),
    };

    if (user.role == UserRole.admin) {
      return {
        ...baseActions,
        'dashboard': () => navigateToAdminDashboard(context),
        'products': () => navigateToProductManagement(context),
        'orders': () => navigateToOrderManagement(context),
        'users': () => navigateToUserManagement(context),
      };
    } else {
      return {
        ...baseActions,
        'paymentMethods': () => navigateToPaymentMethods(context),
        'orderHistory': () => navigateToOrderHistory(context),
        'wishlist': () => navigateToWishlist(context),
        'trackOrders': () => navigateToTrackOrders(context),
      };
    }
  }
}
