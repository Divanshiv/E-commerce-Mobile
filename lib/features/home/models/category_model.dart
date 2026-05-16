class Category {
  final String name;
  final String slug;
  final int productCount;

  Category({
    required this.name,
    required this.slug,
    this.productCount = 0,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      name: json['_id'] ?? json['name'] ?? '',
      slug: json['_id']?.toString().toLowerCase().replaceAll(' ', '-') ?? '',
      productCount: json['count'] ?? 0,
    );
  }
}
