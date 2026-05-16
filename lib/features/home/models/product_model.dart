import 'package:kalaah_mobile/features/home/models/brand_model.dart';

class Size {
  final String name;
  final int stock;

  Size({required this.name, required this.stock});

  factory Size.fromJson(Map<String, dynamic> json) {
    return Size(
      name: json['name'] ?? '',
      stock: json['stock'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {'name': name, 'stock': stock};
}

class ColorOption {
  final String name;
  final String hex;

  ColorOption({required this.name, required this.hex});

  factory ColorOption.fromJson(Map<String, dynamic> json) {
    return ColorOption(
      name: json['name'] ?? '',
      hex: json['hex'] ?? '',
    );
  }
}

class Review {
  final String? userId;
  final double rating;
  final String? comment;
  final String? createdAt;

  Review({
    this.userId,
    required this.rating,
    this.comment,
    this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      userId: json['user']?.toString(),
      rating: (json['rating'] ?? 0).toDouble(),
      comment: json['comment'],
      createdAt: json['createdAt'],
    );
  }
}

class ProductImage {
  final String url;
  final String? publicId;

  ProductImage({required this.url, this.publicId});

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      url: json['url'] ?? '',
      publicId: json['publicId'],
    );
  }
}

class Product {
  final String id;
  final String name;
  final String slug;
  final String description;
  final double price;
  final double salePrice;
  final List<ProductImage> images;
  final String category;
  final String? subcategory;
  final Brand? brand;
  final List<Size> sizes;
  final List<ColorOption> colors;
  final double rating;
  final int reviewCount;
  final bool isFeatured;
  final bool isActive;
  final List<String> tags;
  final String? createdAt;

  Product({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.price,
    required this.salePrice,
    required this.images,
    required this.category,
    this.subcategory,
    this.brand,
    required this.sizes,
    this.colors = const [],
    this.rating = 0,
    this.reviewCount = 0,
    this.isFeatured = false,
    this.isActive = true,
    this.tags = const [],
    this.createdAt,
  });

  String get primaryImage =>
      images.isNotEmpty ? images.first.url : '';

  double get discountPercent {
    if (price <= 0) return 0;
    return ((price - salePrice) / price * 100);
  }

  bool get hasSale => salePrice < price;

  int get totalStock => sizes.fold(0, (sum, s) => sum + s.stock);

  bool get inStock => totalStock > 0;

  factory Product.fromJson(Map<String, dynamic> json) {
    final brandData = json['brand'];
    Brand? brand;
    if (brandData is Map<String, dynamic>) {
      brand = Brand.fromJson(brandData);
    }

    final imagesList = json['images'];
    List<ProductImage> images = [];
    if (imagesList is List) {
      images = imagesList
          .map((e) => e is Map<String, dynamic>
              ? ProductImage.fromJson(e)
              : ProductImage(url: e.toString()))
          .toList();
    }

    final sizesList = json['sizes'];
    List<Size> sizes = [];
    if (sizesList is List) {
      sizes = sizesList
          .map((e) =>
              e is Map<String, dynamic> ? Size.fromJson(e) : Size(name: '', stock: 0))
          .toList();
    }

    final colorsList = json['colors'];
    List<ColorOption> colors = [];
    if (colorsList is List) {
      colors = colorsList
          .map((e) => ColorOption.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    final ratingData = json['rating'];
    double rating = 0;
    int reviewCount = 0;
    if (ratingData is Map<String, dynamic>) {
      rating = (ratingData['average'] ?? 0).toDouble();
      reviewCount = ratingData['count'] ?? 0;
    }

    return Product(
      id: json['_id']?.toString() ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      salePrice: (json['salePrice'] ?? json['price'] ?? 0).toDouble(),
      images: images,
      category: json['category'] ?? '',
      subcategory: json['subcategory'],
      brand: brand,
      sizes: sizes,
      colors: colors,
      rating: rating,
      reviewCount: reviewCount,
      isFeatured: json['isFeatured'] ?? false,
      isActive: json['isActive'] ?? true,
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? [],
      createdAt: json['createdAt'],
    );
  }
}
