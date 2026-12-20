
import 'package:flutter/material.dart';
import '../services/cart_service.dart';

class ProductDetailsScreen extends StatefulWidget {
  final String name;
  final String price;
  final String image;

  const ProductDetailsScreen({
    super.key,
    required this.name,
    required this.price,
    required this.image,
  });

  @override
  State<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState
    extends State<ProductDetailsScreen> {
  int quantity = 1;

  static const Color cream = Color(0xFFFFF8F0);
  static const Color brown = Color(0xFF513B35);
  static const Color pink = Color(0xFFE9B8B8);

  @override
  Widget build(BuildContext context) {
    final double priceValue = double.parse(widget.price);

    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'Product Details',
          style: TextStyle(color: brown),
        ),
        backgroundColor: cream,
        iconTheme: const IconThemeData(color: brown),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.network(
              widget.image,
              height: 280,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 280,
                  color: pink,
                  child: const Icon(
                    Icons.cake,
                    size: 90,
                    color: brown,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 25),
          Text(
            widget.name,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: brown,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${widget.price} OMR',
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: Color(0xFFB47777),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Made fresh with love and carefully selected ingredients. '
                'A delicious treat for every special moment.',
            style: TextStyle(
              fontSize: 15,
              color: brown,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            'Quantity',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: brown,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              IconButton(
                onPressed: () {
                  if (quantity > 1) {
                    setState(() {
                      quantity--;
                    });
                  }
                },
                icon: const Icon(Icons.remove_circle_outline),
                color: brown,
              ),
              Text(
                '$quantity',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    quantity++;
                  });
                },
                icon: const Icon(Icons.add_circle_outline),
                color: brown,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Total: ${(priceValue * quantity).toStringAsFixed(3)} OMR',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: brown,
            ),
          ),
          const SizedBox(height: 25),
          SizedBox(
            height: 55,
            child: ElevatedButton(
              onPressed: () {
                CartService.instance.addProduct(
                  name: widget.name,
                  price: widget.price,
                  image: widget.image,
                  quantity: quantity,
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Added to cart successfully!'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: pink,
                foregroundColor: brown,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                'Add to Cart',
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
