import 'package:flutter/foundation.dart';
import '../services/data_migration_service.dart';
import '../data/wacci_product_data.dart';

/// Utility to migrate all hardcoded WACCI data to Firebase
/// Run this once to populate Firebase with the product data
class MigrateToFirebase {
  static final DataMigrationService _migrationService = DataMigrationService();

  /// Migrate all WACCI products to Firebase
  static Future<void> migrateAllData() async {
    try {
      debugPrint('🚀 [MIGRATION] Starting complete migration to Firebase...');
      
      // Migrate products
      debugPrint('📦 [MIGRATION] Migrating ${WACCIProductData.wacciProducts.length} products...');
      final success = await _migrationService.migrateWACCIProductsToFirebase();
      
      if (success) {
        debugPrint('✅ [MIGRATION] Products migration completed successfully!');
        
        // Migrate categories
        debugPrint('📂 [MIGRATION] Migrating ${WACCIProductData.wacciCategories.length} categories...');
        await _migrateCategoriesData();
        
        debugPrint('🎉 [MIGRATION] All data migration completed successfully!');
        debugPrint('💡 [MIGRATION] You can now remove the hardcoded data dependencies.');
      } else {
        debugPrint('❌ [MIGRATION] Products migration failed!');
      }
    } catch (e) {
      debugPrint('💥 [MIGRATION] Migration failed with error: $e');
      rethrow;
    }
  }

  /// Migrate category data (if needed)
  static Future<void> _migrateCategoriesData() async {
    try {
      // Categories are automatically created when products are added
      // But you can add specific category metadata here if needed
      debugPrint('✅ [MIGRATION] Categories will be auto-generated from products');
    } catch (e) {
      debugPrint('❌ [MIGRATION] Category migration failed: $e');
      rethrow;
    }
  }

  /// Check if migration is needed by counting products in Firebase
  static Future<bool> isMigrationNeeded() async {
    try {
      // This would check if Firebase already has products
      // For now, return true to allow manual migration
      return true;
    } catch (e) {
      debugPrint('❌ [MIGRATION] Error checking migration status: $e');
      return true;
    }
  }

  /// Utility to show migration status
  static void showMigrationInfo() {
    debugPrint('📊 [MIGRATION] Migration Info:');
    debugPrint('   📦 Products to migrate: ${WACCIProductData.wacciProducts.length}');
    debugPrint('   📂 Categories to migrate: ${WACCIProductData.wacciCategories.length}');
    debugPrint('   🔗 Run MigrateToFirebase.migrateAllData() to start migration');
  }
}
