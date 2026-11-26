import 'package:flutter/material.dart';
import 'package:pos_mobile/models/product.dart';
import 'package:pos_mobile/screens/product_detail_screen.dart';
import 'package:pos_mobile/services/api_service.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  final double width;

  const ProductCard({super.key, required this.product, this.width = 190});
  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  double _scale = 1.0;

   bool get hasDiscount {
    final discount = widget.product.discountPrice;

    return discount != null &&
        discount > 0 &&
        discount < widget.product.price;
  }

  double get currentPrice {
    return hasDiscount
        ? widget.product.discountPrice!
        : widget.product.price;
  }

  int get discountPercent {
    if (!hasDiscount) return 0;

    return ((widget.product.price - widget.product.discountPrice!) /
            widget.product.price *
            100)
        .round();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return AnimatedScale(
      scale: _scale,

      duration: const Duration(milliseconds: 100),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),

        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  ProductDetailScreen(product: product),
            ),
          );
        },

        onTapDown: (_) {
          setState(() {
            _scale = 0.95;
          });
        },

        onTapUp: (_) {
          setState(() {
            _scale = 1.0;
          });
        },

        onTapCancel: () {
          setState(() {
            _scale = 1.0;
          });
        },

         child: Container(
          width: widget.width,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: Colors.black12,
            ),
            borderRadius: BorderRadius.circular(20),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // =========================
              // IMAGE
              // =========================
              SizedBox(
                height: 120,
                width: double.infinity,
                child: Stack(
                  children: [

                    Center(
                      child: _ProductImage(
                        image: product.image,
                        height: 105,
                      ),
                    ),

                    // Discount badge
                    if (hasDiscount)
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$discountPercent% OFF',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // =========================
              // NAME
              // =========================
              Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 5),

              // =========================
              // UNIT
              // =========================
              if (product.unitValue != null &&
                  product.unit.isNotEmpty)
                Text(
                  '${product.unitValue} ${product.unit}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                )
              else
                Text(
                  product.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),

              const SizedBox(height: 8),

              // =========================
              // RATING
              // =========================
              if (product.rating != null)
                Row(
                  children: [
                    const Icon(
                      Icons.star,
                      size: 16,
                      color: Colors.orange,
                    ),

                    const SizedBox(width: 4),

                    Text(
                      product.rating!.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(width: 4),

                    Text(
                      '(${product.reviewCount})',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),

              const Spacer(),

              // =========================
              // PRICE + ADD BUTTON
              // =========================
              Row(
                children: [

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // Current price
                        Text(
                          '\$${currentPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        // Original price
                        if (hasDiscount)
                          Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Add button
                  IconButton(
                    icon: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: product.stock > 0
                          ? Colors.green
                          : Colors.grey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: product.stock > 0
                        ? () {
                            // Add product to cart
                          }
                        : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  final String image;
  final double height;

  const _ProductImage({
    required this.image,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (image.isEmpty) {
      return Icon(
        Icons.image_outlined,
        size: height,
        color: Colors.black26,
      );
    }

    final source = ApiService.imageUrl(image);

    return source.startsWith('http')
        ? Image.network(
            key: ValueKey(source),
            source,
            height: height,
            fit: BoxFit.contain,
            webHtmlElementStrategy:
                WebHtmlElementStrategy.prefer,
            errorBuilder: (_, __, ___) => Icon(
              Icons.image_outlined,
              size: height,
              color: Colors.black26,
            ),
          )
        : Image.asset(
            key: ValueKey(source),
            source,
            height: height,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Icon(
              Icons.image_outlined,
              size: height,
              color: Colors.black26,
            ),
          );
  }
}