import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:duka_letu/constants.dart';
import 'package:duka_letu/core/app_exception.dart';
import 'package:duka_letu/models/order_model.dart';

abstract class OrderRepository {
  Stream<List<OrderModel>> watchAllOrders();
  Stream<List<OrderModel>> watchUserOrders(String userId);
  Future<void> placeOrder(OrderModel order);
  Future<void> updateStatus(String orderId, OrderStatus status);
  Future<void> deleteOrder(String orderId);
}

class FirestoreOrderRepository implements OrderRepository {
  FirestoreOrderRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.orders);

  OrderModel _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final rawCreatedAt = data['createdAt'];
    final createdAt = rawCreatedAt is Timestamp ? rawCreatedAt.toDate() : null;

    return OrderModel.fromMap(doc.id, data, createdAt: createdAt);
  }

  @override
  Stream<List<OrderModel>> watchAllOrders() {
    return _col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_fromDoc).toList())
        .handleError((Object error, _) {
          throw AppException(friendlyError(error));
        });
  }

  @override
  Stream<List<OrderModel>> watchUserOrders(String userId) {
    final cleanUserId = userId.trim();
    if (cleanUserId.isEmpty) {
      return Stream.value(const []);
    }

    return _col
        .where('userId', isEqualTo: cleanUserId)
        .snapshots()
        .map((snapshot) {
          final orders = snapshot.docs.map(_fromDoc).toList();
          final now = DateTime.now();
          orders.sort(
            (a, b) => (b.createdAt ?? now).compareTo(a.createdAt ?? now),
          );
          return orders;
        })
        .handleError((Object error, _) {
          throw AppException(friendlyError(error));
        });
  }

  @override
  Future<void> placeOrder(OrderModel order) => guard(() async {
    if (order.items.isEmpty) {
      throw AppException('Your order must contain at least one item');
    }
    await _col.add({
      ...order.toMap(),
      'status': OrderStatus.pending.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  });

  @override
  Future<void> updateStatus(String orderId, OrderStatus status) =>
      guard(() async {
        final cleanId = orderId.trim();
        if (cleanId.isEmpty) {
          throw AppException('Invalid order ID');
        }
        await _col.doc(cleanId).update({'status': status.name});
      });

  @override
  Future<void> deleteOrder(String orderId) => guard(() async {
    final cleanId = orderId.trim();
    if (cleanId.isEmpty) {
      throw AppException('Invalid order ID');
    }
    await _col.doc(cleanId).delete();
  });
}
