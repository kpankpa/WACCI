import 'package:cloud_firestore/cloud_firestore.dart';
import 'product_model.dart';
import 'user_model.dart';

class OrderModel {
  final String id;
  final String userId;
  final List<OrderItem> items;
  final double subtotal;
  final double deliveryFee;
  final double tax;
  final double total;
  final OrderStatus status;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final Address deliveryAddress;
  final String? deliveryInstructions;
  final DeliveryOption deliveryOption;
  final DateTime? estimatedDeliveryDate;
  final DateTime? actualDeliveryDate;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? notes;
  final String? trackingNumber;
  final List<OrderStatusUpdate> statusHistory;

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.tax,
    required this.total,
    required this.status,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.deliveryAddress,
    this.deliveryInstructions,
    required this.deliveryOption,
    this.estimatedDeliveryDate,
    this.actualDeliveryDate,
    required this.createdAt,
    this.updatedAt,
    this.notes,
    this.trackingNumber,
    this.statusHistory = const [],
  });

  int get totalItems => items.fold(0, (total, item) => total + item.quantity);
  
  String get orderNumber => 'WAC${id.substring(0, 8).toUpperCase()}';
  
  String get statusDisplayText {
    switch (status) {
      case OrderStatus.pending:
        return 'Order Placed';
      case OrderStatus.confirmed:
        return 'Order Confirmed';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
      case OrderStatus.refunded:
        return 'Refunded';
    }
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      items: (map['items'] as List<dynamic>)
          .map((item) => OrderItem.fromMap(item))
          .toList(),
      subtotal: (map['subtotal'] ?? 0.0).toDouble(),
      deliveryFee: (map['deliveryFee'] ?? 0.0).toDouble(),
      tax: (map['tax'] ?? 0.0).toDouble(),
      total: (map['total'] ?? 0.0).toDouble(),
      status: OrderStatus.values.firstWhere(
        (status) => status.toString() == 'OrderStatus.${map['status']}',
        orElse: () => OrderStatus.pending,
      ),
      paymentMethod: PaymentMethod.values.firstWhere(
        (method) => method.toString() == 'PaymentMethod.${map['paymentMethod']}',
        orElse: () => PaymentMethod.mobileMoney,
      ),
      paymentStatus: PaymentStatus.values.firstWhere(
        (status) => status.toString() == 'PaymentStatus.${map['paymentStatus']}',
        orElse: () => PaymentStatus.pending,
      ),
      deliveryAddress: Address.fromMap(map['deliveryAddress']),
      deliveryInstructions: map['deliveryInstructions'],
      deliveryOption: DeliveryOption.values.firstWhere(
        (option) => option.toString() == 'DeliveryOption.${map['deliveryOption']}',
        orElse: () => DeliveryOption.standard,
      ),
      estimatedDeliveryDate: map['estimatedDeliveryDate'] != null
          ? (map['estimatedDeliveryDate'] as Timestamp).toDate()
          : null,
      actualDeliveryDate: map['actualDeliveryDate'] != null
          ? (map['actualDeliveryDate'] as Timestamp).toDate()
          : null,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
      notes: map['notes'],
      trackingNumber: map['trackingNumber'],
      statusHistory: (map['statusHistory'] as List<dynamic>?)
          ?.map((status) => OrderStatusUpdate.fromMap(status))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'tax': tax,
      'total': total,
      'status': status.toString().split('.').last,
      'paymentMethod': paymentMethod.toString().split('.').last,
      'paymentStatus': paymentStatus.toString().split('.').last,
      'deliveryAddress': deliveryAddress.toMap(),
      'deliveryInstructions': deliveryInstructions,
      'deliveryOption': deliveryOption.toString().split('.').last,
      'estimatedDeliveryDate': estimatedDeliveryDate != null
          ? Timestamp.fromDate(estimatedDeliveryDate!)
          : null,
      'actualDeliveryDate': actualDeliveryDate != null
          ? Timestamp.fromDate(actualDeliveryDate!)
          : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'notes': notes,
      'trackingNumber': trackingNumber,
      'statusHistory': statusHistory.map((status) => status.toMap()).toList(),
    };
  }
}

class OrderItem {
  final String productId;
  final String productName;
  final String productImage;
  final double unitPrice;
  final int quantity;
  final String unit;
  final double totalPrice;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.unitPrice,
    required this.quantity,
    required this.unit,
    required this.totalPrice,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      productImage: map['productImage'] ?? '',
      unitPrice: (map['unitPrice'] ?? 0.0).toDouble(),
      quantity: map['quantity'] ?? 0,
      unit: map['unit'] ?? 'kg',
      totalPrice: (map['totalPrice'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'productImage': productImage,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'unit': unit,
      'totalPrice': totalPrice,
    };
  }

  factory OrderItem.fromProduct(ProductModel product, int quantity) {
    return OrderItem(
      productId: product.id,
      productName: product.name,
      productImage: product.imageUrls.isNotEmpty ? product.imageUrls.first : '',
      unitPrice: product.price,
      quantity: quantity,
      unit: product.unit,
      totalPrice: product.price * quantity,
    );
  }
}

class OrderStatusUpdate {
  final OrderStatus status;
  final DateTime timestamp;
  final String? notes;
  final String? updatedBy;

  OrderStatusUpdate({
    required this.status,
    required this.timestamp,
    this.notes,
    this.updatedBy,
  });

  factory OrderStatusUpdate.fromMap(Map<String, dynamic> map) {
    return OrderStatusUpdate(
      status: OrderStatus.values.firstWhere(
        (status) => status.toString() == 'OrderStatus.${map['status']}',
        orElse: () => OrderStatus.pending,
      ),
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      notes: map['notes'],
      updatedBy: map['updatedBy'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'status': status.toString().split('.').last,
      'timestamp': Timestamp.fromDate(timestamp),
      'notes': notes,
      'updatedBy': updatedBy,
    };
  }
}

enum OrderStatus {
  pending,
  confirmed,
  processing,
  shipped,
  outForDelivery,
  delivered,
  cancelled,
  refunded,
}

extension OrderStatusExtension on OrderStatus {
  String get displayName {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending Confirmation';
      case OrderStatus.confirmed:
        return 'Order Confirmed';
      case OrderStatus.processing:
        return 'Processing Order';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
      case OrderStatus.refunded:
        return 'Refunded';
    }
  }

  String get description {
    switch (this) {
      case OrderStatus.pending:
        return 'Your order is awaiting confirmation';
      case OrderStatus.confirmed:
        return 'Your order has been confirmed and is being prepared';
      case OrderStatus.processing:
        return 'Your order is being processed';
      case OrderStatus.shipped:
        return 'Your order has been shipped and is on its way';
      case OrderStatus.outForDelivery:
        return 'Your order is out for delivery';
      case OrderStatus.delivered:
        return 'Your order has been successfully delivered';
      case OrderStatus.cancelled:
        return 'Your order has been cancelled';
      case OrderStatus.refunded:
        return 'Your order has been refunded';
    }
  }

  List<OrderStatus> get nextValidStatuses {
    switch (this) {
      case OrderStatus.pending:
        return [OrderStatus.confirmed, OrderStatus.cancelled];
      case OrderStatus.confirmed:
        return [OrderStatus.processing, OrderStatus.cancelled];
      case OrderStatus.processing:
        return [OrderStatus.shipped, OrderStatus.cancelled];
      case OrderStatus.shipped:
        return [OrderStatus.outForDelivery];
      case OrderStatus.outForDelivery:
        return [OrderStatus.delivered];
      case OrderStatus.delivered:
        return [OrderStatus.refunded];
      case OrderStatus.cancelled:
        return [OrderStatus.refunded];
      case OrderStatus.refunded:
        return [];
    }
  }

  int get progressValue {
    switch (this) {
      case OrderStatus.pending:
        return 1;
      case OrderStatus.confirmed:
        return 2;
      case OrderStatus.processing:
        return 3;
      case OrderStatus.shipped:
        return 4;
      case OrderStatus.outForDelivery:
        return 5;
      case OrderStatus.delivered:
        return 6;
      case OrderStatus.cancelled:
      case OrderStatus.refunded:
        return 0;
    }
  }
}

enum PaymentMethod {
  mobileMoney,
  creditCard,
  bankTransfer,
  cashOnDelivery,
}

enum PaymentStatus {
  pending,
  paid,
  failed,
  refunded,
}

enum DeliveryOption {
  standard,
  express,
  sameDay,
}
