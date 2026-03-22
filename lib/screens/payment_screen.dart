import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/orders_provider.dart';

class PaymentScreen extends StatefulWidget {
  final String selectedAddress;

  const PaymentScreen({super.key, required this.selectedAddress});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedPaymentBase = 'UPI';

  final List<String> _paymentMethods = [
    'UPI (Google Pay, PhonePe, Paytm)',
    'Credit/Debit/ATM Card',
    'Net Banking',
    'Cash on Delivery/Pay on Delivery',
  ];

  @override
  Widget build(BuildContext context) {
    var cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select a payment method'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _paymentMethods.length,
              itemBuilder: (ctx, index) {
                return RadioListTile<String>(
                  value: _paymentMethods[index],
                  groupValue: _selectedPaymentBase,
                  onChanged: (val) {
                    setState(() {
                      _selectedPaymentBase = val!;
                    });
                  },
                  title: Text(_paymentMethods[index]),
                  activeColor: Colors.teal,
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.grey.withAlpha(51), blurRadius: 4, offset: const Offset(0, -2))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Order Total:', style: TextStyle(fontSize: 16)),
                    Text(
                      '₹${cart.totalAmount.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (cart.items.isEmpty) return;

                      // 1. Create Order
                      context.read<OrdersProvider>().addOrder(
                            cart.items.values.toList(),
                            cart.totalAmount,
                            widget.selectedAddress,
                            _selectedPaymentBase,
                          );

                      // 2. Clear Cart
                      context.read<CartProvider>().clear();

                      // 3. Show Success & pop
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.check_circle, color: Colors.green, size: 60),
                              const SizedBox(height: 16),
                              const Text('Order Confirmed!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              const Text('Thank you for shopping with Happy Store.\nYour order is being processed.', textAlign: TextAlign.center),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  Navigator.of(context).popUntil((route) => route.isFirst);
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                                child: const Text('Continue Shopping'),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Place Your Order', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
