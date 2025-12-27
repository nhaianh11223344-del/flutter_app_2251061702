import '../../core/constants.dart';
import '../models/order.dart' as m;
import '../models/order_item.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';

class OrderRepository {
  final _orders = FirestoreService.orders();
  final _products = FirestoreService.products();

  List<m.Order> _sortNewestFirst(Iterable<m.Order> orders) {
    final list = orders.toList();
    list.sort((a, b) => b.orderDate.compareTo(a.orderDate));
    return list;
  }

  Future<String> createOrder({
    required String customerId,
    required List<OrderItem> items,
    required String shippingAddress,
    required String paymentMethod,
    String paymentStatus = 'paid',
    String? note,
    double shippingFee = AppConstants.defaultShippingFee,
  }) async {
    if (items.length < 2) {
      throw ArgumentError('Đơn hàng phải có ít nhất 2 sản phẩm');
    }
    if (shippingAddress.trim().isEmpty) {
      throw ArgumentError('Địa chỉ giao hàng không được rỗng');
    }

    final now = DateTime.now();
    final orderDoc = _orders.doc();

    final subtotal = items.fold<double>(
      0,
      (sum, it) => sum + (it.price * it.quantity),
    );
    final total = subtotal + shippingFee;

    await FirestoreService.db.runTransaction((tx) async {
      // Validate & decrement stock
      for (final item in items) {
        final pRef = _products.doc(item.productId);
        final pSnap = await tx.get(pRef);
        if (!pSnap.exists) {
          throw StateError('Sản phẩm không tồn tại: ${item.productId}');
        }
        final product = Product.fromDoc(pSnap);
        if (!product.isAvailable) {
          throw StateError('Sản phẩm ngừng bán: ${product.name}');
        }
        if (product.stock <= 0 || product.stock < item.quantity) {
          throw StateError('Không đủ tồn kho cho: ${product.name}');
        }
        tx.update(pRef, {'stock': product.stock - item.quantity});
      }

      final order = m.Order(
        orderId: orderDoc.id,
        customerId: customerId,
        items: items,
        subtotal: subtotal,
        shippingFee: shippingFee,
        total: total,
        orderDate: now,
        shippingAddress: shippingAddress,
        status: 'pending',
        paymentMethod: paymentMethod,
        paymentStatus: paymentStatus,
        note: note,
      );

      tx.set(orderDoc, order.toMap());
    });

    return orderDoc.id;
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await FirestoreService.db.runTransaction((tx) async {
      final oRef = _orders.doc(orderId);
      final oSnap = await tx.get(oRef);
      if (!oSnap.exists) throw StateError('Không tìm thấy đơn hàng');

      final order = m.Order.fromDoc(oSnap);

      // If cancel => restore stock
      if (status == 'cancelled' && order.status != 'cancelled') {
        for (final it in order.items) {
          final pRef = _products.doc(it.productId);
          final pSnap = await tx.get(pRef);
          if (!pSnap.exists) continue;
          final product = Product.fromDoc(pSnap);
          tx.update(pRef, {'stock': product.stock + it.quantity});
        }
      }

      tx.update(oRef, {'status': status});
    });
  }

  Future<m.Order?> getOrderById(String orderId) async {
    final doc = await _orders.doc(orderId).get();
    if (!doc.exists) return null;
    return m.Order.fromDoc(doc);
  }

  Future<List<m.Order>> getOrdersByCustomer(String customerId) async {
    // Avoid composite index (where customerId + orderBy orderDate).
    final snap = await _orders.where('customerId', isEqualTo: customerId).get();
    return _sortNewestFirst(snap.docs.map(m.Order.fromDoc));
  }

  Future<List<m.Order>> getOrdersByStatus(String status) async {
    // Avoid composite index (where status + orderBy orderDate).
    final snap = await _orders.where('status', isEqualTo: status).get();
    return _sortNewestFirst(snap.docs.map(m.Order.fromDoc));
  }

  Stream<List<m.Order>> watchOrdersByCustomer(String customerId) {
    // Avoid composite index (where customerId + orderBy orderDate).
    return _orders
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map((snap) => _sortNewestFirst(snap.docs.map(m.Order.fromDoc)));
  }
}
