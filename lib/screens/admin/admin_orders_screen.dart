import 'package:duka_letu/core/ui_helpers.dart';
import 'package:duka_letu/models/order_model.dart';
import 'package:duka_letu/viewmodels/order_viewmodel.dart';
import 'package:duka_letu/widgets/order_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});

  Future<void> _updateStatus(
    BuildContext context,
    OrderModel order,
    OrderStatus newStatus,
  ) async {
    final vm = context.read<OrderViewModel>();
    final ok = await vm.updateStatus(order.id, newStatus);
    if (!context.mounted) return;

    if (ok) {
      showMessage(
        context,
        'Order #${shortId(order.id)} marked as ${newStatus.label}',
      );
    } else {
      showMessage(context, vm.errorMessage ?? 'Could not update order');
      vm.clearError();
    }
  }

  Future<void> _confirmDelete(BuildContext context, OrderModel order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Order'),
        content: Text('Delete order #${shortId(order.id)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final vm = context.read<OrderViewModel>();
    final ok = await vm.deleteOrder(order.id);
    if (!context.mounted) return;

    if (ok) {
      showMessage(context, 'Order #${shortId(order.id)} deleted');
    } else {
      showMessage(context, vm.errorMessage ?? 'Could not delete order');
      vm.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = context.watch<OrderViewModel>();
    final orders = vm.orders;

    if (vm.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.errorMessage != null && orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(vm.errorMessage!, textAlign: TextAlign.center),
        ),
      );
    }

    if (orders.isEmpty) {
      return const Center(child: Text('No customer orders yet'));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pending', style: theme.textTheme.labelMedium),
                        const SizedBox(height: 4),
                        Text(
                          '${vm.pendingCount}',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Revenue', style: theme.textTheme.labelMedium),
                        const SizedBox(height: 4),
                        Text(
                          formatKes(vm.revenue),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final order = orders[index];
              return OrderCard(
                order: order,
                showCustomer: true,
                actions: [
                  PopupMenuButton<OrderStatus>(
                    enabled: !vm.busy,
                    tooltip: 'Change status',
                    onSelected: (status) =>
                        _updateStatus(context, order, status),
                    itemBuilder: (_) => [
                      for (final status in OrderStatus.values)
                        PopupMenuItem(
                          value: status,
                          child: Text(status.label),
                        ),
                    ],
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit_note, size: 18),
                          SizedBox(width: 4),
                          Text('Status'),
                        ],
                      ),
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                    onPressed: vm.busy
                        ? null
                        : () => _confirmDelete(context, order),
                    child: const Text('Delete'),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}