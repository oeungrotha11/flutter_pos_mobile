import 'package:flutter/material.dart';
import 'package:pos_mobile/models/category.dart';
import 'package:pos_mobile/services/api_service.dart';

class CategoryCard extends StatelessWidget {
  final Category category;
  final Color backgroundColor;
  final VoidCallback? onTap;

  const CategoryCard({
    super.key,
    required this.category,
    this.backgroundColor = const Color(0xffF7F0E7),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          // margin: const EdgeInsets.only(right: 5),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          constraints: const BoxConstraints(minWidth: 220, maxWidth: 260),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: IntrinsicWidth(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CategoryImage(image: category.image, width: 70, height: 70),
                const SizedBox(width: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: Text(
                    category.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    softWrap: true,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryImage extends StatelessWidget {
  final String image;
  final double width;
  final double height;

  const _CategoryImage({
    required this.image,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (image.isEmpty) {
      return Icon(Icons.category_outlined, size: height, color: Colors.black26);
    }
    final source = ApiService.imageUrl(image);
    // debugPrint('CATEGORY IMAGE URL: $source');
    return source.startsWith('http')
        ? Image.network(
            source,
            width: width,
            height: height,
            fit: BoxFit.cover,
            webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
            errorBuilder: (_, __, ___) => _ImageFallback(
              url: source,
              size: height,
            ),
          )
        : Image.asset(
            source,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _ImageFallback(
              url: source,
              size: height,
            ),
          );
  }
}

class _ImageFallback extends StatelessWidget {
  final String url;
  final double size;

  const _ImageFallback({required this.url, required this.size});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Image failed to load:\n$url',
      child: Icon(Icons.broken_image_outlined, size: size, color: Colors.black26),
    );
  }
}
