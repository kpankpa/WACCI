import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/admin_user_service.dart';

// Admin user service provider
final adminUserServiceProvider = Provider<AdminUserService>((ref) {
  return AdminUserService();
});

// All users provider
final allUsersProvider = FutureProvider<List<UserModel>>((ref) async {
  final service = ref.watch(adminUserServiceProvider);
  return await service.getAllUsers();
});

// Users by role provider
final usersByRoleProvider = FutureProvider.family<List<UserModel>, UserRole>((ref, role) async {
  final service = ref.watch(adminUserServiceProvider);
  return await service.getUsersByRole(role);
});

// Users stream provider for real-time updates
final usersStreamProvider = StreamProvider<List<UserModel>>((ref) {
  final service = ref.watch(adminUserServiceProvider);
  return service.getUsersStream();
});

// User statistics provider
final userStatisticsProvider = FutureProvider<Map<String, int>>((ref) async {
  final service = ref.watch(adminUserServiceProvider);
  return await service.getUserStatistics();
});

// Recent users provider
final recentUsersProvider = FutureProvider.family<List<UserModel>, int>((ref, days) async {
  final service = ref.watch(adminUserServiceProvider);
  return await service.getRecentUsers(days: days);
});

// Search users provider
final searchUsersProvider = FutureProvider.family<List<UserModel>, String>((ref, query) async {
  if (query.isEmpty) return [];
  final service = ref.watch(adminUserServiceProvider);
  return await service.searchUsers(query);
});
