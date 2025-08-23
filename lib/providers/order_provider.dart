import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wacci/models/user_model.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';

// Order Service Provider
final orderServiceProvider = Provider<OrderService>((ref) {
  return OrderService();
});

// User Orders Provider
final userOrdersProvider = StreamProvider.family<List<OrderModel>, String>((ref, userId) {
  final orderService = ref.watch(orderServiceProvider);
  return orderService.getUserOrders(userId);
});

// All Orders Provider (Admin)
final allOrdersProvider = StreamProvider<List<OrderModel>>((ref) {
  final orderService = ref.watch(orderServiceProvider);
  return orderService.getAllOrders();
});

// Order by ID Provider
final orderByIdProvider = FutureProvider.family<OrderModel?, String>((ref, orderId) {
  final orderService = ref.watch(orderServiceProvider);
  return orderService.getOrderById(orderId);
});

// Order Analytics Provider
final orderAnalyticsProvider = FutureProvider<OrderAnalytics>((ref) {
  final orderService = ref.watch(orderServiceProvider);
  return orderService.getOrderAnalytics();
});

// Order State Notifier for managing order operations
class OrderNotifier extends StateNotifier<AsyncValue<void>> {
  OrderNotifier(this._orderService) : super(const AsyncValue.data(null));

  final OrderService _orderService;

  // Create new order
  Future<String> createOrder({
    required List<OrderItem> items,
    required Address deliveryAddress,
    required PaymentMethod paymentMethod,
    required DeliveryOption deliveryOption,
    String? deliveryInstructions,
    String? notes,
  }) async {
    state = const AsyncValue.loading();
    try {
      final orderId = await _orderService.createOrder(
        items: items,
        deliveryAddress: deliveryAddress,
        paymentMethod: paymentMethod,
        deliveryOption: deliveryOption,
        deliveryInstructions: deliveryInstructions,
        notes: notes,
      );
      state = const AsyncValue.data(null);
      return orderId;
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  // Update order status
  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
    String? notes,
    String? updatedBy,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _orderService.updateOrderStatus(
        orderId: orderId,
        newStatus: newStatus,
        notes: notes,
        updatedBy: updatedBy,
      );
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  // Cancel order
  Future<void> cancelOrder(String orderId, String reason) async {
    state = const AsyncValue.loading();
    try {
      await _orderService.cancelOrder(orderId, reason);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
}

// Order Notifier Provider
final orderNotifierProvider = StateNotifierProvider<OrderNotifier, AsyncValue<void>>((ref) {
  final orderService = ref.watch(orderServiceProvider);
  return OrderNotifier(orderService);
});

// Order Statistics Provider
final orderStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final orderService = ref.watch(orderServiceProvider);
  final analytics = await orderService.getOrderAnalytics();
  
  return {
    'totalOrders': analytics.totalOrders,
    'totalRevenue': analytics.totalRevenue,
    'todayOrders': analytics.todayOrders,
    'monthlyRevenue': analytics.monthlyRevenue,
    'pendingOrders': analytics.pendingOrders,
    'processingOrders': analytics.processingOrders,
    'shippedOrders': analytics.shippedOrders,
    'deliveredOrders': analytics.deliveredOrders,
    'avgOrderValue': analytics.totalOrders > 0 ? analytics.totalRevenue / analytics.totalOrders : 0.0,
  };
});

// Orders by Status Provider
final ordersByStatusProvider = FutureProvider.family<List<OrderModel>, OrderStatus>((ref, status) async {
  final orders = await ref.watch(allOrdersProvider.future);
  return orders.where((order) => order.status == status).toList();
});

// Recent Orders Provider (last 10)
final recentOrdersProvider = FutureProvider<List<OrderModel>>((ref) async {
  final orders = await ref.watch(allOrdersProvider.future);
  return orders.take(10).toList();
});

// Order Search Provider
final orderSearchProvider = StateProvider<String>((ref) => '');

// Filtered Orders Provider
final filteredOrdersProvider = FutureProvider<List<OrderModel>>((ref) async {
  final orders = await ref.watch(allOrdersProvider.future);
  final searchQuery = ref.watch(orderSearchProvider).toLowerCase();
  
  if (searchQuery.isEmpty) return orders;
  
  return orders.where((order) {
    return order.trackingNumber?.toLowerCase().contains(searchQuery) == true ||
           order.id.toLowerCase().contains(searchQuery) ||
           order.items.any((item) => item.productName.toLowerCase().contains(searchQuery));
  }).toList();
});
