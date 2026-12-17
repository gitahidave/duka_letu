import 'package:duka_letu/core/ui_helpers.dart';
import 'package:duka_letu/models/product.dart';
import 'package:duka_letu/viewmodels/cart_viewmodel.dart';
import 'package:duka_letu/widgets/product_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = context.watch<CartViewModel>();
    final inCartQty = cart.quantityOf(product.id);

    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          ProductImage(url: product.imageUrl, height: 220, borderRadius: 12),
          const SizedBox(height: 20),
          if (product.category.isNotEmpty) ...[
            Text(
              product.category.toUpperCase(),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
          ],
          Text(product.name, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            formatKes(product.price),
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            product.inStock
                ? 'In stock: ${product.stock}${inCartQty > 0 ? ' ($inCartQty in cart)' : ''}'
                : 'Out of stock',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: product.inStock
                  ? theme.colorScheme.onSurfaceVariant
                  : theme.colorScheme.error,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (product.description.isNotEmpty) ...[
            const Divider(height: 28),
            Text('Description', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(product.description, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: 28),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.add_shopping_cart),
              label: Text(product.inStock ? 'Add to Cart' : 'Out of Stock'),
              onPressed: product.inStock
                  ? () {
                      final added = context.read<CartViewModel>().add(product);
                      showMessage(
                        context,
                        added
                            ? '${product.name} added to cart'
                            : 'No more stock available',
                      );
                    }
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
