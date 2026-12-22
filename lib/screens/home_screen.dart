
import 'package:flutter/material.dart';
import 'product_details_screen.dart';
import 'cart_screen.dart';
import '../services/product_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const Color cream = Color(0xFFFFF8F0);
  static const Color brown = Color(0xFF513B35);
  static const Color pink = Color(0xFFE9B8B8);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = 'Could not load products. Please try again.';
      });
    }
  }

  IconData getCategoryIcon(String name) {
    final lowerName = name.toLowerCase();

    if (lowerName.contains('cake')) return Icons.cake;
    if (lowerName.contains('cupcake')) return Icons.cake_outlined;
    if (lowerName.contains('cookie')) return Icons.cookie_outlined;
    if (lowerName.contains('pastr')) return Icons.bakery_dining;

    return Icons.bakery_dining;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HomeScreen.cream,
      appBar: AppBar(
        backgroundColor: HomeScreen.cream,
        elevation: 0,
        title: const Text(
          'SweetSpot Bakery',
          style: TextStyle(
            color: HomeScreen.brown,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.shopping_bag_outlined,
              color: HomeScreen.brown,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CartScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Welcome to SweetSpot!',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: HomeScreen.brown,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Freshly baked happiness every day.',
            style: TextStyle(
              color: HomeScreen.brown,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Our Categories',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: HomeScreen.brown,
            ),
          ),
          const SizedBox(height: 12),

          AnimatedBuilder(
            animation: ProductService.instance,
            builder: (context, child) {
              final products = ProductService.instance.products;

              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: products.map((product) {
                  final name = product['name']?.toString() ?? 'Product';

                  return _category(
                    name,
                    getCategoryIcon(name),
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 28),
          const Text(
            'Popular Treats',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: HomeScreen.brown,
            ),
          ),
          const SizedBox(height: 15),

          AnimatedBuilder(
            animation: ProductService.instance,
            builder: (context, child) {
              final products = ProductService.instance.products;

              if (isLoading) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: CircularProgressIndicator(
                      color: HomeScreen.pink,
                    ),
                  ),
                );
              }

              if (errorMessage != null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Column(
                      children: [
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: HomeScreen.brown,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              isLoading = true;
                            });
                            loadProducts();
                          },
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (products.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(30),
                    child: Text(
                      'No products available.',
                      style: TextStyle(
                        color: HomeScreen.brown,
                        fontSize: 17,
                      ),
                    ),
                  ),
                );
              }

              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: products.length,
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 0.70,
                ),
                itemBuilder: (context, index) {
                  final product = products[index];

                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProductDetailsScreen(
                            name: product['name'],
                            price: product['price'],
                            image: product['image'],
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(18),
                              ),
                              child: Image.network(
                                product['image'],
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(
                                    child: Icon(
                                      Icons.cake,
                                      size: 55,
                                      color: HomeScreen.pink,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product['name'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: HomeScreen.brown,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${product['price']} OMR',
                                  style: const TextStyle(
                                    color: Color(0xFFB47777),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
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
        ],
      ),
    );
  }

  Widget _category(String name, IconData icon) {
    return Chip(
      avatar: Icon(icon, color: HomeScreen.brown),
      label: Text(name),
      backgroundColor: HomeScreen.pink,
      labelStyle: const TextStyle(color: HomeScreen.brown),
    );
  }
}

