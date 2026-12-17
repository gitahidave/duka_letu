import 'dart:async';

import 'package:duka_letu/core/app_exception.dart';
import 'package:duka_letu/models/product.dart';
import 'package:duka_letu/repositories/product_repository.dart';
import 'package:flutter/foundation.dart';

class ProductViewModel extends ChangeNotifier {
  ProductViewModel(this._repository);

  final ProductRepository _repository;

  StreamSubscription<List<Product>>? _subscription;
  List<Product> _products = const [];
  bool _loading = true;
  bool _busy = false;
  String? _errorMessage;
  String _query = '';
  bool _disposed = false;

  List<Product> get products => List.unmodifiable(_products);
  bool get loading => _loading;
  bool get busy => _busy;
  String? get errorMessage => _errorMessage;

  List<Product> get filteredProducts {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return products;
    return _products
        .where((p) =>
            p.name.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q))
        .toList();
  }

  int get lowStockCount => _products.where((p) => p.lowStock).length;

  /// Starts listening to Firestore. Called once per login session.
  void listen() {
    _subscription?.cancel();
    _loading = true;
    _errorMessage = null;
    _safeNotify();

    _subscription = _repository.watchProducts().listen(
      (items) {
        _products = items;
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

  void setQuery(String value) {
    final normalized = value.trim();
    if (_query == normalized) return;
    _query = normalized;
    _safeNotify();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _safeNotify();
  }

  /// Adds a product when it has no id yet, otherwise updates it.
  Future<bool> saveProduct(Product product) => _run(() => product.id.isEmpty
      ? _repository.addProduct(product)
      : _repository.updateProduct(product));

  Future<bool> deleteProduct(String id) =>
      _run(() => _repository.deleteProduct(id));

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