import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../services/firebase_service.dart';

class AdminStockService {
  final FirebaseService _firebase = FirebaseService();

  // Stock Management Operations
  
  /// Update stock quantity for a specific product
  Future<bool> updateProductStock(String productId, int newQuantity) async {
    try {
      await _firebase.products.doc(productId).update({
        'stockQuantity': newQuantity,
        'updatedAt': FieldValue.serverTimestamp(),
        'isAvailable': newQuantity > 0,
      });
      
      // Log stock update
      await _logStockTransaction(productId, 'manual_update', newQuantity);
      
      return true;
    } catch (e) {
      debugPrint('Error updating stock: $e');
      return false;
    }
  }

  /// Add stock to existing quantity
  Future<bool> addStock(String productId, int quantityToAdd, {String reason = 'restock'}) async {
    try {
      final doc = await _firebase.products.doc(productId).get();
      if (!doc.exists) return false;
      
      final data = doc.data() as Map<String, dynamic>?;
      final currentStock = (data?['stockQuantity'] ?? 0) as int;
      final newQuantity = currentStock + quantityToAdd;
      
      await _firebase.products.doc(productId).update({
        'stockQuantity': newQuantity,
        'updatedAt': FieldValue.serverTimestamp(),
        'isAvailable': true,
      });
      
      // Log stock addition
      await _logStockTransaction(productId, 'add_stock', quantityToAdd, reason: reason);
      
      return true;
    } catch (e) {
      debugPrint('Error adding stock: $e');
      return false;
    }
  }

  /// Remove stock from existing quantity
  Future<bool> removeStock(String productId, int quantityToRemove, {String reason = 'sale'}) async {
    try {
      final doc = await _firebase.products.doc(productId).get();
      if (!doc.exists) return false;
      
      final data = doc.data() as Map<String, dynamic>?;
      final currentStock = (data?['stockQuantity'] ?? 0) as int;
      final newQuantity = (currentStock - quantityToRemove).clamp(0, double.infinity).toInt();
      
      await _firebase.products.doc(productId).update({
        'stockQuantity': newQuantity,
        'updatedAt': FieldValue.serverTimestamp(),
        'isAvailable': newQuantity > 0,
      });
      
      // Log stock removal
      await _logStockTransaction(productId, 'remove_stock', -quantityToRemove, reason: reason);
      
      return true;
    } catch (e) {
      debugPrint('Error removing stock: $e');
      return false;
    }
  }

  /// Get products with low stock (below threshold)
  Future<List<ProductModel>> getLowStockProducts({int threshold = 10}) async {
    try {
      final snapshot = await _firebase.products
          .where('stockQuantity', isLessThanOrEqualTo: threshold)
          .where('isAvailable', isEqualTo: true)
          .get();
      
      return snapshot.docs
          .map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return ProductModel.fromMap(doc.id, data);
          })
          .toList();
    } catch (e) {
      debugPrint('Error getting low stock products: $e');
      return [];
    }
  }

  /// Get out of stock products
  Future<List<ProductModel>> getOutOfStockProducts() async {
    try {
      final snapshot = await _firebase.products
          .where('stockQuantity', isEqualTo: 0)
          .get();
      
      return snapshot.docs
          .map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return ProductModel.fromMap(doc.id, data);
          })
          .toList();
    } catch (e) {
      debugPrint('Error getting out of stock products: $e');
      return [];
    }
  }

  /// Get stock transactions history
  Future<List<Map<String, dynamic>>> getStockHistory(String productId, {int limit = 20}) async {
    try {
      final snapshot = await _firebase.firestore
          .collection('stock_transactions')
          .where('productId', isEqualTo: productId)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();
      
      return snapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data(),
      }).toList();
    } catch (e) {
      debugPrint('Error getting stock history: $e');
      return [];
    }
  }

  /// Bulk stock update for multiple products
  Future<bool> bulkUpdateStock(Map<String, int> productQuantities) async {
    try {
      final batch = _firebase.firestore.batch();
      
      for (final entry in productQuantities.entries) {
        final productRef = _firebase.products.doc(entry.key);
        batch.update(productRef, {
          'stockQuantity': entry.value,
          'updatedAt': FieldValue.serverTimestamp(),
          'isAvailable': entry.value > 0,
        });
        
        // Log each update
        await _logStockTransaction(entry.key, 'bulk_update', entry.value);
      }
      
      await batch.commit();
      return true;
    } catch (e) {
      debugPrint('Error in bulk stock update: $e');
      return false;
    }
  }

  /// Stock alert settings
  Future<bool> setStockAlert(String productId, int threshold) async {
    try {
      await _firebase.products.doc(productId).update({
        'stockAlert': threshold,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('Error setting stock alert: $e');
      return false;
    }
  }

  /// Generate stock report
  Future<Map<String, dynamic>> generateStockReport() async {
    try {
      final snapshot = await _firebase.products.get();
      
      int totalProducts = 0;
      int inStockProducts = 0;
      int lowStockProducts = 0;
      int outOfStockProducts = 0;
      double totalStockValue = 0.0;
      
      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final stockQuantity = (data['stockQuantity'] ?? 0) as int;
        final price = (data['price'] ?? 0.0) as double;
        
        totalProducts++;
        totalStockValue += stockQuantity * price;
        
        if (stockQuantity == 0) {
          outOfStockProducts++;
        } else if (stockQuantity <= 10) {
          lowStockProducts++;
        } else {
          inStockProducts++;
        }
      }
      
      return {
        'totalProducts': totalProducts,
        'inStockProducts': inStockProducts,
        'lowStockProducts': lowStockProducts,
        'outOfStockProducts': outOfStockProducts,
        'totalStockValue': totalStockValue,
        'generatedAt': DateTime.now(),
      };
    } catch (e) {
      debugPrint('Error generating stock report: $e');
      return {};
    }
  }

  // Private helper methods
  
  /// Log stock transactions for audit trail
  Future<void> _logStockTransaction(
    String productId, 
    String type, 
    int quantity, 
    {String? reason}
  ) async {
    try {
      await _firebase.firestore.collection('stock_transactions').add({
        'productId': productId,
        'type': type,
        'quantity': quantity,
        'reason': reason ?? 'No reason provided',
        'timestamp': FieldValue.serverTimestamp(),
        'adminId': 'admin_001', // Would be dynamic in real app
      });
    } catch (e) {
      debugPrint('Error logging stock transaction: $e');
    }
  }
}

// Stock transaction types for reference
class StockTransactionTypes {
  static const String manualUpdate = 'manual_update';
  static const String addStock = 'add_stock';
  static const String removeStock = 'remove_stock';
  static const String bulkUpdate = 'bulk_update';
  static const String automaticSale = 'automatic_sale';
  static const String restocking = 'restocking';
  static const String adjustment = 'adjustment';
}

// Stock status enumeration
enum StockStatus {
  inStock,
  lowStock,
  outOfStock,
  discontinued,
}

// Stock alert model
class StockAlert {
  final String productId;
  final String productName;
  final int currentStock;
  final int threshold;
  final StockStatus status;
  final DateTime createdAt;

  StockAlert({
    required this.productId,
    required this.productName,
    required this.currentStock,
    required this.threshold,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'currentStock': currentStock,
      'threshold': threshold,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory StockAlert.fromMap(Map<String, dynamic> map) {
    return StockAlert(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      currentStock: map['currentStock'] ?? 0,
      threshold: map['threshold'] ?? 0,
      status: StockStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => StockStatus.inStock,
      ),
      createdAt: DateTime.parse(map['createdAt']),
    );
  }
}
