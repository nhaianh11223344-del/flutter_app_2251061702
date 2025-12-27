import '../../core/constants.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';

class ProductRepository {
  final _col = FirestoreService.products();

  Future<String> addProduct(Product product) async {
    final doc = _col.doc();
    await doc.set(product.toMap());
    return doc.id;
  }

  Future<Product?> getProductById(String productId) async {
    final doc = await _col.doc(productId).get();
    if (!doc.exists) return null;
    return Product.fromDoc(doc);
  }

  Future<List<Product>> getAllProducts() async {
    final snap = await _col.orderBy('createdAt', descending: true).get();
    return snap.docs.map(Product.fromDoc).toList();
  }

  /// Simple client-side search across name/description/brand.
  Future<List<Product>> searchProducts(String keyword) async {
    final q = keyword.trim().toLowerCase();
    if (q.isEmpty) return getAllProducts();
    final all = await getAllProducts();
    return all.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q);
    }).toList();
  }

  Future<List<Product>> filterProductsByCategory(String category) async {
    if (!AppConstants.categories.contains(category)) return getAllProducts();
    final snap = await _col.where('category', isEqualTo: category).get();
    return snap.docs.map(Product.fromDoc).toList();
  }

  Future<void> updateProduct(Product product) async {
    await _col.doc(product.productId).update(product.toMap());
  }

  Stream<List<Product>> watchAllProducts() {
    return _col.orderBy('createdAt', descending: true).snapshots().map(
          (snap) => snap.docs.map(Product.fromDoc).toList(),
        );
  }
}
