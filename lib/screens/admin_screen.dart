
import 'package:flutter/material.dart';
import '../services/product_service.dart';
import 'add_product_screen.dart';
import 'edit_product_screen.dart';
import 'admin_orders_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  static const Color cream = Color(0xFFFFF8F0);
  static const Color brown = Color(0xFF513B35);
  static const Color pink = Color(0xFFE9B8B8);

  Widget buildAdminCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: pink.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: brown, size: 28),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            description,
            style: const TextStyle(color: brown),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: brown,
          size: 18,
        ),
        onTap: onTap,
      ),
    );
  }

  void openProducts(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminProductsScreen(),
      ),
    );
  }

  void openAddProduct(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddProductScreen(),
      ),
    );
  }

  void openOrders(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminOrdersScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: cream,
        iconTheme: const IconThemeData(color: brown),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome, Admin!',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Manage your bakery products and orders.',
              style: TextStyle(fontSize: 15, color: brown),
            ),
            const SizedBox(height: 28),
            const Text(
              'Product Management',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),
            const SizedBox(height: 15),
            buildAdminCard(
              context: context,
              icon: Icons.inventory_2_outlined,
              title: 'View Products',
              description: 'View all bakery products.',
              onTap: () => openProducts(context),
            ),
            buildAdminCard(
              context: context,
              icon: Icons.add_circle_outline,
              title: 'Add Product',
              description: 'Add a new product to the bakery.',
              onTap: () => openAddProduct(context),
            ),
            buildAdminCard(
              context: context,
              icon: Icons.edit_outlined,
              title: 'Update Product',
              description: 'Edit existing product information.',
              onTap: () => openProducts(context),
            ),
            buildAdminCard(
              context: context,
              icon: Icons.delete_outline,
              title: 'Delete Product',
              description: 'Remove a product from the bakery.',
              onTap: () => openProducts(context),
            ),
            const SizedBox(height: 15),
            const Text(
              'Order Management',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),
            const SizedBox(height: 15),
            buildAdminCard(
              context: context,
              icon: Icons.receipt_long_outlined,
              title: 'Manage Orders',
              description: 'View and manage customer orders.',
              onTap: () => openOrders(context),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() =>
      _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  static const Color cream = Color(0xFFFFF8F0);
  static const Color brown = Color(0xFF513B35);
  static const Color pink = Color(0xFFE9B8B8);

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    try {
      await ProductService.instance.loadProducts();

      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = error.toString();
      });
    }
  }

  Future<void> deleteProduct(
      BuildContext context,
      int index,
      String name,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cream,
          title: const Text(
            'Delete Product?',
            style: TextStyle(
              color: brown,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "$name"?',
            style: const TextStyle(color: brown),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: brown),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: pink,
                foregroundColor: brown,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    if (!context.mounted) return;

    try {
      await ProductService.instance.deleteProduct(index);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product deleted successfully!'),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete product: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'All Products',
          style: TextStyle(
            color: brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: cream,
        iconTheme: const IconThemeData(color: brown),
        elevation: 0,
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: brown,
        ),
      )
          : errorMessage != null
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Could not load products.',
              style: TextStyle(
                color: brown,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  isLoading = true;
                  errorMessage = null;
                });
                loadProducts();
              },
              child: const Text('Try Again'),
            ),
          ],
        ),
      )
          : AnimatedBuilder(
        animation: ProductService.instance,
        builder: (context, child) {
          final products =
              ProductService.instance.products;

          if (products.isEmpty) {
            return const Center(
              child: Text(
                'No products available.',
                style: TextStyle(
                  color: brown,
                  fontSize: 18,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius:
                        BorderRadius.circular(12),
                        child: Image.network(
                          product['image'],
                          width: 85,
                          height: 85,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (context, error, stackTrace) {
                            return Container(
                              width: 85,
                              height: 85,
                              color: pink,
                              child: const Icon(
                                Icons.cake,
                                color: brown,
                                size: 35,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Text(
                              product['name'],
                              style: const TextStyle(
                                color: brown,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${product['price']} OMR',
                              style: const TextStyle(
                                color: Color(0xFFB47777),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        EditProductScreen(
                                          index: index,
                                        ),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.edit,
                                size: 17,
                              ),
                              label: const Text('Update'),
                              style:
                              OutlinedButton.styleFrom(
                                foregroundColor: brown,
                                side: const BorderSide(
                                  color: pink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          deleteProduct(
                            context,
                            index,
                            product['name'],
                          );
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        tooltip: 'Delete Product',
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

