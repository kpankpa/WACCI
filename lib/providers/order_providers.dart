import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/order_model.dart';
import '../services/order_service.dart';

// Order service provider
final orderServiceProvider = Provider<OrderService>((ref) {
  return OrderService();
});

// User orders provider
final userOrdersProvider = StreamProvider.family<List<OrderModel>, String>((ref, userId) {
  final orderService = ref.watch(orderServiceProvider);
  return orderService.getUserOrders(userId);
});

// All orders provider (admin)
final allOrdersProvider = StreamProvider<List<OrderModel>>((ref) {
  final orderService = ref.watch(orderServiceProvider);
  return orderService.getAllOrders();
});

// Create order provider
final createOrderProvider = Provider<Future<String> Function(OrderModel)>((ref) {
  final orderService = ref.watch(orderServiceProvider);
  return (order) => orderService.createOrder(
    items: order.items,
    deliveryAddress: order.deliveryAddress,
    paymentMethod: order.paymentMethod,
    deliveryOption: order.deliveryOption,
  );
});

// Update order status provider
final updateOrderStatusProvider = Provider<Future<void> Function(String, OrderStatus)>((ref) {
  final orderService = ref.watch(orderServiceProvider);
  return (orderId, status) => orderService.updateOrderStatus(orderId: orderId, newStatus: status);
});
