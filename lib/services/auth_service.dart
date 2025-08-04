import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../config/constants.dart';
import '../config/admin_constants.dart';
import 'firebase_service.dart';

class AuthService {
  final FirebaseService _firebase = FirebaseService();
  
  FirebaseAuth get _auth => _firebase.auth;
  CollectionReference get users => _firebase.users;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user model
  Future<UserModel?> getCurrentUserModel() async {
    final user = currentUser;
    if (user == null) return null;
    
    try {
      final doc = await _firebase.firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get();
      
      if (doc.exists) {
        return UserModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw AuthException('Failed to get user data: $e');
    }
  }

  // Sign up with email and password
  Future<UserModel> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phoneNumber,
  }) async {
    print('🔧 [AUTH_SERVICE] Starting sign up process...');
    print('📧 [AUTH_SERVICE] Email: $email');
    print('👤 [AUTH_SERVICE] Name: $firstName $lastName');
    
    try {
      print('⏳ [AUTH_SERVICE] Creating Firebase Auth user...');
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user!;
      print('✅ [AUTH_SERVICE] Firebase Auth user created: ${user.uid}');
      
      // Create user model
      final userModel = UserModel(
        id: user.uid,
        email: email,
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
        createdAt: DateTime.now(),
        isEmailVerified: user.emailVerified,
      );

      print('📝 [AUTH_SERVICE] Saving user to Firestore...');
      // Save to Firestore
      await _firebase.firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .set(userModel.toMap());
      
      print('✅ [AUTH_SERVICE] User saved to Firestore');
      
      print('📧 [AUTH_SERVICE] Sending email verification...');
      // Send email verification
      await user.sendEmailVerification();
      print('✅ [AUTH_SERVICE] Email verification sent');

      print('🎉 [AUTH_SERVICE] Sign up completed successfully');
      return userModel;
    } on FirebaseAuthException catch (e) {
      print('❌ [AUTH_SERVICE] Firebase Auth error: ${e.code} - ${e.message}');
      throw AuthException(_getAuthErrorMessage(e.code));
    } catch (e) {
      print('❌ [AUTH_SERVICE] General sign up error: $e');
      throw AuthException('Failed to create account: $e');
    }
  }

  // Sign in with email and password
  Future<UserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    print('🔧 [AUTH_SERVICE] Starting sign in process...');
    print('📧 [AUTH_SERVICE] Email: $email');
    
    // Check if this is admin login
    if (AdminConstants.validateAdminCredentials(email, password)) {
      print('🔑 [AUTH_SERVICE] Admin credentials detected');
      return await _handleAdminLogin(email, password);
    }
    
    try {
      print('⏳ [AUTH_SERVICE] Authenticating with Firebase...');
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user!;
      print('✅ [AUTH_SERVICE] Firebase Auth successful: ${user.uid}');
      print('📧 [AUTH_SERVICE] Email verified: ${user.emailVerified}');
      
      print('📝 [AUTH_SERVICE] Fetching user data from Firestore...');
      // Get user data from Firestore
      final doc = await _firebase.firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .get();

      if (!doc.exists) {
        print('❌ [AUTH_SERVICE] User document not found in Firestore');
        throw AuthException('User data not found');
      }

      print('✅ [AUTH_SERVICE] User data retrieved from Firestore');
      print('🎉 [AUTH_SERVICE] Sign in completed successfully');
      return UserModel.fromMap(doc.data()!);
    } on FirebaseAuthException catch (e) {
      print('❌ [AUTH_SERVICE] Firebase Auth error: ${e.code} - ${e.message}');
      throw AuthException(_getAuthErrorMessage(e.code));
    } catch (e) {
      print('❌ [AUTH_SERVICE] General sign in error: $e');
      throw AuthException('Failed to sign in: $e');
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw AuthException('Failed to sign out: $e');
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getAuthErrorMessage(e.code));
    } catch (e) {
      throw AuthException('Failed to send reset email: $e');
    }
  }

  // Update user profile
  Future<UserModel> updateUserProfile(UserModel userModel) async {
    try {
      final updatedUser = userModel.copyWith(updatedAt: DateTime.now());
      
      await _firebase.firestore
          .collection(AppConstants.usersCollection)
          .doc(userModel.id)
          .update(updatedUser.toMap());

      return updatedUser;
    } catch (e) {
      throw AuthException('Failed to update profile: $e');
    }
  }

  // Delete account
  Future<void> deleteAccount() async {
    try {
      final user = currentUser;
      if (user == null) throw AuthException('No user logged in');

      // Delete user data from Firestore
      await _firebase.firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .delete();

      // Delete user account
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_getAuthErrorMessage(e.code));
    } catch (e) {
      throw AuthException('Failed to delete account: $e');
    }
  }

  // Send email verification
  Future<void> sendEmailVerification() async {
    try {
      final user = currentUser;
      if (user == null) throw AuthException('No user logged in');
      
      await user.sendEmailVerification();
    } catch (e) {
      throw AuthException('Failed to send verification email: $e');
    }
  }

  // Reload user
  Future<void> reloadUser() async {
    try {
      await currentUser?.reload();
    } catch (e) {
      throw AuthException('Failed to reload user: $e');
    }
  }

  // Get auth error message
  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Operation not allowed.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'email-already-in-use':
        return 'Email is already registered.';
      case 'invalid-credential':
        return 'Invalid credentials provided.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }

  // Convert current user to admin (for development/testing)
  Future<void> makeCurrentUserAdmin() async {
    final user = currentUser;
    if (user == null) {
      throw AuthException('No user is currently logged in');
    }

    try {
      print('🔧 [AUTH_SERVICE] Converting user to admin...');
      print('👤 [AUTH_SERVICE] User ID: ${user.uid}');
      print('📧 [AUTH_SERVICE] Email: ${user.email}');

      await _firebase.firestore
          .collection(AppConstants.usersCollection)
          .doc(user.uid)
          .update({
        'role': 'admin',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      print('✅ [AUTH_SERVICE] User converted to admin successfully');
    } catch (e) {
      print('❌ [AUTH_SERVICE] Failed to convert user to admin: $e');
      throw AuthException('Failed to convert user to admin: $e');
    }
  }

  // Handle admin login with hardcoded credentials
  Future<UserModel> _handleAdminLogin(String email, String password) async {
    print('🔑 [AUTH_SERVICE] Processing admin login...');
    print('👤 [AUTH_SERVICE] Admin email: $email');
    
    try {
      // Create a virtual admin user model
      final adminUser = UserModel(
        id: 'admin_user_001',
        email: AdminConstants.adminEmail,
        firstName: AdminConstants.adminFirstName,
        lastName: AdminConstants.adminLastName,
        createdAt: DateTime.now(),
        isEmailVerified: true,
        role: UserRole.admin,
      );

      print('✅ [AUTH_SERVICE] Admin user model created');
      print('🔑 [AUTH_SERVICE] Admin role: ${adminUser.role}');
      print('🎉 [AUTH_SERVICE] Admin login completed successfully');
      
      return adminUser;
    } catch (e) {
      print('❌ [AUTH_SERVICE] Admin login failed: $e');
      throw AuthException('Admin login failed: $e');
    }
  }
}

class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}
