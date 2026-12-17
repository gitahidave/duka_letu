import 'package:duka_letu/constants.dart';

class Product {
  const Product({
    this.id = '',
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.stock,
    this.imageUrl = '',
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final double price;
  final int stock;
  final String imageUrl;

  bool get inStock => stock > 0;

  bool get lowStock => stock > 0 && stock <= AppConstants.lowStockLimit;

  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? category,
    double? price,
    int? stock,
    String? imageUrl,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  factory Product.fromMap(String id, Map<String, dynamic> map) {
    final rawPrice = (map['price'] as num?)?.toDouble() ?? 0;
    final rawStock = (map['stock'] as num?)?.toInt() ?? 0;

    return Product(
      id: id,
      name: (map['name'] as String?)?.trim() ?? '',
      description: (map['description'] as String?)?.trim() ?? '',
      category: (map['category'] as String?)?.trim() ?? '',
      price: rawPrice.isFinite && rawPrice > 0 ? rawPrice : 0,
      stock: rawStock > 0 ? rawStock : 0,
      imageUrl: (map['imageUrl'] as String?)?.trim() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name.trim(),
        'description': description.trim(),
        'category': category.trim(),
        'price': price < 0 ? 0 : price,
        'stock': stock < 0 ? 0 : stock,
        'imageUrl': imageUrl.trim(),
      };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          description == other.description &&
          category == other.category &&
          price == other.price &&
          stock == other.stock &&
          imageUrl == other.imageUrl;

  @override
  int get hashCode => Object.hash(
        id,
        name,
        description,
        category,
        price,
        stock,
        imageUrl,
      );
}