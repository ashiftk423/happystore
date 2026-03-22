import 'package:flutter/material.dart';
import 'payment_screen.dart';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  int _selectedAddressIndex = 0;

  final List<String> _addresses = [
    'John Doe\n123 Flutter Street, Dart Valley\nTech City, 560001\nPhone: +91 98765 43210',
    'Office Address\n45th Floor, Building A, Cyber Park\nTech City, 560002\nPhone: +91 98765 43210',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select a delivery address'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _addresses.length + 1,
              itemBuilder: (ctx, index) {
                if (index == _addresses.length) {
                  return ListTile(
                    leading: const Icon(Icons.add),
                    title: const Text('Add a new address'),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Add address clicked (Dummy)')),
                      );
                    },
                  );
                }
                return RadioListTile<int>(
                  value: index,
                  groupValue: _selectedAddressIndex,
                  onChanged: (val) {
                    setState(() {
                      _selectedAddressIndex = val!;
                    });
                  },
                  title: Text(
                    _addresses[index],
                    style: const TextStyle(height: 1.5, fontSize: 14),
                  ),
                  activeColor: Colors.teal,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (ctx) => PaymentScreen(
                      selectedAddress: _addresses[_selectedAddressIndex],
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Deliver to this address', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
