import 'package:duka_letu/screens/admin/admin_dashboard_screen.dart';
import 'package:duka_letu/screens/admin/admin_orders_screen.dart';
import 'package:duka_letu/screens/admin/admin_products_screen.dart';
import 'package:duka_letu/viewmodels/auth_viewmodel.dart';
import 'package:duka_letu/viewmodels/order_viewmodel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _currentIndex = 0;

  static const List<String> _titles = [
    'Admin Dashboard',
    'Admin Inventory',
    'Admin Orders',
  ];

  static const List<Widget> _pages = [
    AdminDashboardScreen(),
    AdminProductsScreen(),
    AdminOrdersScreen(),
  ];

  Future<void> _signOut() async {
    await context.read<AuthViewModel>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = context.select<OrderViewModel, int>(
      (vm) => vm.pendingCount,
    );
    final authBusy = context.select<AuthViewModel, bool>((vm) => vm.busy);

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: authBusy ? null : _signOut,
          ),
        ],
      ),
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
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Inventory',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.local_shipping_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.local_shipping),
            ),
            label: 'Orders',
          ),
        ],
      ),
    );
  }
}