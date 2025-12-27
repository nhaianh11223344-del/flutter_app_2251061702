import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/firebase_error_mapper.dart';
import '../../core/formatters.dart';
import '../../core/validators.dart';
import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  final _repo = ProductRepository();

  Future<void> _openEditor({Product? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final brandCtrl = TextEditingController(text: existing?.brand ?? '');
    final priceCtrl = TextEditingController(text: existing == null ? '' : existing.price.toString());
    final stockCtrl = TextEditingController(text: existing == null ? '' : existing.stock.toString());
    final imageCtrl = TextEditingController(text: existing?.imageUrl ?? '');

    String category = existing?.category.isNotEmpty == true
        ? existing!.category
        : (AppConstants.categories.isEmpty ? '' : AppConstants.categories.first);
    bool isAvailable = existing?.isAvailable ?? true;

    final formKey = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setLocalState) {
            return AlertDialog(
              title: Text(existing == null ? 'Thêm sản phẩm' : 'Sửa sản phẩm'),
              content: SizedBox(
                width: 520,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameCtrl,
                          decoration: const InputDecoration(labelText: 'Tên'),
                          validator: requiredField,
                        ),
                        TextFormField(
                          controller: brandCtrl,
                          decoration: const InputDecoration(labelText: 'Hãng/Brand'),
                          validator: requiredField,
                        ),
                        DropdownButtonFormField<String>(
                          value: category.isEmpty ? null : category,
                          decoration: const InputDecoration(labelText: 'Category'),
                          items: AppConstants.categories
                              .map((c) => DropdownMenuItem<String>(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) category = v;
                          },
                          validator: (v) {
                            if ((v ?? '').trim().isEmpty) return 'Chọn category';
                            return null;
                          },
                        ),
                        TextFormField(
                          controller: priceCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Giá'),
                          validator: (v) => doubleField(v, min: 0),
                        ),
                        TextFormField(
                          controller: stockCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Tồn kho'),
                          validator: (v) {
                            final raw = (v ?? '').trim();
                            if (raw.isEmpty) return 'Bắt buộc';
                            final parsed = int.tryParse(raw);
                            if (parsed == null) return 'Phải là số nguyên';
                            if (parsed < 0) return 'Tồn kho >= 0';
                            return null;
                          },
                        ),
                        TextFormField(
                          controller: imageCtrl,
                          decoration: const InputDecoration(labelText: 'Image URL (tuỳ chọn)'),
                        ),
                        TextFormField(
                          controller: descCtrl,
                          decoration: const InputDecoration(labelText: 'Mô tả'),
                          minLines: 2,
                          maxLines: 4,
                          validator: requiredField,
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          value: isAvailable,
                          onChanged: (v) => setLocalState(() => isAvailable = v),
                          title: const Text('Đang bán'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
                ElevatedButton(
                  onPressed: () {
                    if (!(formKey.currentState?.validate() ?? false)) return;
                    Navigator.pop(context, true);
                  },
                  child: const Text('Lưu'),
                ),
              ],
            );
          },
        );
      },
    );

    if (ok != true) return;

    try {
      final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
      final stock = int.tryParse(stockCtrl.text.trim()) ?? 0;

      if (existing == null) {
        final product = Product(
          productId: '',
          name: nameCtrl.text.trim(),
          description: descCtrl.text.trim(),
          price: price,
          category: category,
          brand: brandCtrl.text.trim(),
          stock: stock,
          imageUrl: imageCtrl.text.trim(),
          rating: 5.0,
          isAvailable: isAvailable,
          createdAt: DateTime.now(),
        );
        final id = await _repo.addProduct(product);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Đã thêm sản phẩm. ID: $id')));
      } else {
        final updated = Product(
          productId: existing.productId,
          name: nameCtrl.text.trim(),
          description: descCtrl.text.trim(),
          price: price,
          category: category,
          brand: brandCtrl.text.trim(),
          stock: stock,
          imageUrl: imageCtrl.text.trim(),
          rating: existing.rating,
          isAvailable: isAvailable,
          createdAt: existing.createdAt,
        );
        await _repo.updateProduct(updated);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã cập nhật sản phẩm')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(friendlyFirebaseError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin: Sản phẩm'),
        actions: [
          IconButton(
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add),
            tooltip: 'Thêm sản phẩm',
          ),
        ],
      ),
      body: StreamBuilder<List<Product>>(
        stream: _repo.watchAllProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.active && !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${friendlyFirebaseError(snapshot.error!)}'));
          }

          final products = snapshot.data ?? const [];
          if (products.isEmpty) return const Center(child: Text('Chưa có sản phẩm'));

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final p = products[index];
              return Card(
                child: ListTile(
                  title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text('Giá: ${formatVnd(p.price)} • Tồn: ${p.stock} • ${p.category}'),
                  trailing: IconButton(
                    onPressed: () => _openEditor(existing: p),
                    icon: const Icon(Icons.edit),
                    tooltip: 'Sửa',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
