import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cart_model.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';
import '../services/order_service.dart';
import '../services/product_service.dart';
import 'order_providers.dart';
import 'product_providers.dart';

class CheckoutService {
  final OrderService _orderService;
  final ProductService _productService;
  
  CheckoutService(this._orderService, this._productService);

  Future<String> processCheckout({
    required String userId,
    required Cart cart,
    required Map<String, dynamic> shippingAddress,
    required String paymentMethod,
    String? notes,
  }) async {
    if (cart.isEmpty) {
      throw CheckoutException('Cart is empty');
    }

    // Validate cart items
    await _validateCartItems(cart);

    // Calculate totals
    final subtotal = cart.subtotal;
    final shipping = _calculateShipping(cart);
    final tax = _calculateTax(subtotal);
    final total = subtotal + shipping + tax;

    // Create order
    final order = OrderModel(
      id: '', // Will be set by Firestore
      userId: userId,
      items: cart.items.map((item) => OrderItem(
        productId: item.product.id,
        productName: item.product.name,
        productImage: item.product.imageUrls.isNotEmpty ? item.product.imageUrls.first : '',
        quantity: item.quantity,
        unitPrice: item.product.price,
        unit: item.product.unit,
        totalPrice: item.product.price * item.quantity,
      )).toList(),
      subtotal: subtotal,
      deliveryFee: shipping,
      tax: tax,
      total: total,
      status: OrderStatus.pending,
      paymentMethod: _parsePaymentMethod(paymentMethod),
      paymentStatus: PaymentStatus.pending,
      deliveryAddress: _parseAddress(shippingAddress),
      deliveryOption: DeliveryOption.standard,
      createdAt: DateTime.now(),
      notes: notes,
      statusHistory: [],
    );

    // Create order in Firebase
    final orderId = await _orderService.createOrder(
      items: order.items,
      deliveryAddress: order.deliveryAddress,
      paymentMethod: order.paymentMethod,
      deliveryOption: order.deliveryOption,
    );

    // Update product stock
    await _updateProductStock(cart);

    return orderId;
  }

  Future<void> _validateCartItems(Cart cart) async {
    for (final item in cart.items) {
      final product = await _productService.getProductById(item.product.id);
      
      if (!product.isAvailable) {
        throw Exception('Product ${item.product.name} is not available');
      }
      
      if (product.stockQuantity < item.quantity) {
        throw Exception(
          'Only ${product.stockQuantity} units of ${product.name} are available'
        );
      }
    }
  }

  Future<void> _updateProductStock(Cart cart) async {
    for (final item in cart.items) {
      final product = await _productService.getProductById(item.product.id);
      final newStock = product.stockQuantity - item.quantity;
      await _productService.updateStock(item.product.id, newStock);
    }
  }

  PaymentMethod _parsePaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'cash_on_delivery':
      case 'cod':
        return PaymentMethod.cashOnDelivery;
      case 'mobile_money':
      case 'momo':
        return PaymentMethod.mobileMoney;
      case 'bank_transfer':
        return PaymentMethod.bankTransfer;
      case 'credit_card':
        return PaymentMethod.creditCard;
      default:
        return PaymentMethod.cashOnDelivery;
    }
  }

  Address _parseAddress(Map<String, dynamic> addressData) {
    return Address(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: addressData['title'] ?? 'Default Address',
      street: addressData['street'] ?? addressData.toString(),
      city: addressData['city'] ?? 'Accra',
      region: addressData['region'] ?? 'Greater Accra',
      country: addressData['country'] ?? 'Ghana',
      postalCode: addressData['postalCode'],
    );
  }

  double _calculateShipping(Cart cart) {
    // Simple shipping calculation
    final subtotal = cart.subtotal;
    if (subtotal >= 100) return 0.0; // Free shipping over $100
    return 10.0; // Flat rate shipping
  }

  double _calculateTax(double subtotal) {
    // Simple tax calculation (8.5%)
    return subtotal * 0.085;
  }
}

// Checkout service provider
final checkoutServiceProvider = Provider<CheckoutService>((ref) {
  final orderService = ref.watch(orderServiceProvider);
  final productService = ref.watch(productServiceProvider);
  return CheckoutService(orderService, productService);
});

// Process checkout provider
final processCheckoutProvider = Provider<Future<String> Function({
  required String userId,
  required Cart cart,
  required Map<String, dynamic> shippingAddress,
  required String paymentMethod,
  String? notes,
})>((ref) {
  final checkoutService = ref.watch(checkoutServiceProvider);
  return ({
    required String userId,
    required Cart cart,
    required Map<String, dynamic> shippingAddress,
    required String paymentMethod,
    String? notes,
  }) => checkoutService.processCheckout(
    userId: userId,
    cart: cart,
    shippingAddress: shippingAddress,
    paymentMethod: paymentMethod,
    notes: notes,
  );
});

class CheckoutException implements Exception {
  final String message;
  CheckoutException(this.message);

  @override
  String toString() => message;
}
