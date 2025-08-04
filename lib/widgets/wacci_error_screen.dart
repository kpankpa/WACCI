import 'package:flutter/material.dart';
import 'package:iconly/iconly.dart';
import '../config/theme.dart';
import 'app_logo.dart';
import 'custom_button.dart';

class WacciErrorScreen extends StatelessWidget {
  final String title;
  final String message;
  final IconData? icon;
  final String? buttonText;
  final VoidCallback? onButtonPressed;
  final bool showLogo;

  const WacciErrorScreen({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.buttonText,
    this.onButtonPressed,
    this.showLogo = true,
  });

  // Predefined error screens for common scenarios
  const WacciErrorScreen.noInternet({
    super.key,
    this.onButtonPressed,
  }) : title = 'No Internet Connection',
       message = 'Please check your connection and try again',
       icon = IconlyBold.info_circle,
       buttonText = 'Retry',
       showLogo = true;

  const WacciErrorScreen.serverError({
    super.key,
    this.onButtonPressed,
  }) : title = 'Server Error',
       message = 'Something went wrong. Please try again later.',
       icon = IconlyBold.danger,
       buttonText = 'Retry',
       showLogo = true;

  const WacciErrorScreen.notFound({
    super.key,
    this.onButtonPressed,
  }) : title = 'Not Found',
       message = 'The page or resource you\'re looking for doesn\'t exist.',
       icon = IconlyBold.search,
       buttonText = 'Go Back',
       showLogo = true;

  const WacciErrorScreen.maintenance({
    super.key,
  }) : title = 'Under Maintenance',
       message = 'WACCI is currently under maintenance. We\'ll be back soon!',
       icon = IconlyBold.setting,
       buttonText = null,
       onButtonPressed = null,
       showLogo = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (showLogo) ...[
                const AppLogo(size: 64, showText: false),
                const SizedBox(height: 32),
              ],
              
              // Error Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.borderColor,
                    width: 2,
                  ),
                ),
                child: Icon(
                  icon ?? IconlyBold.info_circle,
                  size: 64,
                  color: AppTheme.textSecondary,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Title
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 16),
              
              // Message
              Text(
                message,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 32),
              
              // Action Button
              if (buttonText != null && onButtonPressed != null)
                CustomButton(
                  text: buttonText!,
                  onPressed: onButtonPressed,
                  width: 200,
                ),
              
              const SizedBox(height: 24),
              
              // WACCI Branding
              if (showLogo) ...[
                Text(
                  'WACCI',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryGreen,
                    letterSpacing: 2.0,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Seeds & Grains Marketplace',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class WacciEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final String? buttonText;
  final VoidCallback? onButtonPressed;
  final Widget? customAction;

  const WacciEmptyState({
    super.key,
    required this.title,
    required this.message,
    required this.icon,
    this.buttonText,
    this.onButtonPressed,
    this.customAction,
  });

  // Predefined empty states
  const WacciEmptyState.noProducts({
    super.key,
    this.onButtonPressed,
  }) : title = 'No Products Found',
       message = 'We couldn\'t find any products matching your criteria.',
       icon = IconlyBold.bag,
       buttonText = 'Browse Categories',
       customAction = null;

  const WacciEmptyState.emptyCart({
    super.key,
    this.onButtonPressed,
  }) : title = 'Your Cart is Empty',
       message = 'Add some amazing products from WACCI to get started!',
       icon = IconlyBold.buy,
       buttonText = 'Start Shopping',
       customAction = null;

  const WacciEmptyState.noOrders({
    super.key,
    this.onButtonPressed,
  }) : title = 'No Orders Yet',
       message = 'Place your first order to see your order history here.',
       icon = IconlyBold.document,
       buttonText = 'Shop Now',
       customAction = null;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Subtle logo
            const AppLogo(size: 32, showText: false),
            const SizedBox(height: 32),
            
            // Main Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 40,
                color: AppTheme.primaryGreen,
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Title
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 12),
            
            // Message
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 32),
            
            // Action
            if (customAction != null)
              customAction!
            else if (buttonText != null && onButtonPressed != null)
              CustomButton(
                text: buttonText!,
                onPressed: onButtonPressed,
                width: 180,
              ),
          ],
        ),
      ),
    );
  }
}
