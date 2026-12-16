import 'package:material_ui/material_ui.dart';

class BannerImage extends StatelessWidget {
  const BannerImage({
    super.key,
    this.imageUrl = 'https://example.com/banner.jpg',
    this.height = 140,
  });

  final String imageUrl;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        imageUrl,
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : const CircularProgressIndicator(),
        errorBuilder: (context, error, stackTrace) => Container(
          height: height,
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          alignment: Alignment.center,
          child: const Icon(Icons.broken_image),
        ),
      ),
    );
  }
}