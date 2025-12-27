import 'package:flutter/material.dart';

import '../../core/firebase_error_mapper.dart';
import '../../core/formatters.dart';
import '../../data/models/order.dart';
import '../../data/repositories/order_repository.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final _repo = OrderRepository();
  bool _busy = false;

  Future<void> _cancel(Order order) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hủy đơn hàng'),
          content: const Text('Bạn có chắc muốn hủy đơn này?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Không')),
            ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hủy đơn')),
          ],
        );
      },
    );
    if (ok != true) return;

    setState(() => _busy = true);
    try {
      await _repo.updateOrderStatus(order.orderId, 'cancelled');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã hủy đơn')));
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
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết đơn hàng')),
      body: FutureBuilder<Order?>(
        future: _repo.getOrderById(widget.orderId),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Lỗi: ${friendlyFirebaseError(snapshot.error!)}'));
          }
          final order = snapshot.data;
          if (order == null) {
            return const Center(child: Text('Không tìm thấy đơn hàng'));
          }

          final canCancel = order.status == 'pending';

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mã: ${order.orderId}', maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('Ngày: ${order.orderDate}'),
                Text('Trạng thái: ${order.status}'),
                const SizedBox(height: 8),
                Text('Địa chỉ: ${order.shippingAddress}'),
                Text('Thanh toán: ${order.paymentMethod} / ${order.paymentStatus}'),
                if (order.note != null) Text('Ghi chú: ${order.note}'),
                const SizedBox(height: 12),
                Text('Sản phẩm', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Expanded(
                  child: ListView.separated(
                    itemCount: order.items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final it = order.items[index];
                      return ListTile(
                        title: Text(it.productName),
                        subtitle: Text('SL: ${it.quantity}  •  Giá: ${formatVnd(it.price)}'),
                        trailing: Text(formatVnd(it.price * it.quantity)),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Text('Tạm tính: ${formatVnd(order.subtotal)}'),
                Text('Phí ship: ${formatVnd(order.shippingFee)}'),
                Text('Tổng: ${formatVnd(order.total)}', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (canCancel)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _busy ? null : () => _cancel(order),
                      child: _busy ? const CircularProgressIndicator() : const Text('Hủy đơn (pending)'),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
