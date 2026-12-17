import 'package:duka_letu/injection.dart';
import 'package:duka_letu/models/app_user.dart';
import 'package:duka_letu/screens/admin/admin_main_screen.dart';
import 'package:duka_letu/screens/auth/login_screen.dart';
import 'package:duka_letu/screens/customer/main_screen.dart';
import 'package:duka_letu/viewmodels/auth_viewmodel.dart';
import 'package:duka_letu/viewmodels/cart_viewmodel.dart';
import 'package:duka_letu/viewmodels/order_viewmodel.dart';
import 'package:duka_letu/viewmodels/product_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final session =
        context.select<AuthViewModel, ({AuthStatus status, AppUser? user})>(
      (vm) => (status: vm.status, user: vm.user),
    );

    switch (session.status) {
      case AuthStatus.loading:
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );

      case AuthStatus.unauthenticated:
        return const LoginScreen();

      case AuthStatus.authenticated:
        final user = session.user;
        if (user == null) {
          return const LoginScreen();
        }

        return MultiProvider(
          key: ValueKey(user.uid),
          providers: [
            ChangeNotifierProvider(
              create: (_) => getIt<ProductViewModel>()..listen(),
            ),
            ChangeNotifierProvider(
              create: (_) => getIt<OrderViewModel>()..listen(user),
            ),
            ChangeNotifierProvider(
              create: (_) => getIt<CartViewModel>(),
            ),
          ],
          child: user.isAdmin ? const AdminMainScreen() : const MainScreen(),
        );
    }
  }
}