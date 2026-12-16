import 'package:material_ui/material_ui.dart';
import '../../widgets/banner_image.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({
    super.key,
    required this.name,
    required this.price,
  });

  final String name;
  final double price;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BannerImage(height: 180),
            const SizedBox(height: 16),
            Text(name, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'KES ${price.toStringAsFixed(0)}',
              style: theme.textTheme.titleLarge,
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to products'),
            ),
          ],
        ),
      ),
    );
  }
}