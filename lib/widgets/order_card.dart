import 'package:duka_letu/core/ui_helpers.dart';
import 'package:duka_letu/models/order_model.dart';
import 'package:duka_letu/widgets/status_chip.dart';
import 'package:flutter/material.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    this.showCustomer = false,
    this.actions = const [],
  });

  final OrderModel order;
  final bool showCustomer;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Order #${shortId(order.id)}',
                    style: theme.textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                StatusChip(status: order.status),
              ],
            ),
            if (showCustomer && order.userEmail.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                order.userEmail,
                style: mutedStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 4),
            Text(
              formatDate(order.createdAt),
              style: mutedStyle,
            ),
            const Divider(height: 20),
            for (final item in order.items) ...[
              Text(
                '${item.quantity} x ${item.name} — ${formatKes(item.subtotal)}',
                style: theme.textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
            ],
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total', style: theme.textTheme.titleMedium),
                Text(
                  formatKes(order.total),
                  style: theme.textTheme.titleLarge,
                ),
              ],
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 4,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}