import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String productId;
  final String name;
  final String description;
  final double price;
  final String category;
  final String brand;
  final int stock;
  final String imageUrl;
  final double rating;
  final bool isAvailable;
  final DateTime createdAt;

  const Product({
    required this.productId,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.brand,
    required this.stock,
    required this.imageUrl,
    required this.rating,
    required this.isAvailable,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'brand': brand,
      'stock': stock,
      'imageUrl': imageUrl,
      'rating': rating,
      'isAvailable': isAvailable,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  static Product fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    return Product(
      productId: doc.id,
      name: (data['name'] ?? '') as String,
      description: (data['description'] ?? '') as String,
      price: _toDouble(data['price']) ?? 0,
      category: (data['category'] ?? '') as String,
      brand: (data['brand'] ?? '') as String,
      stock: (data['stock'] ?? 0) as int,
      imageUrl: (data['imageUrl'] ?? '') as String,
      rating: _toDouble(data['rating']) ?? 0,
      isAvailable: (data['isAvailable'] ?? true) as bool,
      createdAt: _tsToDate(data['createdAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  static double? _toDouble(dynamic v) {
    if (v is int) return v.toDouble();
    if (v is double) return v;
    return double.tryParse(v?.toString() ?? '');
  }

  static DateTime? _tsToDate(dynamic v) {
    if (v is Timestamp) return v.toDate();
    return null;
  }
}
