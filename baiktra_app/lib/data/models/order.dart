import 'package:cloud_firestore/cloud_firestore.dart';

import 'order_item.dart';

class Order {
  final String orderId;
  final String customerId;
  final List<OrderItem> items;
  final double subtotal;
  final double shippingFee;
  final double total;
  final DateTime orderDate;
  final String shippingAddress;
  final String status;
  final String paymentMethod;
  final String paymentStatus;
  final String? note;

  const Order({
    required this.orderId,
    required this.customerId,
    required this.items,
    required this.subtotal,
    required this.shippingFee,
    required this.total,
    required this.orderDate,
    required this.shippingAddress,
    required this.status,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'customerId': customerId,
      'items': items.map((e) => e.toMap()).toList(),
      'subtotal': subtotal,
      'shippingFee': shippingFee,
      'total': total,
      'orderDate': Timestamp.fromDate(orderDate),
      'shippingAddress': shippingAddress,
      'status': status,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'note': note,
    };
  }

  static Order fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final rawItems = (data['items'] as List?) ?? const [];
    final items = rawItems
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .map(OrderItem.fromMap)
        .toList();

    return Order(
      orderId: doc.id,
      customerId: (data['customerId'] ?? '') as String,
      items: items,
      subtotal: _toDouble(data['subtotal']) ?? 0,
      shippingFee: _toDouble(data['shippingFee']) ?? 0,
      total: _toDouble(data['total']) ?? 0,
      orderDate: _tsToDate(data['orderDate']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      shippingAddress: (data['shippingAddress'] ?? '') as String,
      status: (data['status'] ?? 'pending') as String,
      paymentMethod: (data['paymentMethod'] ?? 'cash') as String,
      paymentStatus: (data['paymentStatus'] ?? 'paid') as String,
      note: data['note'] as String?,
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
