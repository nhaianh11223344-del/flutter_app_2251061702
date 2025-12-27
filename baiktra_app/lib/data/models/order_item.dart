class OrderItem {
  final String productId;
  final String productName;
  final int quantity;
  final double price;

  const OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'price': price,
    };
  }

  static OrderItem fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: (map['productId'] ?? '') as String,
      productName: (map['productName'] ?? '') as String,
      quantity: (map['quantity'] ?? 0) as int,
      price: _toDouble(map['price']) ?? 0,
    );
  }

  static double? _toDouble(dynamic v) {
    if (v is int) return v.toDouble();
    if (v is double) return v;
    return double.tryParse(v?.toString() ?? '');
  }
}
