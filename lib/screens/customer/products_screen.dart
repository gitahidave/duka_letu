import 'package:duka_letu/constants.dart';
import 'package:duka_letu/core/ui_helpers.dart';
import 'package:duka_letu/models/product.dart';
import 'package:duka_letu/screens/customer/product_details_screen.dart';
import 'package:duka_letu/viewmodels/cart_viewmodel.dart';
import 'package:duka_letu/viewmodels/product_viewmodel.dart';
import 'package:duka_letu/widgets/product_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductViewModel>();
    final products = vm.filteredProducts;

    Widget content;
    if (vm.loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (vm.errorMessage != null) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(vm.errorMessage!, textAlign: TextAlign.center),
        ),
      );
    } else if (products.isEmpty) {
      content = const Center(child: Text('No products found'));
    } else {
      content = ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) => _ProductTile(product: products[index]),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.appName)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: vm.setQuery,
              decoration: InputDecoration(
                hintText: 'Search products',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          vm.setQuery('');
                        },
                      ),
              ),
            ),
          ),
          Expanded(child: content),
        ],
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: ProductImage(url: product.imageUrl, height: 56, width: 56),
        title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${product.category} · ${formatKes(product.price)}\n'
          '${product.inStock ? 'In stock: ${product.stock}' : 'Out of stock'}',
        ),
        isThreeLine: true,
        trailing: IconButton(
          icon: const Icon(Icons.add_shopping_cart),
          tooltip: 'Add to cart',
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
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailsScreen(product: product),
          ),
        ),
      ),
    );
  }
}
