import 'package:pos_mobile/models/product.dart';

class ProductResponse {
  final List<Product> products;

  const ProductResponse({
    required this.products,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    final productsData = json['products'];

    if (productsData is! List) {
      return const ProductResponse(products: []);
    }

    return ProductResponse(
      products: productsData
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList(),
    );
  }
}