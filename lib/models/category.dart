class Category {
  final int id;
  final String title;
  final String image;
  final String description;
  final int? parentId;
  final bool isActive;
  final List<Category> children;

  Category({
    required this.id,
    required this.title,
    required this.image,
    this.description = '',
    this.parentId,
    this.isActive = true,
    this.children = const [],
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['name']?.toString() ?? '',
      image: (json['image_url'] ?? json['image'])?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      parentId: (json['parent_id'] as num?)?.toInt(),
      isActive: json['is_active'] == true || json['is_active'] == 1,
      children: (json['children'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(Category.fromJson)
          .toList(),
    );
  }
}