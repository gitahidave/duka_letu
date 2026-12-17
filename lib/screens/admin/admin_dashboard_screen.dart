import 'package:duka_letu/viewmodels/order_viewmodel.dart';
import 'package:duka_letu/viewmodels/product_viewmodel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductViewModel>();
    final orders = context.watch<OrderViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.35,
        children: [
          _MetricCard(
            title: 'Products',
            value: '${products.products.length}',
            icon: Icons.inventory_2,
          ),
          _MetricCard(
            title: 'Low stock',
            value: '${products.lowStockCount}',
            icon: Icons.warning_amber,
          ),
          _MetricCard(
            title: 'Pending orders',
            value: '${orders.pendingCount}',
            icon: Icons.pending_actions,
          ),
          _MetricCard(
            title: 'Revenue',
            value: 'KES ${orders.revenue.toStringAsFixed(0)}',
            icon: Icons.payments,
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon),
            const SizedBox(height: 8),
            Text(title),
            Text(value, style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}
