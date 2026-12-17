import 'package:material_ui/material_ui.dart';

void showMessage(BuildContext context, String message) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String formatKes(double value) {
  if (!value.isFinite) return 'KES 0';
  final rounded = value.round();
  final sign = rounded < 0 ? '-' : '';
  final digits = rounded.abs().toString();
  final withCommas = digits.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]},',
  );
  return '$sign KES $withCommas'.trim();
}

String formatDate(DateTime? date) {
  if (date == null) return 'Just now';
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}

String shortId(String id) {
  if (id.isEmpty) return '—';
  return id.length > 6 ? id.substring(0, 6) : id;
}