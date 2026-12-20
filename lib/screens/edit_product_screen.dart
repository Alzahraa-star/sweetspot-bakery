
import 'package:flutter/material.dart';
import '../services/product_service.dart';

class EditProductScreen extends StatefulWidget {
  final int index;

  const EditProductScreen({
    super.key,
    required this.index,
  });

  @override
  State<EditProductScreen> createState() =>
      _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  static const Color cream = Color(0xFFFFF8F0);
  static const Color brown = Color(0xFF513B35);
  static const Color pink = Color(0xFFE9B8B8);

  final TextEditingController nameController =
  TextEditingController();

  final TextEditingController priceController =
  TextEditingController();

  final TextEditingController imageController =
  TextEditingController();

  @override
  void initState() {
    super.initState();

    final product =
    ProductService.instance.products[widget.index];

    nameController.text = product['name'];
    priceController.text = product['price'];
    imageController.text = product['image'];
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    imageController.dispose();
    super.dispose();
  }

  void resetFields() {
    nameController.clear();
    priceController.clear();
    imageController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All fields have been reset.'),
      ),
    );
  }

  void updateProduct() {
    final name = nameController.text.trim();
    final priceText = priceController.text.trim();
    final image = imageController.text.trim();

    if (name.isEmpty || priceText.isEmpty || image.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all fields.'),
        ),
      );
      return;
    }

    final price = double.tryParse(priceText);

    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid price.'),
        ),
      );
      return;
    }

    ProductService.instance.updateProduct(
      index: widget.index,
      name: name,
      price: price.toStringAsFixed(3),
      image: image,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Product updated successfully!'),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        title: const Text(
          'Edit Product',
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
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.edit,
              size: 75,
              color: pink,
            ),
            const SizedBox(height: 15),
            const Text(
              'Update Product Information',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: brown,
              ),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: 'Product Name',
                prefixIcon: const Icon(Icons.cake_outlined),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Price (OMR)',
                prefixIcon: const Icon(Icons.payments_outlined),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: imageController,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: 'Image URL',
                prefixIcon: const Icon(Icons.image_outlined),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 30),

            SizedBox(
              height: 55,
              child: ElevatedButton(
                onPressed: updateProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: pink,
                  foregroundColor: brown,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'Save Changes',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 55,
              child: OutlinedButton(
                onPressed: resetFields,
                style: OutlinedButton.styleFrom(
                  foregroundColor: brown,
                  side: const BorderSide(color: brown),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'Reset',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


