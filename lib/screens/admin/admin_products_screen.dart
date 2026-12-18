import 'package:duka_letu/constants.dart';
import 'package:duka_letu/core/app_exception.dart';
import 'package:duka_letu/core/ui_helpers.dart';
import 'package:duka_letu/models/product.dart';
import 'package:duka_letu/services/cloudinary_service.dart';
import 'package:duka_letu/viewmodels/product_viewmodel.dart';
import 'package:duka_letu/widgets/product_image.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openProductDialog({Product? product}) async {
    final saved = await showDialog<Product>(
      context: context,
      builder: (_) => _ProductFormDialog(product: product),
    );
    if (saved == null || !mounted) return;

    final vm = context.read<ProductViewModel>();
    final ok = await vm.saveProduct(saved);
    if (!mounted) return;

    if (ok) {
      showMessage(
        context,
        product == null ? 'Product added' : 'Product updated',
      );
    } else {
      showMessage(context, vm.errorMessage ?? 'Could not save product');
      vm.clearError();
    }
  }

  Future<void> _confirmDelete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Delete "${product.name}"? This cannot be undone.'),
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

    if (confirmed != true || !mounted) return;

    final vm = context.read<ProductViewModel>();
    final ok = await vm.deleteProduct(product.id);
    if (!mounted) return;

    if (ok) {
      showMessage(context, '"${product.name}" deleted');
    } else {
      showMessage(context, vm.errorMessage ?? 'Could not delete product');
      vm.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductViewModel>();
    final products = vm.filteredProducts;

    Widget content;
    if (vm.loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (vm.errorMessage != null && products.isEmpty) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(vm.errorMessage!, textAlign: TextAlign.center),
        ),
      );
    } else if (products.isEmpty) {
      content = const Center(child: Text('No products in inventory'));
    } else {
      content = ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final product = products[index];
          return Card(
            child: ListTile(
              leading: ProductImage(
                url: product.imageUrl,
                height: 56,
                width: 56,
              ),
              title: Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                '${product.category} · ${formatKes(product.price)}\n'
                '${product.inStock ? 'Stock: ${product.stock}${product.lowStock ? ' (Low)' : ''}' : 'Out of stock'}',
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: 'Edit product',
                    onPressed: vm.busy
                        ? null
                        : () => _openProductDialog(product: product),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    tooltip: 'Delete product',
                    onPressed: vm.busy ? null : () => _confirmDelete(product),
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: vm.setQuery,
              decoration: InputDecoration(
                hintText: 'Search inventory',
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: vm.busy ? null : () => _openProductDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
    );
  }
}

class _ProductFormDialog extends StatefulWidget {
  const _ProductFormDialog({this.product});

  final Product? product;

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _category;
  late final TextEditingController _price;
  late final TextEditingController _stock;
  late final TextEditingController _imageUrl;
  Uint8List? _imagePreview;
  bool _uploadingImage = false;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _category = TextEditingController(text: p?.category ?? '');
    _price = TextEditingController(
      text: p == null ? '' : p.price.toStringAsFixed(0),
    );
    _stock = TextEditingController(text: p == null ? '' : p.stock.toString());
    _imageUrl = TextEditingController(text: p?.imageUrl ?? '');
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

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final product = Product(
      id: widget.product?.id ?? '',
      name: _name.text.trim(),
      description: _description.text.trim(),
      category: _category.text.trim(),
      price: double.parse(_price.text.trim()),
      stock: int.parse(_stock.text.trim()),
      imageUrl: _imageUrl.text.trim(),
    );
    Navigator.pop(context, product);
  }

  Future<void> _uploadImage() async {
    if (AppConstants.cloudinaryCloudName.isEmpty ||
        AppConstants.cloudinaryUploadPreset.isEmpty) {
      showMessage(
        context,
        'Configure CLOUDINARY_CLOUD_NAME and CLOUDINARY_UPLOAD_PRESET to upload images.',
      );
      return;
    }

    setState(() => _uploadingImage = true);
    try {
      final selectedImage = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );
      if (selectedImage == null || !mounted) return;

      final bytes = await selectedImage.readAsBytes();
      if (!mounted) return;
      setState(() => _imagePreview = bytes);

      final cloudinary = CloudinaryService(
        cloudName: AppConstants.cloudinaryCloudName,
        uploadPreset: AppConstants.cloudinaryUploadPreset,
      );
      late final String imageUrl;
      try {
        imageUrl = await cloudinary.uploadBytes(
          bytes,
          filename: selectedImage.name.isEmpty
              ? 'product.jpg'
              : selectedImage.name,
        );
      } finally {
        cloudinary.dispose();
      }

      if (!mounted) return;
      setState(() => _imageUrl.text = imageUrl);
      showMessage(context, 'Image uploaded');
    } on AppException catch (error) {
      if (mounted) showMessage(context, error.message);
    } on PlatformException catch (error) {
      if (mounted) {
        showMessage(
          context,
          'Could not select image: ${error.message ?? error.code}',
        );
      }
    } on http.ClientException catch (error) {
      if (mounted) showMessage(context, 'Image upload failed: $error');
    } on FormatException catch (error) {
      if (mounted) showMessage(context, 'Invalid upload response: $error');
    } finally {
      if (mounted) setState(() => _uploadingImage = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.product != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Product' : 'Add Product'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Product name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(labelText: 'Price (KES)'),
                validator: (v) {
                  final parsed = double.tryParse(v?.trim() ?? '');
                  if (parsed == null || parsed < 0) {
                    return 'Enter a valid price';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stock,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stock quantity'),
                validator: (v) {
                  final parsed = int.tryParse(v?.trim() ?? '');
                  if (parsed == null || parsed < 0) {
                    return 'Enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _imageUrl,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Image URL (optional)',
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _uploadingImage ? null : _uploadImage,
                    icon: _uploadingImage
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.upload),
                    label: Text(_uploadingImage ? 'Uploading' : 'Upload'),
                  ),
                  const SizedBox(width: 12),
                  if (_imagePreview != null || _imageUrl.text.trim().isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _imagePreview != null
                          ? Image.memory(
                              _imagePreview!,
                              height: 56,
                              width: 56,
                              fit: BoxFit.cover,
                            )
                          : ProductImage(
                              url: _imageUrl.text,
                              height: 56,
                              width: 56,
                            ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _uploadingImage ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _uploadingImage ? null : _submit,
          child: Text(isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
