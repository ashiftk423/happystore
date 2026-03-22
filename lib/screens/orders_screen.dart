import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/order.dart';
import '../providers/orders_provider.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var ordersData = context.watch<OrdersProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Orders'),
      ),
      body: ordersData.orders.isEmpty
          ? const Center(child: Text('No orders found.', style: TextStyle(fontSize: 18)))
          : ListView.builder(
              itemCount: ordersData.orders.length,
              itemBuilder: (ctx, i) {
                var order = ordersData.orders[i];
                return _buildOrderItem(order);
              },
            ),
    );
  }

  Widget _buildOrderItem(Order order) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order.id.substring(0, 8)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('₹${order.amount.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Text('Placed on: ${order.dateTime.toLocal().toString().split(' ')[0]}',
                style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const Divider(height: 24),
            // Delivery Status Stepper
            _buildDeliveryStatusIndicator(order.status),
            const Divider(height: 24),
            // Items Preview
            ...order.products.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.network(item.product.imageUrl, width: 40, height: 40, fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.image, size: 40, color: Colors.grey)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.product.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text('Qty: ${item.quantity}', style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryStatusIndicator(OrderStatus currentStatus) {
    int currentStep = OrderStatus.values.indexOf(currentStatus);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(4, (index) {
        bool isActive = index <= currentStep;
        String label = _getStatusLabel(OrderStatus.values[index]);
        return Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isActive ? Colors.green : Colors.grey[300],
                shape: BoxShape.circle,
              ),
              child: isActive ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 10, color: isActive ? Colors.green : Colors.grey)),
          ],
        );
      }),
    );
  }

  String _getStatusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.ordered:
        return 'Ordered';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.outForDelivery:
        return 'Out for Delivery';
      case OrderStatus.delivered:
        return 'Delivered';
    }
  }
}
