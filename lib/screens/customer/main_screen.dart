import 'package:duka_letu/screens/customer/cart_screen.dart';
import 'package:duka_letu/screens/customer/orders_screen.dart';
import 'package:duka_letu/screens/customer/products_screen.dart';
import 'package:duka_letu/viewmodels/auth_viewmodel.dart';
import 'package:duka_letu/viewmodels/cart_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  static const List<Widget> _pages = [
    ProductsScreen(),
    CartScreen(),
    OrdersScreen(),
  ];

  Future<void> _signOut() async {
    await context.read<AuthViewModel>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.select<CartViewModel, int>((vm) => vm.count);
    final authBusy = context.select<AuthViewModel, bool>((vm) => vm.busy);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Products',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
        ],
      ),
      floatingActionButton: null,
      persistentFooterButtons: null,
      appBar: null,
      drawer: null,
      endDrawer: null,
      bottomSheet: null,
      backgroundColor: null,
      resizeToAvoidBottomInset: true,
    );
  }
}