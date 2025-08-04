import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firebase_service.dart';

// Auth service provider
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// Firebase service provider
final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

// Current user stream provider
final authStateProvider = StreamProvider<User?>((ref) {
  final authService = ref.watch(authServiceProvider);
  return authService.authStateChanges;
});

// Current user model provider
final currentUserProvider = StreamProvider<UserModel?>((ref) async* {
  final authState = ref.watch(authStateProvider);
  
  yield* authState.when(
    data: (user) async* {
      if (user == null) {
        yield null;
      } else {
        final authService = ref.watch(authServiceProvider);
        try {
          final userModel = await authService.getCurrentUserModel();
          yield userModel;
        } catch (e) {
          yield null;
        }
      }
    },
    loading: () async* {
      yield null;
    },
    error: (error, stack) async* {
      yield null;
    },
  );
});

// Is admin provider
final isAdminProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user.when(
    data: (userModel) => userModel?.role == UserRole.admin,
    loading: () => false,
    error: (_, __) => false,
  );
});

// Is logged in provider
final isLoggedInProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) => user != null,
    loading: () => false,
    error: (_, __) => false,
  );
});

// Auth loading provider
final authLoadingProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.isLoading;
});

// Sign in method
final signInProvider = Provider<Future<UserModel?> Function(String, String)>((ref) {
  final authService = ref.watch(authServiceProvider);
  return (email, password) => authService.signInWithEmailAndPassword(
    email: email,
    password: password,
  );
});

// Sign up method
final signUpProvider = Provider<Future<UserModel?> Function(String, String, String, String)>((ref) {
  final authService = ref.watch(authServiceProvider);
  return (email, password, firstName, lastName) => authService.signUpWithEmailAndPassword(
    email: email,
    password: password,
    firstName: firstName,
    lastName: lastName,
  );
});

// Sign out method
final signOutProvider = Provider<Future<void> Function()>((ref) {
  final authService = ref.watch(authServiceProvider);
  return () => authService.signOut();
});

// Reset password method
final resetPasswordProvider = Provider<Future<void> Function(String)>((ref) {
  final authService = ref.watch(authServiceProvider);
  return (email) => authService.resetPassword(email);
});
