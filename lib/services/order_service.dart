import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';

class OrderService {
  final FirebaseService _firebase = FirebaseService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  CollectionReference get _orders => _firebase.orders;
  CollectionReference get _products => _firebase.products;

  // Create new order with full lifecycle support
  Future<String> createOrder({
    required List<OrderItem> items,
    required Address deliveryAddress,
    required PaymentMethod paymentMethod,
    required DeliveryOption deliveryOption,
    String? deliveryInstructions,
    String? notes,
  }) async {
    print('📦 [ORDER_SERVICE] Creating new order...');
    print('📦 [ORDER_SERVICE] Items count: ${items.length}');
    print('📦 [ORDER_SERVICE] Payment method: $paymentMethod');
    print('📦 [ORDER_SERVICE] Delivery option: $deliveryOption');
    
    try {
      final user = _auth.currentUser;
      if (user == null) {
        print('❌ [ORDER_SERVICE] User not authenticated');
        throw Exception('User not authenticated');
      }
      print('📦 [ORDER_SERVICE] User authenticated: ${user.uid}');

      // Calculate totals
      final subtotal = items.fold<double>(
        0.0, 
        (sum, item) => sum + item.totalPrice,
      );
      print('📦 [ORDER_SERVICE] Subtotal: \$${subtotal.toStringAsFixed(2)}');
      
      final deliveryFee = _calculateDeliveryFee(deliveryOption);
      print('📦 [ORDER_SERVICE] Delivery fee: \$${deliveryFee.toStringAsFixed(2)}');
      
      final tax = subtotal * 0.125; // 12.5% VAT in Ghana
      print('📦 [ORDER_SERVICE] Tax (12.5%): \$${tax.toStringAsFixed(2)}');
      
      final total = subtotal + deliveryFee + tax;
      print('📦 [ORDER_SERVICE] Total: \$${total.toStringAsFixed(2)}');

      // Generate tracking number
      final trackingNumber = _generateTrackingNumber();
      print('📦 [ORDER_SERVICE] Generated tracking number: $trackingNumber');

      // Create order
      final orderRef = _orders.doc();
      print('📦 [ORDER_SERVICE] Created order document: ${orderRef.id}');
      
      final order = OrderModel(
        id: orderRef.id,
        userId: user.uid,
        items: items,
        subtotal: subtotal,
        deliveryFee: deliveryFee,
        tax: tax,
        total: total,
        status: OrderStatus.pending,
        paymentMethod: paymentMethod,
        paymentStatus: PaymentStatus.pending,
        deliveryAddress: deliveryAddress,
        deliveryInstructions: deliveryInstructions,
        deliveryOption: deliveryOption,
        estimatedDeliveryDate: _calculateEstimatedDelivery(deliveryOption),
        createdAt: DateTime.now(),
        notes: notes,
        trackingNumber: trackingNumber,
        statusHistory: [
          OrderStatusUpdate(
            status: OrderStatus.pending,
            timestamp: DateTime.now(),
            notes: 'Order placed successfully',
            updatedBy: user.uid,
          ),
        ],
      );

      print('📦 [ORDER_SERVICE] Saving order to Firestore...');
      await orderRef.set(order.toMap());
      print('✅ [ORDER_SERVICE] Order saved successfully');

      // Update product stock
      print('📦 [ORDER_SERVICE] Updating product stock...');
      await _updateProductStock(items);
      print('✅ [ORDER_SERVICE] Product stock updated');

      print('🎉 [ORDER_SERVICE] Order creation completed: ${orderRef.id}');
      return orderRef.id;
    } catch (e) {
      print('❌ [ORDER_SERVICE] Order creation failed: $e');
      throw Exception('Failed to create order: $e');
    }
  }

  // Get orders by user
  Stream<List<OrderModel>> getUserOrders(String userId) {
    return _orders
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Get all orders (admin)
  Stream<List<OrderModel>> getAllOrders() {
    return _orders
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList());
  }

  // Get order by ID
  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      final doc = await _orders.doc(orderId).get();
      if (doc.exists) {
        return OrderModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get order: $e');
    }
  }

  // Update order status with validation and history
  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
    String? notes,
    String? updatedBy,
  }) async {
    try {
      final orderDoc = await _orders.doc(orderId).get();
      
      if (!orderDoc.exists) {
        throw Exception('Order not found');
      }

      final order = OrderModel.fromMap(orderDoc.data() as Map<String, dynamic>);
      
      // Validate status transition
      if (!order.status.nextValidStatuses.contains(newStatus)) {
        throw Exception('Invalid status transition from ${order.status.displayName} to ${newStatus.displayName}');
      }

      // Create status update
      final statusUpdate = OrderStatusUpdate(
        status: newStatus,
        timestamp: DateTime.now(),
        notes: notes,
        updatedBy: updatedBy ?? 'system',
      );

      // Update order
      final updatedStatusHistory = [...order.statusHistory, statusUpdate];
      
      final updateData = {
        'status': newStatus.toString().split('.').last,
        'updatedAt': FieldValue.serverTimestamp(),
        'statusHistory': updatedStatusHistory.map((h) => h.toMap()).toList(),
      };

      // Add delivery date if delivered
      if (newStatus == OrderStatus.delivered) {
        updateData['actualDeliveryDate'] = FieldValue.serverTimestamp();
      }

      await _orders.doc(orderId).update(updateData);
    } catch (e) {
      throw Exception('Failed to update order status: $e');
    }
  }

  // Cancel order with stock restoration
  Future<void> cancelOrder(String orderId, String reason) async {
    try {
      await updateOrderStatus(
        orderId: orderId,
        newStatus: OrderStatus.cancelled,
        notes: 'Order cancelled: $reason',
      );

      // Restore product stock
      final order = await getOrderById(orderId);
      if (order != null) {
        await _restoreProductStock(order.items);
      }
    } catch (e) {
      throw Exception('Failed to cancel order: $e');
    }
  }

  // Get order analytics for admin dashboard
  Future<OrderAnalytics> getOrderAnalytics() async {
    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final thisMonth = DateTime(now.year, now.month, 1);
      
      final ordersQuery = await _orders.get();
      final orders = ordersQuery.docs
          .map((doc) => OrderModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      final totalOrders = orders.length;
      final totalRevenue = orders
          .where((o) => o.paymentStatus == PaymentStatus.paid)
          .fold<double>(0.0, (sum, order) => sum + order.total);

      final todayOrders = orders
          .where((o) => o.createdAt.isAfter(today))
          .length;

      final monthlyRevenue = orders
          .where((o) => o.createdAt.isAfter(thisMonth) && 
                      o.paymentStatus == PaymentStatus.paid)
          .fold<double>(0.0, (sum, order) => sum + order.total);

      final pendingOrders = orders
          .where((o) => o.status == OrderStatus.pending)
          .length;

      final processingOrders = orders
          .where((o) => o.status == OrderStatus.processing)
          .length;

      final shippedOrders = orders
          .where((o) => o.status == OrderStatus.shipped)
          .length;

      final deliveredOrders = orders
          .where((o) => o.status == OrderStatus.delivered)
          .length;

      return OrderAnalytics(
        totalOrders: totalOrders,
        totalRevenue: totalRevenue,
        todayOrders: todayOrders,
        monthlyRevenue: monthlyRevenue,
        pendingOrders: pendingOrders,
        processingOrders: processingOrders,
        shippedOrders: shippedOrders,
        deliveredOrders: deliveredOrders,
      );
    } catch (e) {
      throw Exception('Failed to get order analytics: $e');
    }
  }

  // Private helper methods
  double _calculateDeliveryFee(DeliveryOption option) {
    switch (option) {
      case DeliveryOption.standard:
        return 15.0;
      case DeliveryOption.express:
        return 25.0;
      case DeliveryOption.sameDay:
        return 40.0;
    }
  }

  DateTime _calculateEstimatedDelivery(DeliveryOption option) {
    final now = DateTime.now();
    switch (option) {
      case DeliveryOption.standard:
        return now.add(const Duration(days: 3));
      case DeliveryOption.express:
        return now.add(const Duration(days: 1));
      case DeliveryOption.sameDay:
        return now.add(const Duration(hours: 6));
    }
  }

  String _generateTrackingNumber() {
    final now = DateTime.now();
    final timestamp = now.millisecondsSinceEpoch.toString().substring(8);
    return 'WAC$timestamp';
  }

  Future<void> _updateProductStock(List<OrderItem> items) async {
    final batch = FirebaseFirestore.instance.batch();
    
    for (final item in items) {
      final productRef = _products.doc(item.productId);
      final productDoc = await productRef.get();
      
      if (productDoc.exists) {
        final data = productDoc.data() as Map<String, dynamic>;
        final currentStock = data['stockQuantity'] as int;
        final newStock = currentStock - item.quantity;
        
        batch.update(productRef, {'stockQuantity': newStock});
      }
    }
    
    await batch.commit();
  }

  Future<void> _restoreProductStock(List<OrderItem> items) async {
    final batch = FirebaseFirestore.instance.batch();
    
    for (final item in items) {
      final productRef = _products.doc(item.productId);
      final productDoc = await productRef.get();
      
      if (productDoc.exists) {
        final data = productDoc.data() as Map<String, dynamic>;
        final currentStock = data['stockQuantity'] as int;
        final newStock = currentStock + item.quantity;
        
        batch.update(productRef, {'stockQuantity': newStock});
      }
    }
    
    await batch.commit();
  }
}

class OrderAnalytics {
  final int totalOrders;
  final double totalRevenue;
  final int todayOrders;
  final double monthlyRevenue;
  final int pendingOrders;
  final int processingOrders;
  final int shippedOrders;
  final int deliveredOrders;

  OrderAnalytics({
    required this.totalOrders,
    required this.totalRevenue,
    required this.todayOrders,
    required this.monthlyRevenue,
    required this.pendingOrders,
    required this.processingOrders,
    required this.shippedOrders,
    required this.deliveredOrders,
  });
}
