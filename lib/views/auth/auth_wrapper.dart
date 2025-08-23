import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../config/theme.dart';
import '../../config/admin_constants.dart';
import '../auth/login_screen.dart';
import '../home/main_screen.dart';
import '../admin/admin_main_screen.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    print('🔄 [AUTH_WRAPPER] Building AuthWrapper...');
    final authState = ref.watch(authNotifierProvider);
    
    return authState.when(
      data: (user) {
        if (user != null) {
          print('✅ [AUTH_WRAPPER] User is authenticated: ${user.email}');
          print('👤 [AUTH_WRAPPER] User ID: ${user.id}');
          print('👤 [AUTH_WRAPPER] User Role: ${user.role}');
          
          // Check if user is admin
          if (AdminConstants.isAdminEmail(user.email)) {
            print('🔑 [AUTH_WRAPPER] Admin user detected, navigating to AdminMainScreen');
            return const AdminMainScreen();
          } else {
            print('🏠 [AUTH_WRAPPER] Regular user, navigating to MainScreen');
            return const MainScreen();
          }
        } else {
          print('❌ [AUTH_WRAPPER] User is not authenticated');
          print('🔐 [AUTH_WRAPPER] Showing LoginScreen');
          return const LoginScreen();
        }
      },
      loading: () {
        print('⏳ [AUTH_WRAPPER] Authentication state loading...');
        return const Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryGreen),
                ),
                SizedBox(height: 16),
                Text(
                  'Loading...',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        );
      },
      error: (error, stack) {
        print('❌ [AUTH_WRAPPER] Authentication error: $error');
        print('📍 [AUTH_WRAPPER] Stack trace: $stack');
        
        final errorMessage = error.toString();
        
        // Handle user authentication errors
        if (errorMessage.contains('Authentication failed') ||
            errorMessage.contains('Invalid') ||
            errorMessage.contains('Wrong password') ||
            errorMessage.contains('User not found') ||
            errorMessage.contains('Email already in use') ||
            errorMessage.contains('Weak password') ||
            errorMessage.contains('permission-denied')) {
          
          String userMessage = 'Authentication failed.';
          if (errorMessage.contains('wrong-password')) {
            userMessage = 'Incorrect password. Please try again.';
          } else if (errorMessage.contains('user-not-found')) {
            userMessage = 'No account found with this email.';
          } else if (errorMessage.contains('invalid-email')) {
            userMessage = 'Invalid email address.';
          } else if (errorMessage.contains('email-already-in-use')) {
            userMessage = 'This email is already registered.';
          } else if (errorMessage.contains('weak-password')) {
            userMessage = 'Password is too weak. Please choose a stronger password.';
          }
          
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref.read(authNotifierProvider.notifier).clearError();
          });
          return LoginScreen(errorMessage: userMessage);
        }
        
        // Handle critical errors
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppTheme.errorColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Connection Error',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.errorColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Unable to connect to authentication service.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      ref.read(authNotifierProvider.notifier).clearError();
                      ref.invalidate(authNotifierProvider);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    ),
                    child: const Text('Retry Connection'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
