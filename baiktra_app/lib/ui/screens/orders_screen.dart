import 'package:flutter/material.dart';

import '../../core/firebase_error_mapper.dart';
import '../../core/formatters.dart';
import '../../data/models/order.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/services/session_service.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _repo = OrderRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đơn hàng')),
      body: FutureBuilder<String?>(
        future: SessionService().getCustomerId(),
        builder: (context, sessionSnap) {
          final customerId = sessionSnap.data;
          if (sessionSnap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (customerId == null || customerId.isEmpty) {
            return const Center(child: Text('Bạn chưa đăng nhập'));
          }

          return StreamBuilder<List<Order>>(
            stream: _repo.watchOrdersByCustomer(customerId),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.active && !snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Lỗi: ${friendlyFirebaseError(snapshot.error!)}'));
              }
              final orders = snapshot.data ?? const [];
              if (orders.isEmpty) {
                return const Center(child: Text('Chưa có đơn hàng'));
              }

              return ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final o = orders[index];
                  return InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.orderId)),
                      );
                    },
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Mã: ${o.orderId}', maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('Ngày: ${o.orderDate}'),
                            Text('Tổng: ${formatVnd(o.total)}'),
                            Text('Trạng thái: ${o.status}'),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
