import 'package:material_ui/material_ui.dart';

/// Network image with a shared loading spinner and error placeholder.
class RecipeImage extends StatelessWidget {
  const RecipeImage({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : const Center(child: CircularProgressIndicator()),
      errorBuilder: (_, _, _) => const _ImageError(),
    );
  }
}

class _ImageError extends StatelessWidget {
  const _ImageError();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0x11000000),
      child: Center(child: Icon(Icons.restaurant_outlined, color: Colors.black38)),
    );
  }
}