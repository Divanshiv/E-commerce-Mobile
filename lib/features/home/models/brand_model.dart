class Brand {
  final String id;
  final String name;
  final String slug;
  final String? logo;
  final String? description;

  Brand({
    required this.id,
    required this.name,
    required this.slug,
    this.logo,
    this.description,
  });

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['_id']?.toString() ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      logo: json['logo'] is Map ? json['logo']['url'] : json['logo'],
      description: json['description'],
    );
  }
}
