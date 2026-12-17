import 'package:flutter_test/flutter_test.dart';
import 'package:duka_letu/models/cart_item.dart';
import 'package:duka_letu/models/order_model.dart';
import 'package:duka_letu/models/product.dart';

void main() {
  test('cart subtotal uses a valid unit price', () {
    const product = Product(
      name: 'Milk',
      description: 'Fresh milk',
      category: 'Dairy',
      price: 150,
      stock: 10,
    );
    const item = CartItem(product: product, quantity: 3);

    expect(item.subtotal, 450);
  });

  test('order status parsing is safe', () {
    expect(OrderStatus.fromString('COMPLETED'), OrderStatus.completed);
    expect(OrderStatus.fromString('unknown'), OrderStatus.pending);
  });
}
