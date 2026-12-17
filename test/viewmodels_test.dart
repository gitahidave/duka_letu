import 'dart:async';

import 'package:duka_letu/constants.dart';
import 'package:duka_letu/core/app_exception.dart';
import 'package:duka_letu/models/app_user.dart';
import 'package:duka_letu/models/cart_item.dart';
import 'package:duka_letu/models/order_model.dart';
import 'package:duka_letu/models/product.dart';
import 'package:duka_letu/repositories/auth_repository.dart';
import 'package:duka_letu/repositories/order_repository.dart';
import 'package:duka_letu/repositories/product_repository.dart';
import 'package:duka_letu/viewmodels/auth_viewmodel.dart';
import 'package:duka_letu/viewmodels/cart_viewmodel.dart';
import 'package:duka_letu/viewmodels/order_viewmodel.dart';
import 'package:duka_letu/viewmodels/product_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

// ---------------------------------------------------------------------------
// Fake / Mock Repositories
// ---------------------------------------------------------------------------

class FakeAuthRepository implements AuthRepository {
  AppUser? currentUserValue;
  AppException? errorToThrow;
  bool signOutCalled = false;
  String? lastSignInEmail;
  String? lastRegisteredName;

  @override
  Future<AppUser?> currentUser() async {
    if (errorToThrow != null) throw errorToThrow!;
    return currentUserValue;
  }

  @override
  Future<AppUser> signIn(String email, String password) async {
    if (errorToThrow != null) throw errorToThrow!;
    lastSignInEmail = email;
    return currentUserValue ??
        AppUser(
          uid: 'u1',
          name: 'Wanjiku',
          email: email,
          role: UserRole.customer,
        );
  }

  @override
  Future<AppUser> register(String name, String email, String password) async {
    if (errorToThrow != null) throw errorToThrow!;
    lastRegisteredName = name;
    return AppUser(
      uid: 'u2',
      name: name,
      email: email,
      role: UserRole.customer,
    );
  }

  @override
  Future<void> signOut() async {
    if (errorToThrow != null) throw errorToThrow!;
    signOutCalled = true;
    currentUserValue = null;
  }
}

class FakeProductRepository implements ProductRepository {
  final StreamController<List<Product>> controller =
      StreamController<List<Product>>.broadcast();
  final List<Product> added = [];
  final List<Product> updated = [];
  final List<String> deletedIds = [];
  AppException? actionError;

  @override
  Stream<List<Product>> watchProducts() => controller.stream;

  @override
  Future<void> addProduct(Product product) async {
    if (actionError != null) throw actionError!;
    added.add(product);
  }

  @override
  Future<void> updateProduct(Product product) async {
    if (actionError != null) throw actionError!;
    updated.add(product);
  }

  @override
  Future<void> deleteProduct(String id) async {
    if (actionError != null) throw actionError!;
    deletedIds.add(id);
  }

  void dispose() {
    controller.close();
  }
}

class FakeOrderRepository implements OrderRepository {
  final StreamController<List<OrderModel>> allOrdersController =
      StreamController<List<OrderModel>>.broadcast();
  final StreamController<List<OrderModel>> userOrdersController =
      StreamController<List<OrderModel>>.broadcast();

  bool watchedAll = false;
  String? watchedUserId;
  final List<OrderModel> placedOrders = [];
  final Map<String, OrderStatus> updatedStatuses = {};
  final List<String> deletedOrderIds = [];
  AppException? actionError;

  @override
  Stream<List<OrderModel>> watchAllOrders() {
    watchedAll = true;
    return allOrdersController.stream;
  }

  @override
  Stream<List<OrderModel>> watchUserOrders(String userId) {
    watchedUserId = userId;
    return userOrdersController.stream;
  }

  @override
  Future<void> placeOrder(OrderModel order) async {
    if (actionError != null) throw actionError!;
    placedOrders.add(order);
  }

  @override
  Future<void> updateStatus(String orderId, OrderStatus status) async {
    if (actionError != null) throw actionError!;
    updatedStatuses[orderId] = status;
  }

  @override
  Future<void> deleteOrder(String orderId) async {
    if (actionError != null) throw actionError!;
    deletedOrderIds.add(orderId);
  }

  void dispose() {
    allOrdersController.close();
    userOrdersController.close();
  }
}

// ---------------------------------------------------------------------------
// Test Data Helpers
// ---------------------------------------------------------------------------

Product _sampleProduct({
  String id = 'p1',
  String name = 'Ndengu (1kg)',
  String category = 'Grains',
  double price = 180,
  int stock = 10,
}) {
  return Product(
    id: id,
    name: name,
    description: 'Fresh local green grams',
    category: category,
    price: price,
    stock: stock,
    imageUrl: 'https://example.com/ndengu.jpg',
  );
}

const _customerUser = AppUser(
  uid: 'cust-1',
  name: 'Otieno',
  email: 'otieno@example.com',
  role: UserRole.customer,
);

const _adminUser = AppUser(
  uid: 'admin-1',
  name: 'Amina',
  email: 'amina@example.com',
  role: UserRole.admin,
);

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  group('AuthViewModel', () {
    late FakeAuthRepository repo;
    late AuthViewModel vm;

    setUp(() {
      repo = FakeAuthRepository();
      vm = AuthViewModel(repo);
    });

    tearDown(() => vm.dispose());

    test('init sets authenticated when currentUser exists', () async {
      repo.currentUserValue = _customerUser;

      await vm.init();

      expect(vm.status, AuthStatus.authenticated);
      expect(vm.user, _customerUser);
      expect(vm.isAdmin, isFalse);
      expect(vm.errorMessage, isNull);
    });

    test('init sets unauthenticated when currentUser is null', () async {
      repo.currentUserValue = null;

      await vm.init();

      expect(vm.status, AuthStatus.unauthenticated);
      expect(vm.user, isNull);
      expect(vm.isAdmin, isFalse);
    });

    test('signIn updates user and status on success', () async {
      repo.currentUserValue = _adminUser;

      final ok = await vm.signIn('amina@example.com', 'secret123');

      expect(ok, isTrue);
      expect(vm.status, AuthStatus.authenticated);
      expect(vm.user, _adminUser);
      expect(vm.isAdmin, isTrue);
      expect(vm.errorMessage, isNull);
    });

    test('signIn captures AppException message on failure', () async {
      repo.errorToThrow = AppException('Wrong email or password');

      final ok = await vm.signIn('bad@example.com', 'wrong');

      expect(ok, isFalse);
      expect(vm.errorMessage, 'Wrong email or password');
      expect(vm.busy, isFalse);
    });

    test('signOut clears user and sets unauthenticated', () async {
      repo.currentUserValue = _customerUser;
      await vm.init();

      final ok = await vm.signOut();

      expect(ok, isTrue);
      expect(repo.signOutCalled, isTrue);
      expect(vm.user, isNull);
      expect(vm.status, AuthStatus.unauthenticated);
    });
  });

  group('ProductViewModel', () {
    late FakeProductRepository repo;
    late ProductViewModel vm;

    setUp(() {
      repo = FakeProductRepository();
      vm = ProductViewModel(repo);
    });

    tearDown(() {
      vm.dispose();
      repo.dispose();
    });

    test('listen updates products, search filter, and lowStockCount', () async {
      final p1 = _sampleProduct(
        id: 'p1',
        name: 'Maize Flour 2kg',
        category: 'Baking',
        price: 210,
        stock: AppConstants.lowStockLimit,
      );
      final p2 = _sampleProduct(
        id: 'p2',
        name: 'Fresh Milk 500ml',
        category: 'Dairy',
        price: 65,
        stock: 0,
      );
      final p3 = _sampleProduct(
        id: 'p3',
        name: 'Brown Sugar 1kg',
        category: 'Baking',
        price: 160,
        stock: 25,
      );

      vm.listen();
      repo.controller.add([p1, p2, p3]);
      await Future<void>.delayed(Duration.zero);

      expect(vm.loading, isFalse);
      expect(vm.products.length, 3);
      // p1 has stock == lowStockLimit (lowStock = true); p2 has stock == 0 (out of stock, not lowStock)
      expect(vm.lowStockCount, 1);

      vm.setQuery('baking');
      expect(vm.filteredProducts.map((p) => p.id), ['p1', 'p3']);

      vm.setQuery('milk');
      expect(vm.filteredProducts.map((p) => p.id), ['p2']);
    });

    test('saveProduct adds when id is empty and updates when id is non-empty',
        () async {
      final newProduct = _sampleProduct(id: '', name: 'Tea Leaves');
      expect(await vm.saveProduct(newProduct), isTrue);
      expect(repo.added.length, 1);
      expect(repo.added.first.name, 'Tea Leaves');

      final existing = _sampleProduct(id: 'p9', name: 'Tea Leaves Updated');
      expect(await vm.saveProduct(existing), isTrue);
      expect(repo.updated.length, 1);
      expect(repo.updated.first.id, 'p9');
    });

    test('deleteProduct records error message on failure', () async {
      repo.actionError = AppException('You do not have permission to do that');

      final ok = await vm.deleteProduct('p1');

      expect(ok, isFalse);
      expect(vm.errorMessage, 'You do not have permission to do that');
    });
  });

  group('CartViewModel', () {
    late CartViewModel vm;

    setUp(() {
      vm = CartViewModel();
    });

    tearDown(() => vm.dispose());

    test('add increments quantity, computes count/total, and enforces stock', () {
      final item = _sampleProduct(id: 'p1', price: 150, stock: 2);

      expect(vm.add(item), isTrue);
      expect(vm.add(item), isTrue);
      expect(vm.add(item), isFalse); // exceeds stock of 2

      expect(vm.count, 2);
      expect(vm.total, 300);
      expect(vm.quantityOf('p1'), 2);
    });

    test('decrease decrements above 1 and removes when reaching 1', () {
      final item = _sampleProduct(id: 'p1', price: 100, stock: 5);
      vm.add(item);
      vm.add(item);

      vm.decrease('p1');
      expect(vm.count, 1);
      expect(vm.quantityOf('p1'), 1);

      vm.decrease('p1');
      expect(vm.isEmpty, isTrue);
      expect(vm.quantityOf('p1'), 0);
    });

    test('remove and clear empty the cart', () {
      vm.add(_sampleProduct(id: 'p1', price: 100, stock: 5));
      vm.add(_sampleProduct(id: 'p2', price: 200, stock: 5));

      vm.remove('p1');
      expect(vm.items.length, 1);
      expect(vm.total, 200);

      vm.clear();
      expect(vm.isEmpty, isTrue);
      expect(vm.count, 0);
      expect(vm.total, 0);
    });
  });

  group('OrderViewModel', () {
    late FakeOrderRepository repo;
    late OrderViewModel vm;

    setUp(() {
      repo = FakeOrderRepository();
      vm = OrderViewModel(repo);
    });

    tearDown(() {
      vm.dispose();
      repo.dispose();
    });

    test('listen routes admin to watchAllOrders and customer to watchUserOrders',
        () async {
      vm.listen(_customerUser);
      expect(repo.watchedUserId, _customerUser.uid);
      expect(repo.watchedAll, isFalse);

      vm.listen(_adminUser);
      expect(repo.watchedAll, isTrue);

      final completedOrder = OrderModel(
        id: 'o1',
        userId: _customerUser.uid,
        userEmail: _customerUser.email,
        items: const [
          OrderItem(
            productId: 'p1',
            name: 'Ndengu (1kg)',
            price: 250,
            quantity: 2,
          ),
        ],
        total: 500,
        status: OrderStatus.completed,
      );
      final pendingOrder = completedOrder.copyWith(
        id: 'o2',
        total: 300,
        status: OrderStatus.pending,
      );

      repo.allOrdersController.add([completedOrder, pendingOrder]);
      await Future<void>.delayed(Duration.zero);

      expect(vm.orders.length, 2);
      expect(vm.pendingCount, 1);
      expect(vm.revenue, 500);
    });

    test('placeOrder rejects empty cart and saves snapshot items when non-empty',
        () async {
      final emptyOk = await vm.placeOrder(_customerUser, const []);
      expect(emptyOk, isFalse);
      expect(vm.errorMessage, 'Your cart is empty');
      expect(repo.placedOrders, isEmpty);

      final cartItems = [
        CartItem(
          product: _sampleProduct(id: 'p1', name: 'Ndengu (1kg)', price: 180, stock: 10),
          quantity: 2,
        ),
      ];

      final ok = await vm.placeOrder(_customerUser, cartItems);
      expect(ok, isTrue);
      expect(repo.placedOrders.length, 1);
      expect(repo.placedOrders.first.userId, _customerUser.uid);
      expect(repo.placedOrders.first.total, 360);
      expect(repo.placedOrders.first.items.first.productId, 'p1');
    });

    test('cancelOrder and updateStatus delegate to repository', () async {
      expect(await vm.cancelOrder('order-123'), isTrue);
      expect(repo.updatedStatuses['order-123'], OrderStatus.cancelled);

      expect(await vm.updateStatus('order-123', OrderStatus.completed), isTrue);
      expect(repo.updatedStatuses['order-123'], OrderStatus.completed);
    });
  });
}