import 'package:pocketbase/pocketbase.dart';
import '../../domain/entities/product.dart';

class ProductModel extends Product {
  const ProductModel({
    required super.id,
    required super.name,
    required super.slug,
    required super.category,
    required super.description,
    required super.price,
    required super.stock,
    required super.weightGram,
    required super.images,
    required super.tags,
    required super.isActive,
    required super.rating,
    required super.totalReviews,
  });

  factory ProductModel.fromRecord(RecordModel record) {
    // Parse tags - might be list, string, or json
    List<String> parseTags(dynamic raw) {
      if (raw is List) return raw.map((e) => e.toString()).toList();
      if (raw is String && raw.isNotEmpty) return raw.split(' ');
      return [];
    }

    // Parse images - might be list or empty string
    List<String> parseImages(dynamic raw) {
      if (raw is List) return raw.map((e) => e.toString()).toList();
      return [];
    }

    return ProductModel(
      id: record.id,
      name: record.getStringValue('name'),
      slug: record.getStringValue('slug'),
      category: record.getStringValue('category'),
      description: record.getStringValue('description'),
      price: record.getDoubleValue('price'),
      stock: record.getIntValue('stock'),
      weightGram: record.getIntValue('weight_gram'),
      images: parseImages(record.get<dynamic>('images')),
      tags: parseTags(record.get<dynamic>('tags')),
      isActive: record.getBoolValue('is_active'),
      rating: record.getDoubleValue('rating'),
      totalReviews: record.getIntValue('total_reviews'),
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'],
      slug: json['slug'],
      category: json['category'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      stock: json['stock'],
      weightGram: json['weight_gram'],
      images: List<String>.from(json['images'] ?? []),
      tags: List<String>.from(json['tags'] ?? []),
      isActive: json['is_active'],
      rating: (json['rating'] as num).toDouble(),
      totalReviews: json['total_reviews'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'category': category,
      'description': description,
      'price': price,
      'stock': stock,
      'weight_gram': weightGram,
      'images': images,
      'tags': tags,
      'is_active': isActive,
      'rating': rating,
      'total_reviews': totalReviews,
    };
  }
}
