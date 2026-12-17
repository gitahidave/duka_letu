import 'package:duka_letu/core/ui_helpers.dart';
import 'package:duka_letu/models/order_model.dart';
import 'package:duka_letu/viewmodels/order_viewmodel.dart';
import 'package:duka_letu/widgets/order_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  Future<void> _cancelOrder(BuildContext context, OrderModel order) async {
    final vm = context.read<OrderViewModel>();
    final ok = await vm.cancelOrder(order.id);
    if (!context.mounted) return;

    if (ok) {
      showMessage(context, 'Order #${shortId(order.id)} cancelled');
    } else {
      showMessage(
        context,
        vm.errorMessage ?? 'Could not cancel order',
      );
      vm.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrderViewModel>();
    final orders = vm.orders;

    Widget body;
    if (vm.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (vm.errorMessage != null && orders.isEmpty) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            vm.errorMessage!,
            textAlign: TextAlign.center,
          ),
        ),
      );
    } else if (orders.isEmpty) {
      body = const Center(child: Text('No orders yet'));
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final order = orders[index];
          final canCancel = order.status == OrderStatus.pending;

          return OrderCard(
            order: order,
            actions: [
              if (canCancel)
                TextButton(
                  onPressed: vm.busy ? null : () => _cancelOrder(context, order),
                  child: const Text('Cancel Order'),
                ),
            ],
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: body,
    );
  }
}