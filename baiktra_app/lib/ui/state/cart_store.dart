import '../../data/models/order_item.dart';
import '../../data/models/product.dart';

import 'package:flutter/foundation.dart';

class CartLine {
  final Product product;
  final int quantity;

  const CartLine({required this.product, required this.quantity});

  CartLine copyWith({Product? product, int? quantity}) {
    return CartLine(product: product ?? this.product, quantity: quantity ?? this.quantity);
  }
}

class CartStore {
  CartStore._();
  static final CartStore instance = CartStore._();

  final ValueNotifier<Map<String, CartLine>> _lines = ValueNotifier(<String, CartLine>{});

  ValueListenable<Map<String, CartLine>> get listenable => _lines;
  Map<String, CartLine> get value => _lines.value;

  int get itemCount => _lines.value.values.fold(0, (sum, l) => sum + l.quantity);

  void add(Product product) {
    final current = Map<String, CartLine>.from(_lines.value);
    final existing = current[product.productId];
    final nextQty = (existing?.quantity ?? 0) + 1;
    if (nextQty > product.stock) return;
    current[product.productId] = CartLine(product: product, quantity: nextQty);
    _lines.value = current;
  }

  void remove(String productId) {
    final current = Map<String, CartLine>.from(_lines.value);
    current.remove(productId);
    _lines.value = current;
  }

  void inc(String productId) {
    final current = Map<String, CartLine>.from(_lines.value);
    final line = current[productId];
    if (line == null) return;
    if (line.quantity >= line.product.stock) return;
    current[productId] = line.copyWith(quantity: line.quantity + 1);
    _lines.value = current;
  }

  void dec(String productId) {
    final current = Map<String, CartLine>.from(_lines.value);
    final line = current[productId];
    if (line == null) return;
    final next = line.quantity - 1;
    if (next <= 0) {
      current.remove(productId);
    } else {
      current[productId] = line.copyWith(quantity: next);
    }
    _lines.value = current;
  }

  void clear() {
    _lines.value = <String, CartLine>{};
  }

  double subtotal() {
    return _lines.value.values.fold<double>(0, (sum, l) => sum + l.product.price * l.quantity);
  }

  List<OrderItem> toOrderItems() {
    return _lines.value.values
        .map(
          (l) => OrderItem(
            productId: l.product.productId,
            productName: l.product.name,
            quantity: l.quantity,
            price: l.product.price,
          ),
        )
        .toList();
  }
}
