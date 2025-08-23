import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../config/constants.dart';

class AdminUserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all users
  Future<List<UserModel>> getAllUsers() async {
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch users: $e');
    }
  }

  // Get users by role
  Future<List<UserModel>> getUsersByRole(UserRole role) async {
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .where('role', isEqualTo: role.toString().split('.').last)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch users by role: $e');
    }
  }

  // Get users stream for real-time updates
  Stream<List<UserModel>> getUsersStream() {
    return _firestore
        .collection(AppConstants.usersCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => UserModel.fromMap(doc.data())).toList());
  }

  // Search users
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      // Since Firestore doesn't support case-insensitive search,
      // we'll get all users and filter client-side for now
      final allUsers = await getAllUsers();
      
      final lowercaseQuery = query.toLowerCase();
      return allUsers.where((user) {
        return user.firstName.toLowerCase().contains(lowercaseQuery) ||
               user.lastName.toLowerCase().contains(lowercaseQuery) ||
               user.email.toLowerCase().contains(lowercaseQuery);
      }).toList();
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }

  // Update user role (admin only)
  Future<void> updateUserRole(String userId, UserRole newRole) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'role': newRole.toString().split('.').last,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update user role: $e');
    }
  }

  // Disable/Enable user
  Future<void> toggleUserStatus(String userId, bool isActive) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({
        'isActive': isActive,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update user status: $e');
    }
  }

  // Get user statistics
  Future<Map<String, int>> getUserStatistics() async {
    try {
      final allUsers = await getAllUsers();
      
      return {
        'total': allUsers.length,
        'customers': allUsers.where((u) => u.role == UserRole.customer).length,
        'admins': allUsers.where((u) => u.role == UserRole.admin).length,
        'active': allUsers.where((u) => u.isActive ?? true).length,
        'inactive': allUsers.where((u) => !(u.isActive ?? true)).length,
      };
    } catch (e) {
      throw Exception('Failed to get user statistics: $e');
    }
  }

  // Get recent users (last 30 days)
  Future<List<UserModel>> getRecentUsers({int days = 30}) async {
    try {
      final cutoffDate = DateTime.now().subtract(Duration(days: days));
      
      final querySnapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .where('createdAt', isGreaterThanOrEqualTo: cutoffDate.toIso8601String())
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => UserModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch recent users: $e');
    }
  }

  // Delete user (admin only - use with caution)
  Future<void> deleteUser(String userId) async {
    try {
      // Note: This only deletes the user document from Firestore
      // Firebase Auth user deletion requires admin SDK or the user to be signed in
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }
}
