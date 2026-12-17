import 'dart:async';

import 'package:duka_letu/core/app_exception.dart';
import 'package:duka_letu/models/app_user.dart';
import 'package:duka_letu/models/cart_item.dart';
import 'package:duka_letu/models/order_model.dart';
import 'package:duka_letu/repositories/order_repository.dart';
import 'package:flutter/foundation.dart';

class OrderViewModel extends ChangeNotifier {
  OrderViewModel(this._repository);

  final OrderRepository _repository;

  StreamSubscription<List<OrderModel>>? _subscription;
  List<OrderModel> _orders = const [];
  bool _loading = true;
  bool _busy = false;
  String? _errorMessage;
  bool _disposed = false;

  List<OrderModel> get orders => List.unmodifiable(_orders);
  bool get loading => _loading;
  bool get busy => _busy;
  String? get errorMessage => _errorMessage;

  int get pendingCount =>
      _orders.where((o) => o.status == OrderStatus.pending).length;

  double get revenue => _orders
      .where((o) => o.status == OrderStatus.completed)
      .fold(0.0, (sum, o) => sum + o.total);

  /// Role-based data: admins see every order, customers only their own.
  void listen(AppUser user) {
    _subscription?.cancel();
    _orders = const [];
    _loading = true;
    _errorMessage = null;
    _safeNotify();

    final stream = user.isAdmin
        ? _repository.watchAllOrders()
        : _repository.watchUserOrders(user.uid);

    _subscription = stream.listen(
      (items) {
        _orders = items;
        _loading = false;
        _errorMessage = null;
        _safeNotify();
      },
      onError: (Object error) {
        _loading = false;
        _errorMessage = friendlyError(error);
        _safeNotify();
      },
    );
  }

  Future<bool> placeOrder(AppUser user, List<CartItem> cartItems) async {
    if (cartItems.isEmpty) {
      _errorMessage = 'Your cart is empty';
      _safeNotify();
      return false;
    }

    final order = OrderModel(
      userId: user.uid,
      userEmail: user.email,
      items: cartItems
          .map(
            (c) => OrderItem(
              productId: c.product.id,
              name: c.product.name,
              price: c.product.price,
              quantity: c.quantity,
            ),
          )
          .toList(),
      total: cartItems.fold(0.0, (sum, c) => sum + c.subtotal),
    );
    return _run(() => _repository.placeOrder(order));
  }

  Future<bool> updateStatus(String orderId, OrderStatus status) =>
      _run(() => _repository.updateStatus(orderId, status));

  Future<bool> cancelOrder(String orderId) =>
      updateStatus(orderId, OrderStatus.cancelled);

  Future<bool> deleteOrder(String orderId) =>
      _run(() => _repository.deleteOrder(orderId));

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _safeNotify();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _busy = true;
    _errorMessage = null;
    _safeNotify();

    try {
      await action();
      return true;
    } on AppException catch (e) {
      _errorMessage = e.message;
      return false;
    } finally {
      _busy = false;
      _safeNotify();
    }
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}