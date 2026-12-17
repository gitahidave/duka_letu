import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    this.height = 120,
    this.width = double.infinity,
    this.borderRadius = 8,
    this.fit = BoxFit.cover,
  });

  final String url;
  final double height;
  final double width;
  final double borderRadius;
  final BoxFit fit;

  bool get _hasValidUrl {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  Widget _placeholder(BuildContext context, {bool loading = false}) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: height,
      width: width,
      color: colors.surfaceContainerHighest,
      alignment: Alignment.center,
      child: loading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              Icons.image_outlined,
              color: colors.onSurfaceVariant,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: !_hasValidUrl
          ? _placeholder(context)
          : Image.network(
              url.trim(),
              height: height,
              width: width,
              fit: fit,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return _placeholder(context, loading: true);
              },
              errorBuilder: (context, error, stackTrace) =>
                  _placeholder(context),
            ),
    );
  }
}