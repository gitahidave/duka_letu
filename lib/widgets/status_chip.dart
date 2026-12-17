import 'package:duka_letu/constants.dart';
import 'package:duka_letu/models/order_model.dart';
import 'package:flutter/material.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final OrderStatus status;

  Color _color(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return switch (status) {
      OrderStatus.pending => isDark ? Colors.orange.shade300 : Colors.orange.shade800,
      OrderStatus.processing => AppColors.primary,
      OrderStatus.completed => isDark ? Colors.green.shade300 : Colors.green.shade700,
      OrderStatus.cancelled => AppColors.error,
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = _color(Theme.of(context).brightness);
    final labelStyle = Theme.of(context).textTheme.labelSmall;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(35),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: labelStyle?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ) ??
            TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
      ),
    );
  }
}