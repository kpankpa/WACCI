import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/data_migration_service.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Run migration
  print('🚀 Starting WACCI Data Migration Test...');
  
  final migrationService = DataMigrationService();
  
  // Check existing data
  print('🔍 Checking existing data...');
  final productsExist = await migrationService.checkFirebaseProductsExist();
  final categoriesExist = await migrationService.checkFirebaseCategoriesExist();
  
  print('📦 Products exist: $productsExist');
  print('📂 Categories exist: $categoriesExist');
  
  if (!productsExist || !categoriesExist) {
    print('🔄 Running migration...');
    final success = await migrationService.runCompleteMigration();
    print('✅ Migration result: $success');
  } else {
    print('✅ Data already exists, no migration needed');
  }
  
  print('🎉 Migration test completed!');
}
