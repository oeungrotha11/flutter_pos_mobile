class Nutrition {
  final String name;
  final double value;
  final String unit;

  Nutrition({
    required this.name,
    required this.value,
    required this.unit,
  });

  factory Nutrition.fromJson(Map<String, dynamic> json) {
    return Nutrition(
      name: json['name']?.toString() ?? '',
      value: double.tryParse(json['value']?.toString() ?? '') ?? 0,
      unit: json['unit']?.toString() ?? '',
    );
  }
}