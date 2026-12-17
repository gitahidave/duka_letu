import 'package:duka_letu/models/product.dart';

class CartItem {
  const CartItem({
    required this.product,
    this.quantity = 1,
  });

  final Product product;
  final int quantity;

  int get safeQuantity => quantity < 1 ? 1 : quantity;

  double get subtotal {
    final unitPrice = product.price.isFinite && product.price > 0 ? product.price : 0;
    return unitPrice * safeQuantity;
  }

  CartItem copyWith({
    Product? product,
    int? quantity,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItem &&
          runtimeType == other.runtimeType &&
          product == other.product &&
          quantity == other.quantity;

  @override
  int get hashCode => Object.hash(product, quantity);
}