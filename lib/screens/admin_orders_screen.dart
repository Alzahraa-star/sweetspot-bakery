
import 'package:flutter/material.dart';
import '../services/order_service.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() =>
      _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  static const Color cream = Color(0xFFFFF8F0);
  static const Color pink = Color(0xFFE9B8B8);
  static const Color brown = Color(0xFF795548);

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  Future<void> loadOrders() async {
    try {
      await OrderService.instance.loadAllOrdersForAdmin();

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> changeStatus(int index, String status) async {
    try {
      await OrderService.instance.updateOrderStatus(index, status);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order status updated successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update order: $e')),
      );
    }
  }

  Future<void> deleteOrder(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Order'),
        content: const Text(
          'Are you sure you want to delete this order?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await OrderService.instance.deleteOrder(index);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order deleted successfully!'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete order: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'Manage Orders',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: pink,
        iconTheme: const IconThemeData(color: brown),
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(color: brown),
      )
          : errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 40,
              ),
              const SizedBox(height: 12),
              Text(
                'Failed to load orders:\n$errorMessage',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    isLoading = true;
                    errorMessage = null;
                  });
                  loadOrders();
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      )
          : AnimatedBuilder(
        animation: OrderService.instance,
        builder: (context, child) {
          final orders = OrderService.instance.orders;

          if (orders.isEmpty) {
            return const Center(
              child: Text(
                'No orders available yet.',
                style: TextStyle(
                  fontSize: 16,
                  color: brown,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];

              final items = (order['items'] as List)
                  .map((item) =>
              Map<String, dynamic>.from(item))
                  .toList();

              final total =
              (order['total'] as num).toDouble();

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${index + 1}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: brown,
                        ),
                      ),
                      const Divider(),

                      Text(
                        'Customer: ${order['customerName']}',
                      ),
                      Text('Phone: ${order['phone']}'),
                      Text('Address: ${order['address']}'),

                      const SizedBox(height: 12),

                      const Text(
                        'Ordered Products:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: brown,
                        ),
                      ),

                      ...items.map((item) {
                        return Padding(
                          padding:
                          const EdgeInsets.symmetric(
                            vertical: 4,
                          ),
                          child: Text(
                            '${item['name']} x ${item['quantity']}',
                          ),
                        );
                      }),

                      const Divider(),

                      Text(
                        'Total: ${total.toStringAsFixed(3)} OMR',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: brown,
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        'Update Status:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: brown,
                        ),
                      ),

                      DropdownButton<String>(
                        value: [
                          'Pending',
                          'Preparing',
                          'Completed',
                        ].contains(order['status'])
                            ? order['status']
                            : 'Pending',
                        isExpanded: true,
                        items: const [
                          DropdownMenuItem(
                            value: 'Pending',
                            child: Text('Pending'),
                          ),
                          DropdownMenuItem(
                            value: 'Preparing',
                            child: Text('Preparing'),
                          ),
                          DropdownMenuItem(
                            value: 'Completed',
                            child: Text('Completed'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            changeStatus(index, value);
                          }
                        },
                      ),

                      const SizedBox(height: 8),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              deleteOrder(index),
                          icon: const Icon(Icons.delete),
                          label: const Text('Delete Order'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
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


