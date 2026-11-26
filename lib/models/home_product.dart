import 'package:pos_mobile/models/product.dart';

class HomeProduct {
  final List<Product> bestSellings;
  final List<Product> features;
  final List<Product> exclusiveOffers;
  // final List<Product> products;

  HomeProduct({
    required this.bestSellings,
    required this.features,
    required this.exclusiveOffers,
    // required this.products,
  });

  factory HomeProduct.fromJson(Map<String, dynamic> json) {
    return HomeProduct(
      bestSellings: _parseProducts(json['best_sellings']),
      features: _parseProducts(json['features']),
      exclusiveOffers: _parseProducts(json['exclusive_offers']),
    );
  }

  static List<Product> _parseProducts(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();
  }
}
