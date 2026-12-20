
import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../services/order_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  static const Color cream = Color(0xFFFFF8F0);
  static const Color brown = Color(0xFF513B35);
  static const Color pink = Color(0xFFE9B8B8);

  final TextEditingController nameController =
  TextEditingController();
  final TextEditingController phoneController =
  TextEditingController();
  final TextEditingController addressController =
  TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> confirmOrder() async {
    if (isLoading) return;

    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields.'),
        ),
      );
      return;
    }

    final cart = CartService.instance;

    if (cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your cart is empty.'),
        ),
      );
      return;
    }

    final total = cart.totalPrice;

    final orderItems = cart.items.map((item) {
      return Map<String, dynamic>.from(item);
    }).toList();

    setState(() {
      isLoading = true;
    });

    try {
      await OrderService.instance.addOrder(
        customerName: nameController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        items: orderItems,
        total: total,
      );

      if (!mounted) return;

      cart.clearCart();

      setState(() {
        isLoading = false;
      });

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: cream,
          title: const Text(
            'Order Confirmed!',
            style: TextStyle(
              color: brown,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Thank you, ${nameController.text.trim()}!\n\n'
                'Your order has been placed successfully.\n'
                'Total: ${total.toStringAsFixed(3)} OMR',
            style: const TextStyle(color: brown),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.popUntil(
                  context,
                      (route) => route.isFirst,
                );
              },
              child: const Text(
                'Back to Home',
                style: TextStyle(color: brown),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to save order. Please try again.\n$e',
          ),
        ),
      );
    } finally {
      if (mounted && isLoading) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: cream,
        iconTheme: const IconThemeData(color: brown),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(
            Icons.shopping_bag_outlined,
            size: 65,
            color: pink,
          ),
          const SizedBox(height: 15),
          const Text(
            'Complete Your Order',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: brown,
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            'Customer Information',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: brown,
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: nameController,
            decoration: InputDecoration(
              labelText: 'Full Name',
              prefixIcon: const Icon(Icons.person_outline),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'Phone Number',
              prefixIcon: const Icon(Icons.phone_outlined),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: addressController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Delivery Address',
              prefixIcon: const Icon(Icons.location_on_outlined),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: brown,
            ),
          ),
          const SizedBox(height: 15),
          ...cart.items.map((item) {
            final itemTotal =
                double.parse(item['price']) * item['quantity'];

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${item['name']} x ${item['quantity']}',
                      style: const TextStyle(color: brown),
                    ),
                  ),
                  Text(
                    '${itemTotal.toStringAsFixed(3)} OMR',
                    style: const TextStyle(
                      color: brown,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }),
          const Divider(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: brown,
                ),
              ),
              Text(
                '${cart.totalPrice.toStringAsFixed(3)} OMR',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: brown,
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: isLoading ? null : confirmOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: pink,
                foregroundColor: brown,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(
                color: brown,
              )
                  : const Text(
                'Confirm Order',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


