import 'package:material_ui/material_ui.dart';
import 'product_details_screen.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  static const List<Map<String, Object>> _products = [
    {'name': 'Sneakers', 'price': 3500.0},
    {'name': 'Leather Bag', 'price': 8000.0},
    {'name': 'Sandals', 'price': 1800.0},
    {'name': 'Watch', 'price': 5200.0},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _products.length,
        separatorBuilder: (context, index) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final product = _products[index];
          final String name = product['name'] as String;
          final double price = product['price'] as double;

          return Card(
            child: ListTile(
              leading: Icon(
                Icons.shopping_bag,
                color: theme.colorScheme.primary,
              ),
              title: Text(name),
              subtitle: Text('KES ${price.toStringAsFixed(0)}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ProductDetailsScreen(name: name, price: price),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}