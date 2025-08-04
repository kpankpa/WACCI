import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../config/theme.dart';
import '../../config/admin_constants.dart';
import 'login_screen.dart';
import '../home/main_screen.dart';
import '../admin/admin_main_screen.dart';

class AuthWrapper extends ConsumerWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    
    print('🔐 [AUTH_WRAPPER] Auth state changed: ${authState.runtimeType}');

    return authState.when(
      data: (user) {
        if (user != null) {
          print('✅ [AUTH_WRAPPER] User is authenticated: ${user.email}');
          print('👤 [AUTH_WRAPPER] User ID: ${user.id}');
          print('📧 [AUTH_WRAPPER] Email verified: ${user.isEmailVerified}');
          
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
          // User is not authenticated, show login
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
        
        // For authentication errors during login/signup, show the login screen with error
        // Only show the error screen for critical initialization errors
        final errorMessage = error.toString();
        
        // If it's a user authentication error (login/signup), redirect to login screen
        if (errorMessage.contains('Authentication failed') ||
            errorMessage.contains('Invalid') ||
            errorMessage.contains('Wrong password') ||
            errorMessage.contains('User not found') ||
            errorMessage.contains('Email already in use') ||
            errorMessage.contains('Weak password') ||
            errorMessage.contains('permission-denied')) {
          
          // Reset the auth state and show login screen
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref.read(authNotifierProvider.notifier).clearError();
          });
          
          return const LoginScreen();
        }
        
        // For critical system errors, show error screen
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
