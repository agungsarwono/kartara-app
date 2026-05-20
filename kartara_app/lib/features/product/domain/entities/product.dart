import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final String id;
  final String name;
  final String slug;
  final String category;
  final String description;
  final double price;
  final int stock;
  final int weightGram;
  final List<String> images;
  final List<String> tags;
  final bool isActive;
  final double rating;
  final int totalReviews;

  const Product({
    required this.id,
    required this.name,
    required this.slug,
    required this.category,
    required this.description,
    required this.price,
    required this.stock,
    required this.weightGram,
    required this.images,
    required this.tags,
    required this.isActive,
    required this.rating,
    required this.totalReviews,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        slug,
        category,
        description,
        price,
        stock,
        weightGram,
        images,
        tags,
        isActive,
        rating,
        totalReviews,
      ];
}
