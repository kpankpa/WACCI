import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import '../models/cart_model.dart';
import '../models/product_model.dart';
import '../config/constants.dart';

// Cart notifier for managing cart state
class CartNotifier extends StateNotifier<Cart> {
  CartNotifier() : super(Cart()) {
    _loadCart();
  }

  // Load cart from local storage
  Future<void> _loadCart() async {
    print('🛒 [CART_PROVIDER] Loading cart from local storage...');
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = prefs.getString(AppConstants.cartKey);
      
      if (cartJson != null) {
        print('🛒 [CART_PROVIDER] Found existing cart data, parsing...');
        final cartData = jsonDecode(cartJson);
        state = Cart.fromMap(cartData);
        print('🛒 [CART_PROVIDER] Cart loaded successfully: ${state.items.length} items');
      } else {
        print('🛒 [CART_PROVIDER] No existing cart found, starting with empty cart');
      }
    } catch (e) {
      print('❌ [CART_PROVIDER] Error loading cart: $e');
      // If loading fails, start with empty cart
      state = Cart();
    }
  }

  // Save cart to local storage
  Future<void> _saveCart() async {
    print('💾 [CART_PROVIDER] Saving cart to local storage...');
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = jsonEncode(state.toMap());
      await prefs.setString(AppConstants.cartKey, cartJson);
      print('💾 [CART_PROVIDER] Cart saved successfully');
    } catch (e) {
      print('❌ [CART_PROVIDER] Error saving cart: $e');
      // Handle save error silently
    }
  }

  // Add item to cart
  Future<void> addItem(ProductModel product, {int quantity = 1}) async {
    print('➕ [CART_PROVIDER] Adding item to cart: ${product.name} (qty: $quantity)');
    if (quantity <= 0) {
      print('❌ [CART_PROVIDER] Invalid quantity: $quantity');
      return;
    }
    
    final existingItemIndex = state.items.indexWhere(
      (item) => item.product.id == product.id,
    );

    List<CartItem> updatedItems = List.from(state.items);

    if (existingItemIndex >= 0) {
      print('🔄 [CART_PROVIDER] Item already exists, updating quantity...');
      // Update existing item quantity
      final existingItem = updatedItems[existingItemIndex];
      final newQuantity = existingItem.quantity + quantity;
      print('🔄 [CART_PROVIDER] Current qty: ${existingItem.quantity}, New qty: $newQuantity');
      
      // Check if new quantity exceeds stock
      if (newQuantity > product.stockQuantity) {
        print('❌ [CART_PROVIDER] Stock limit exceeded! Stock: ${product.stockQuantity}, Requested: $newQuantity');
        throw CartException('Cannot add more items. Only ${product.stockQuantity} in stock.');
      }
      
      updatedItems[existingItemIndex] = existingItem.copyWith(quantity: newQuantity);
      print('✅ [CART_PROVIDER] Updated existing item quantity to $newQuantity');
    } else {
      print('🆕 [CART_PROVIDER] Adding new item to cart...');
      // Add new item
      if (quantity > product.stockQuantity) {
        print('❌ [CART_PROVIDER] Stock limit exceeded! Stock: ${product.stockQuantity}, Requested: $quantity');
        throw CartException('Cannot add $quantity items. Only ${product.stockQuantity} in stock.');
      }
      
      final cartItem = CartItem(
        id: const Uuid().v4(),
        product: product,
        quantity: quantity,
        addedAt: DateTime.now(),
      );
      updatedItems.add(cartItem);
      print('✅ [CART_PROVIDER] Added new item: ${cartItem.id}');
    }

    state = Cart(items: updatedItems);
    print('🛒 [CART_PROVIDER] Cart updated: ${state.items.length} items, Total: \$${state.total.toStringAsFixed(2)}');
    await _saveCart();
  }

  // Remove item from cart
  Future<void> removeItem(String productId) async {
    final updatedItems = state.items.where(
      (item) => item.product.id != productId,
    ).toList();

    state = Cart(items: updatedItems);
    await _saveCart();
  }

  // Update item quantity
  Future<void> updateQuantity(String productId, int quantity) async {
    if (quantity <= 0) {
      await removeItem(productId);
      return;
    }

    final updatedItems = state.items.map((item) {
      if (item.product.id == productId) {
        // Check if new quantity exceeds stock
        if (quantity > item.product.stockQuantity) {
          throw CartException('Cannot update quantity. Only ${item.product.stockQuantity} in stock.');
        }
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();

    state = Cart(items: updatedItems);
    await _saveCart();
  }

  // Increment item quantity
  Future<void> incrementQuantity(String productId) async {
    final item = state.findItem(productId);
    if (item != null) {
      await updateQuantity(productId, item.quantity + 1);
    }
  }

  // Decrement item quantity
  Future<void> decrementQuantity(String productId) async {
    final item = state.findItem(productId);
    if (item != null) {
      if (item.quantity > 1) {
        await updateQuantity(productId, item.quantity - 1);
      } else {
        await removeItem(productId);
      }
    }
  }

  // Clear entire cart
  Future<void> clearCart() async {
    state = Cart();
    await _saveCart();
  }

  // Get item quantity for a specific product
  int getItemQuantity(String productId) {
    return state.getProductQuantity(productId);
  }

  // Check if product is in cart
  bool containsProduct(String productId) {
    return state.containsProduct(productId);
  }

  // Validate cart items against current product data
  Future<List<String>> validateCart(List<ProductModel> currentProducts) async {
    List<String> issues = [];
    List<CartItem> validItems = [];

    for (final cartItem in state.items) {
      final currentProduct = currentProducts.firstWhere(
        (p) => p.id == cartItem.product.id,
        orElse: () => cartItem.product, // Fallback to cart product if not found
      );

      // Check if product is still available
      if (!currentProduct.isAvailable) {
        issues.add('${cartItem.product.name} is no longer available');
        continue;
      }

      // Check if product is in stock
      if (currentProduct.stockQuantity == 0) {
        issues.add('${cartItem.product.name} is out of stock');
        continue;
      }

      // Check if cart quantity exceeds available stock
      if (cartItem.quantity > currentProduct.stockQuantity) {
        issues.add('${cartItem.product.name}: Only ${currentProduct.stockQuantity} available (you have ${cartItem.quantity} in cart)');
        // Update to maximum available quantity
        validItems.add(cartItem.copyWith(
          quantity: currentProduct.stockQuantity,
          product: currentProduct,
        ));
      } else {
        // Update product data in cart item
        validItems.add(cartItem.copyWith(product: currentProduct));
      }
    }

    // Update cart with validated items
    if (validItems.length != state.items.length || issues.isNotEmpty) {
      state = Cart(items: validItems);
      await _saveCart();
    }

    return issues;
  }
}

// Cart provider
final cartProvider = StateNotifierProvider<CartNotifier, Cart>((ref) {
  return CartNotifier();
});

// Helper providers
final cartItemCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.totalItems;
});

final cartSubtotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.subtotal;
});

final cartTotalProvider = Provider<double>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.total;
});

final cartIsEmptyProvider = Provider<bool>((ref) {
  final cart = ref.watch(cartProvider);
  return cart.isEmpty;
});

// Provider to check if a specific product is in cart
final productInCartProvider = Provider.family<bool, String>((ref, productId) {
  final cart = ref.watch(cartProvider);
  return cart.containsProduct(productId);
});

// Provider to get quantity of a specific product in cart
final productQuantityInCartProvider = Provider.family<int, String>((ref, productId) {
  final cart = ref.watch(cartProvider);
  return cart.getProductQuantity(productId);
});

class CartException implements Exception {
  final String message;
  CartException(this.message);

  @override
  String toString() => message;
}
