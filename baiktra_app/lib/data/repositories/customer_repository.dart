import '../models/customer.dart';
import '../services/firestore_service.dart';

class CustomerRepository {
  final _col = FirestoreService.customers();
  final _orders = FirestoreService.orders();

  Future<String> addCustomer(Customer customer) async {
    final doc = _col.doc();
    await doc.set(customer.toMap());
    return doc.id;
  }

  Future<Customer?> getCustomerById(String customerId) async {
    final doc = await _col.doc(customerId).get();
    if (!doc.exists) return null;
    return Customer.fromDoc(doc);
  }

  Future<List<Customer>> getAllCustomers() async {
    final snap = await _col.orderBy('createdAt', descending: true).get();
    return snap.docs.map(Customer.fromDoc).toList();
  }

  Future<Customer?> getCustomerByEmail(String email) async {
    final snap = await _col.where('email', isEqualTo: email.trim()).limit(1).get();
    if (snap.docs.isEmpty) return null;
    return Customer.fromDoc(snap.docs.first);
  }

  Future<void> updateCustomer(Customer customer) async {
    await _col.doc(customer.customerId).update(customer.toMap());
  }

  /// Delete only if customer has no "in-progress" orders.
  /// In-progress: pending/confirmed/processing/shipped
  Future<void> deleteCustomer(String customerId) async {
    final inProgress = await _orders
        .where('customerId', isEqualTo: customerId)
        .where('status', whereIn: const ['pending', 'confirmed', 'processing', 'shipped'])
        .limit(1)
        .get();

    if (inProgress.docs.isNotEmpty) {
      throw StateError('Không thể xóa: khách hàng đang có đơn hàng đang xử lý');
    }

    await _col.doc(customerId).delete();
  }
}
