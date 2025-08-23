import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';

// Storage service provider
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

// Upload progress provider
final uploadProgressProvider = StateProvider<double>((ref) => 0.0);

// Upload status provider
final uploadStatusProvider = StateProvider<String>((ref) => '');
