import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

// Auth service provider
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// Current user stream provider
final authStateChangesProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

// Current user model provider
final currentUserModelProvider = FutureProvider<UserModel?>((ref) async {
  final authService = ref.watch(authServiceProvider);
  return await authService.getCurrentUserModel();
});

// Auth state notifier for managing authentication state
class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final Ref ref;

  AuthNotifier(this.ref) : super(const AsyncValue.loading()) {
    // Listen to auth state changes
    ref.listen(authStateChangesProvider, (previous, next) {
      next.when(
        data: (user) {
          if (user != null) {
            // User is signed in, get user model
            _getUserModel();
          } else {
            // User is signed out
            state = const AsyncValue.data(null);
          }
        },
        loading: () => state = const AsyncValue.loading(),
        error: (error, stack) => state = AsyncValue.error(error, stack),
      );
    });
  }

  Future<void> _getUserModel() async {
    try {
      final authService = ref.read(authServiceProvider);
      final userModel = await authService.getCurrentUserModel();
      state = AsyncValue.data(userModel);
    } catch (error, stack) {
      state = AsyncValue.error(error, stack);
    }
  }

  // Sign up
  Future<void> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phoneNumber,
  }) async {
    state = const AsyncValue.loading();
    try {
      final authService = ref.read(authServiceProvider);
      final userModel = await authService.signUpWithEmailAndPassword(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
      );
      state = AsyncValue.data(userModel);
    } catch (error, stack) {
      // Set error state but don't keep it forever
      state = AsyncValue.error(error, stack);
      
      // Auto-clear error after a short delay to prevent infinite loading
      Future.delayed(const Duration(milliseconds: 100), () {
        if (state.hasError) {
          state = const AsyncValue.data(null);
        }
      });
    }
  }

  // Sign in
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      final authService = ref.read(authServiceProvider);
      final userModel = await authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      state = AsyncValue.data(userModel);
    } catch (error, stack) {
      // Set error state but don't keep it forever
      state = AsyncValue.error(error, stack);
      
      // Auto-clear error after a short delay to prevent infinite loading
      Future.delayed(const Duration(milliseconds: 100), () {
        if (state.hasError) {
          state = const AsyncValue.data(null);
        }
      });
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      final authService = ref.read(authServiceProvider);
      await authService.signOut();
      state = const AsyncValue.data(null);
    } catch (error, stack) {
      state = AsyncValue.error(error, stack);
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      final authService = ref.read(authServiceProvider);
      await authService.resetPassword(email);
    } catch (error, stack) {
      state = AsyncValue.error(error, stack);
      rethrow;
    }
  }

  // Update user profile
  Future<void> updateProfile(UserModel userModel) async {
    try {
      final authService = ref.read(authServiceProvider);
      final updatedUser = await authService.updateUserProfile(userModel);
      state = AsyncValue.data(updatedUser);
    } catch (error, stack) {
      state = AsyncValue.error(error, stack);
    }
  }

  // Send email verification
  Future<void> sendEmailVerification() async {
    try {
      final authService = ref.read(authServiceProvider);
      await authService.sendEmailVerification();
    } catch (error, stack) {
      state = AsyncValue.error(error, stack);
      rethrow;
    }
  }

  // Reload user
  Future<void> reloadUser() async {
    try {
      final authService = ref.read(authServiceProvider);
      await authService.reloadUser();
      await _getUserModel();
    } catch (error, stack) {
      state = AsyncValue.error(error, stack);
    }
  }

  // Clear error state
  void clearError() {
    if (state.hasError) {
      state = const AsyncValue.data(null);
    }
  }

  // Delete account
  Future<void> deleteAccount() async {
    try {
      final authService = ref.read(authServiceProvider);
      await authService.deleteAccount();
      state = const AsyncValue.data(null);
    } catch (error, stack) {
      state = AsyncValue.error(error, stack);
    }
  }
}

// Auth notifier provider
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  return AuthNotifier(ref);
});

// Helper providers for easier access
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authNotifierProvider);
  return authState.when(
    data: (user) => user != null,
    loading: () => false,
    error: (_, __) => false,
  );
});

final currentUserProvider = Provider<UserModel?>((ref) {
  final authState = ref.watch(authNotifierProvider);
  return authState.when(
    data: (user) => user,
    loading: () => null,
    error: (_, __) => null,
  );
});
