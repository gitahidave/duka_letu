import 'package:duka_letu/models/cart_item.dart';
import 'package:duka_letu/models/product.dart';
import 'package:flutter/foundation.dart';

class CartViewModel extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => List.unmodifiable(_items.values);
  bool get isEmpty => _items.isEmpty;
  int get count => _items.values.fold(0, (sum, item) => sum + item.quantity);
  double get total =>
      _items.values.fold(0.0, (sum, item) => sum + item.subtotal);

  int quantityOf(String productId) => _items[productId]?.quantity ?? 0;

  /// Returns false when the product id is empty or quantity would exceed stock.
  bool add(Product product) {
    if (product.id.isEmpty) return false;
    final existing = _items[product.id];
    final current = existing?.quantity ?? 0;
    if (current + 1 > product.stock) return false;

    _items[product.id] = existing == null
        ? CartItem(product: product, quantity: 1)
        : existing.copyWith(product: product, quantity: current + 1);
    notifyListeners();
    return true;
  }

  void decrease(String productId) {
    final item = _items[productId];
    if (item == null) return;

    if (item.quantity > 1) {
      _items[productId] = item.copyWith(quantity: item.quantity - 1);
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  void remove(String productId) {
    if (_items.remove(productId) == null) return;
    notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}