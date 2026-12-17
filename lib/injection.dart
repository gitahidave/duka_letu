import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:duka_letu/repositories/auth_repository.dart';
import 'package:duka_letu/repositories/order_repository.dart';
import 'package:duka_letu/repositories/product_repository.dart';
import 'package:duka_letu/viewmodels/auth_viewmodel.dart';
import 'package:duka_letu/viewmodels/cart_viewmodel.dart';
import 'package:duka_letu/viewmodels/order_viewmodel.dart';
import 'package:duka_letu/viewmodels/product_viewmodel.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  if (getIt.isRegistered<AuthRepository>()) {
    return;
  }

  // Firebase services: one shared instance each
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  getIt.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );

  // Repositories: interface -> implementation
  getIt.registerLazySingleton<AuthRepository>(
    () => FirebaseAuthRepository(
      getIt<FirebaseAuth>(),
      getIt<FirebaseFirestore>(),
    ),
  );
  getIt.registerLazySingleton<ProductRepository>(
    () => FirestoreProductRepository(getIt<FirebaseFirestore>()),
  );
  getIt.registerLazySingleton<OrderRepository>(
    () => FirestoreOrderRepository(getIt<FirebaseFirestore>()),
  );

  // ViewModels
  getIt.registerFactory<AuthViewModel>(
    () => AuthViewModel(getIt<AuthRepository>()),
  );
  getIt.registerFactory<ProductViewModel>(
    () => ProductViewModel(getIt<ProductRepository>()),
  );
  getIt.registerFactory<OrderViewModel>(
    () => OrderViewModel(getIt<OrderRepository>()),
  );
  getIt.registerLazySingleton<CartViewModel>(
    () => CartViewModel(),
    dispose: (vm) => vm.dispose(),
  );
}