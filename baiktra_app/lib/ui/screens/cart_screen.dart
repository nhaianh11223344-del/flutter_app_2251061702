import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../core/formatters.dart';
import '../../core/firebase_error_mapper.dart';
import '../../data/repositories/customer_repository.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/services/session_service.dart';
import '../state/cart_store.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _busy = false;

  Future<void> _checkout() async {
    final cart = CartStore.instance;
    final items = cart.toOrderItems();
    if (items.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đơn hàng phải có ít nhất 2 sản phẩm')),
      );
      return;
    }

    final session = SessionService();
    final customerId = await session.getCustomerId();
    if (customerId == null || customerId.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bạn chưa đăng nhập')),
      );
      return;
    }

    String defaultAddress = '';
    try {
      final customer = await CustomerRepository().getCustomerById(customerId);
      defaultAddress = customer == null ? '' : '${customer.address}, ${customer.city}, ${customer.postalCode}';
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyFirebaseError(e))),
      );
      // Still allow user to manually enter shipping address.
      defaultAddress = '';
    }

    String shippingAddress = defaultAddress;
    String paymentMethod = AppConstants.paymentMethods.first;
    String? note;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final addressCtrl = TextEditingController(text: shippingAddress);
        final noteCtrl = TextEditingController(text: note ?? '');
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Xác nhận đặt hàng', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(
                controller: addressCtrl,
                decoration: const InputDecoration(labelText: 'Địa chỉ giao hàng'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: paymentMethod,
                decoration: const InputDecoration(labelText: 'Phương thức thanh toán'),
                items: AppConstants.paymentMethods
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) paymentMethod = v;
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(labelText: 'Ghi chú (tuỳ chọn)'),
              ),
              const SizedBox(height: 12),
              Text('Phí vận chuyển: ${formatVnd(AppConstants.defaultShippingFee)}'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Hủy'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        shippingAddress = addressCtrl.text.trim();
                        note = noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim();
                        Navigator.of(context).pop(true);
                      },
                      child: const Text('Đặt hàng'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    if (ok != true) return;

    setState(() => _busy = true);
    try {
      final orderId = await OrderRepository().createOrder(
        customerId: customerId,
        items: items,
        shippingAddress: shippingAddress,
        paymentMethod: paymentMethod,
        paymentStatus: 'paid',
        note: note,
      );

      cart.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đặt hàng thành công. Mã: $orderId')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(friendlyFirebaseError(e))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartStore.instance;
    return Scaffold(
      appBar: AppBar(title: const Text('Giỏ hàng')),
      body: ValueListenableBuilder(
        valueListenable: cart.listenable,
        builder: (context, lines, _) {
          final list = lines.values.toList();
          if (list.isEmpty) {
            return const Center(child: Text('Giỏ hàng trống'));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final line = list[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(line.product.name, style: Theme.of(context).textTheme.titleMedium),
                                  Text('Giá: ${formatVnd(line.product.price)}'),
                                  Text('Tạm tính: ${formatVnd(line.product.price * line.quantity)}'),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => cart.dec(line.product.productId),
                              icon: const Icon(Icons.remove_circle_outline),
                            ),
                            Text('${line.quantity}'),
                            IconButton(
                              onPressed: () => cart.inc(line.product.productId),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                            IconButton(
                              onPressed: () => cart.remove(line.product.productId),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Tổng tạm tính: ${formatVnd(cart.subtotal())}'),
                    Text('Phí vận chuyển: ${formatVnd(AppConstants.defaultShippingFee)}'),
                    Text(
                      'Tổng cộng: ${formatVnd(cart.subtotal() + AppConstants.defaultShippingFee)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _busy ? null : _checkout,
                      child: _busy ? const CircularProgressIndicator() : const Text('Đặt hàng'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
