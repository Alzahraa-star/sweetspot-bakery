
import 'package:flutter/material.dart';

class CartService extends ChangeNotifier {
  static final CartService instance = CartService._internal();

  CartService._internal();

  final List<Map<String, dynamic>> items = [];

  void addProduct({
    required String name,
    required String price,
    required String image,
    required int quantity,
  }) {
    final index = items.indexWhere(
          (item) => item['name'] == name,
    );

    if (index != -1) {
      items[index]['quantity'] += quantity;
    } else {
      items.add({
        'name': name,
        'price': price,
        'image': image,
        'quantity': quantity,
      });
    }

    notifyListeners();
  }

  void increaseQuantity(int index) {
    items[index]['quantity']++;
    notifyListeners();
  }

  void decreaseQuantity(int index) {
    if (items[index]['quantity'] > 1) {
      items[index]['quantity']--;
    }
    notifyListeners();
  }

  void removeProduct(int index) {
    items.removeAt(index);
    notifyListeners();
  }

  void clearCart() {
    items.clear();
    notifyListeners();
  }

  double get totalPrice {
    double total = 0;

    for (var item in items) {
      total += double.parse(item['price']) * item['quantity'];
    }

    return total;
  }
}

