import 'cart_item.dart';

enum OrderStatus {
  ordered,
  shipped,
  outForDelivery,
  delivered,
}

class Order {
  final String id;
  final double amount;
  final List<CartItem> products;
  final DateTime dateTime;
  final String address;
  final String paymentMethod;
  final OrderStatus status;

  Order({
    required this.id,
    required this.amount,
    required this.products,
    required this.dateTime,
    required this.address,
    required this.paymentMethod,
    this.status = OrderStatus.ordered,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'products': products.map((item) => item.toJson()).toList(),
      'dateTime': dateTime.toIso8601String(),
      'address': address,
      'paymentMethod': paymentMethod,
      'status': status.index,
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      amount: json['amount'],
      products: (json['products'] as List<dynamic>?)
              ?.map((item) => CartItem.fromJson(item))
              .toList() ??
          [],
      dateTime: DateTime.tryParse(json['dateTime'] ?? '') ?? DateTime.now(),
      address: json['address'] ?? '',
      paymentMethod: json['paymentMethod'] ?? '',
      status: OrderStatus.values[json['status'] ?? 0],
    );
  }
}
