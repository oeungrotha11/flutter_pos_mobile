import 'package:pos_mobile/models/category.dart';
import 'package:pos_mobile/models/nutrition.dart';

class Product {
  final int id;
  final int? categoryId;
  final Category? category;

  final String name;
  final String description;

  final double price;
  final double? discountPrice;

  final double unitValue;
  final String unit;

  final int stock;

  final double rating;
  final int reviewCount;

  final bool isFeatured;
  final bool isBestSelling;
  final bool isActive;

  final List<String> images;
  final List<Nutrition> nutritions;

  Product({
    required this.id,
    this.category,
    this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    this.unitValue = 0,
    this.unit = '',
    this.stock = 0,
    this.rating = 0,
    this.reviewCount = 0,
    this.isFeatured = false,
    this.isBestSelling = false,
    this.isActive = true,
    this.images = const [],
    this.nutritions = const [],
  });

  String get image => images.isNotEmpty ? images.first : '';

  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  double get finalPrice => hasDiscount ? discountPrice! : price;

  int get discountPercent {
    if (!hasDiscount || price <= 0) return 0;

    return ((price - discountPrice!) / price * 100).round();
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final images = _parseImages(json['images']);

    return Product(
      id: _toInt(json['id']),
      categoryId: _toInt(json['category_id']),
      category: json['category'] is Map<String, dynamic>
          ? Category.fromJson(json['category'])
          : null,

      name: json['name']?.toString() ?? '',

      description:
          json['description']?.toString() ?? 'No description available',

      price: _toDouble(json['price']),
      discountPrice: _toNullableDouble(json['discount_price']),

      unitValue: _toDouble(json['unit_value']),
      unit: json['unit']?.toString() ?? '',

      stock: _toInt(json['stock']),

      rating: _toDouble(json['rating']),
      reviewCount: _toInt(json['review_count']),

      isFeatured: _toBool(json['is_featured']),
      isBestSelling: _toBool(json['is_best_selling']),
      isActive: _toBool(json['is_active']),

      images: _parseImages(json['images']),
      nutritions: _parseNutritions(json['nutritions']),
    );
  }

  static List<String> _parseImages(dynamic value) {
    if (value is! List) return [];

    return value
        .map((item) {
          if (item is String) {
            return item;
          }

          if (item is Map) {
            return (item['image_url'] ?? item['image'] ?? item['url'] ?? '')
                .toString();
          }

          return '';
        })
        .where((image) => image.isNotEmpty)
        .toList();
  }

  static List<Nutrition> _parseNutritions(dynamic value) {
    if (value is! List) {
      return [];
    }

    return value
        .whereType<Map>()
        .map((item) => Nutrition.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static int _toInt(dynamic value) {
    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
  static double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value?.toString() ?? '',
        ) ??
        0;
  }

  static double? _toNullableDouble(dynamic value) {
    if (value == null) {
      return null;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString());
  }

  static bool _toBool(dynamic value) {
    return value == true ||
        value == 1 ||
        value == '1' ||
        value == 'true';
  }
}
