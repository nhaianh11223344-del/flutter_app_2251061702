import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../data/models/product.dart';
import '../state/cart_store.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final outOfStock = product.stock <= 0 || !product.isAvailable;
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CartScreen())),
            icon: const Icon(Icons.shopping_cart),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (product.imageUrl.trim().isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  product.imageUrl,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(height: 200, child: Center(child: Icon(Icons.broken_image))),
                ),
              ),
            const SizedBox(height: 12),
            Text(product.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text('Giá: ${formatVnd(product.price)}'),
            Text('Rating: ${product.rating.toStringAsFixed(1)} / 5.0'),
            Text('Brand: ${product.brand}'),
            Text('Category: ${product.category}'),
            Text('Tồn kho: ${product.stock}'),
            const SizedBox(height: 12),
            Text('Mô tả', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(product.description),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: outOfStock
                    ? null
                    : () {
                        CartStore.instance.add(product);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Đã thêm vào giỏ hàng')),
                        );
                      },
                child: Text(outOfStock ? 'Hết hàng' : 'Thêm vào giỏ hàng'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
