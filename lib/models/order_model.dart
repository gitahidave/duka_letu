import 'package:flutter/foundation.dart';

enum OrderStatus {
  pending,
  processing,
  completed,
  cancelled;

  static OrderStatus fromString(String? value) {
    final normalized = value?.trim().toLowerCase();
    return OrderStatus.values.firstWhere(
      (s) => s.name == normalized,
      orElse: () => OrderStatus.pending,
    );
  }

  String get label => '${name[0].toUpperCase()}${name.substring(1)}';
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
  });

  final String productId;
  final String name;
  final double price;
  final int quantity;

  double get subtotal {
    final safePrice = price.isFinite && price > 0 ? price : 0;
    final safeQty = quantity > 0 ? quantity : 0;
    return safePrice * safeQty;
  }

  OrderItem copyWith({
    String? productId,
    String? name,
    double? price,
    int? quantity,
  }) {
    return OrderItem(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
    );
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    final rawPrice = (map['price'] as num?)?.toDouble() ?? 0;
    final rawQty = (map['quantity'] as num?)?.toInt() ?? 0;

    return OrderItem(
      productId: (map['productId'] as String?)?.trim() ?? '',
      name: (map['name'] as String?)?.trim() ?? '',
      price: rawPrice.isFinite && rawPrice > 0 ? rawPrice : 0,
      quantity: rawQty > 0 ? rawQty : 0,
    );
  }

  Map<String, dynamic> toMap() => {
        'productId': productId.trim(),
        'name': name.trim(),
        'price': price.isFinite && price > 0 ? price : 0,
        'quantity': quantity > 0 ? quantity : 0,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderItem &&
          runtimeType == other.runtimeType &&
          productId == other.productId &&
          name == other.name &&
          price == other.price &&
          quantity == other.quantity;

  @override
  int get hashCode => Object.hash(productId, name, price, quantity);
}

class OrderModel {
  const OrderModel({
    this.id = '',
    required this.userId,
    required this.userEmail,
    required this.items,
    required this.total,
    this.status = OrderStatus.pending,
    this.createdAt,
  });

  final String id;
  final String userId;
  final String userEmail;
  final List<OrderItem> items;
  final double total;
  final OrderStatus status;
  final DateTime? createdAt;

  int get itemCount => items.fold(
        0,
        (sum, item) => sum + (item.quantity > 0 ? item.quantity : 0),
      );

  OrderModel copyWith({
    String? id,
    String? userId,
    String? userEmail,
    List<OrderItem>? items,
    double? total,
    OrderStatus? status,
    DateTime? createdAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
      items: items ?? this.items,
      total: total ?? this.total,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory OrderModel.fromMap(
    String id,
    Map<String, dynamic> map, {
    DateTime? createdAt,
  }) {
    final rawItems = map['items'] as List<dynamic>? ?? const [];
    final parsedItems = rawItems
        .whereType()
        .map((e) => OrderItem.fromMap(Map<String, dynamic>.from(e)))
        .toList();

    final rawTotal = (map['total'] as num?)?.toDouble() ?? 0;

    return OrderModel(
      id: id,
      userId: (map['userId'] as String?)?.trim() ?? '',
      userEmail: (map['userEmail'] as String?)?.trim() ?? '',
      items: parsedItems,
      total: rawTotal.isFinite && rawTotal > 0 ? rawTotal : 0,
      status: OrderStatus.fromString(map['status'] as String?),
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId.trim(),
        'userEmail': userEmail.trim(),
        'items': items.map((i) => i.toMap()).toList(),
        'total': total.isFinite && total > 0 ? total : 0,
        'status': status.name,
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          userEmail == other.userEmail &&
          listEquals(items, other.items) &&
          total == other.total &&
          status == other.status &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(
        id,
        userId,
        userEmail,
        Object.hashAll(items),
        total,
        status,
        createdAt,
      );
}