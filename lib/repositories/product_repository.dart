import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:duka_letu/constants.dart';
import 'package:duka_letu/core/app_exception.dart';
import 'package:duka_letu/models/product.dart';

abstract class ProductRepository {
  Stream<List<Product>> watchProducts();
  Future<void> addProduct(Product product);
  Future<void> updateProduct(Product product);
  Future<void> deleteProduct(String id);
}

class FirestoreProductRepository implements ProductRepository {
  FirestoreProductRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.products);

  @override
  Stream<List<Product>> watchProducts() {
    return _col
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
          final products = snapshot.docs
              .map((doc) => Product.fromMap(doc.id, doc.data()))
              .toList();
          products.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );
          return products;
        })
        .handleError((Object error, _) {
          throw AppException(friendlyError(error));
        });
  }

  @override
  Future<void> addProduct(Product product) => guard(() async {
    await _col.add({
      ...product.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  });

  @override
  Future<void> updateProduct(Product product) => guard(() async {
    final id = product.id.trim();
    if (id.isEmpty) {
      throw AppException('Invalid product ID');
    }
    await _col.doc(id).update({
      ...product.toMap(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  @override
  Future<void> deleteProduct(String id) => guard(() async {
    final cleanId = id.trim();
    if (cleanId.isEmpty) {
      throw AppException('Invalid product ID');
    }
    await _col.doc(cleanId).delete();
  });
}
