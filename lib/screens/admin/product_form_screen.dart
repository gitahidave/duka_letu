import 'package:duka_letu/models/product.dart';
import 'package:duka_letu/viewmodels/product_viewmodel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product});

  final Product? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _category;
  late final TextEditingController _price;
  late final TextEditingController _stock;
  late final TextEditingController _imageUrl;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _name = TextEditingController(text: product?.name);
    _description = TextEditingController(text: product?.description);
    _category = TextEditingController(text: product?.category);
    _price = TextEditingController(
      text: product == null ? '' : product.price.toStringAsFixed(0),
    );
    _stock = TextEditingController(
      text: product == null ? '' : product.stock.toString(),
    );
    _imageUrl = TextEditingController(text: product?.imageUrl);
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _category.dispose();
    _price.dispose();
    _stock.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final product = Product(
      id: widget.product?.id ?? '',
      name: _name.text.trim(),
      description: _description.text.trim(),
      category: _category.text.trim(),
      price: double.parse(_price.text),
      stock: int.parse(_stock.text),
      imageUrl: _imageUrl.text.trim(),
    );
    final ok = await context.read<ProductViewModel>().saveProduct(product);
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.watch<ProductViewModel>().busy;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Add product' : 'Edit product'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _category,
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _price,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Price'),
              validator: (value) {
                final price = double.tryParse(value ?? '');
                return price == null || price < 0
                    ? 'Enter a valid price'
                    : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _stock,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stock'),
              validator: (value) {
                final stock = int.tryParse(value ?? '');
                return stock == null || stock < 0
                    ? 'Enter a valid stock count'
                    : null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _imageUrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(labelText: 'Image URL'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: busy ? null : _save,
              child: busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
