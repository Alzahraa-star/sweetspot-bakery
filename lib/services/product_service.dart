
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProductService extends ChangeNotifier {
  static final ProductService instance = ProductService._internal();
  ProductService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<Map<String, dynamic>> products = [];

  final List<Map<String, dynamic>> defaultProducts = [
    {
      'name': 'Chocolate Cake',
      'price': '8.500',
      'image':
      'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=500',
    },
    {
      'name': 'Cupcakes',
      'price': '2.500',
      'image':
      'https://images.unsplash.com/photo-1486427944299-d1955d23e34d?w=500',
    },
    {
      'name': 'Cookies',
      'price': '1.500',
      'image':
      'https://images.unsplash.com/photo-1499636136210-6f4ee915583e?w=500',
    },
    {
      'name': 'Fresh Pastries',
      'price': '2.000',
      'image':
      'https://images.unsplash.com/photo-1509440159596-0249088772ff?w=500',
    },
  ];

  Future<bool> _isAdmin() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return false;

    final document =
    await _firestore.collection('Users').doc(user.uid).get();

    return document.exists &&
        document.data()?['role'] == 'admin';
  }

  // Load products from Firestore
  Future<void> loadProducts() async {
    final collection = _firestore.collection('products');
    var snapshot = await collection.get();

    // Only the admin can add default products
    if (snapshot.docs.isEmpty && await _isAdmin()) {
      for (final product in defaultProducts) {
        await collection.add(product);
      }

      snapshot = await collection.get();
    }

    products.clear();

    for (final document in snapshot.docs) {
      products.add({
        'id': document.id,
        ...document.data(),
      });
    }

    notifyListeners();
  }

  // Add a new product
  Future<void> addProduct({
    required String name,
    required String price,
    required String image,
  }) async {
    final document =
    await _firestore.collection('products').add({
      'name': name,
      'price': price,
      'image': image,
    });

    products.add({
      'id': document.id,
      'name': name,
      'price': price,
      'image': image,
    });

    notifyListeners();
  }

  // Update an existing product
  Future<void> updateProduct({
    required int index,
    required String name,
    required String price,
    required String image,
  }) async {
    final productId = products[index]['id'];

    await _firestore.collection('products').doc(productId).update({
      'name': name,
      'price': price,
      'image': image,
    });

    products[index] = {
      'id': productId,
      'name': name,
      'price': price,
      'image': image,
    };

    notifyListeners();
  }

  // Delete a product
  Future<void> deleteProduct(int index) async {
    final productId = products[index]['id'];

    await _firestore.collection('products').doc(productId).delete();

    products.removeAt(index);
    notifyListeners();
  }
}

