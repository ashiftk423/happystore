import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item.dart';
import '../models/order.dart';

class OrdersProvider with ChangeNotifier {
  List<Order> _orders = [];
  String? userId;

  void update(String? newUserId) {
    if (userId == newUserId) return;
    userId = newUserId;
    _orders = [];
    if (userId != null) {
      _loadOrders();
    } else {
      notifyListeners();
    }
  }

  Future<void> _loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final ordersJson = prefs.getString('orders_$userId');
    if (ordersJson != null) {
      final List<dynamic> ordersList = json.decode(ordersJson);
      _orders = ordersList.map((item) => Order.fromJson(item)).toList();
      notifyListeners();
    }
  }

  Future<void> _saveOrders() async {
    if (userId == null) return;
    final prefs = await SharedPreferences.getInstance();
    final ordersList = _orders.map((order) => order.toJson()).toList();
    await prefs.setString('orders_$userId', json.encode(ordersList));
  }

  List<Order> get orders {
    return [..._orders];
  }

  void addOrder(List<CartItem> cartProducts, double total, String address, String paymentMethod) {
    _orders.insert(
      0,
      Order(
        id: DateTime.now().toString(),
        amount: total,
        dateTime: DateTime.now(),
        products: cartProducts,
        address: address,
        paymentMethod: paymentMethod,
        status: _orders.isEmpty ? OrderStatus.ordered : OrderStatus.shipped,
      ),
    );
    _saveOrders();
    notifyListeners();
  }
}
