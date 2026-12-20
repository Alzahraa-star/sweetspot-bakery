
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderService extends ChangeNotifier {
  static final OrderService instance = OrderService._internal();

  OrderService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final List<Map<String, dynamic>> orders = [];

  // Convert Firestore documents into order data
  void _loadOrderData(QuerySnapshot<Map<String, dynamic>> snapshot) {
    orders.clear();

    for (var doc in snapshot.docs) {
      final data = doc.data();

      orders.add({
        'id': doc.id,
        'userId': data['userId'] ?? '',
        'customerName': data['customerName'] ?? '',
        'phone': data['phone'] ?? '',
        'address': data['address'] ?? '',
        'items': List<Map<String, dynamic>>.from(
          (data['items'] ?? []).map(
                (item) => Map<String, dynamic>.from(item),
          ),
        ),
        'total': (data['total'] ?? 0).toDouble(),
        'status': data['status'] ?? 'Pending',
      });
    }

    notifyListeners();
  }

  // Load orders belonging to the current customer
  Future<void> loadOrders() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final snapshot = await _firestore
        .collection('orders')
        .where('userId', isEqualTo: user.uid)
        .get();

    _loadOrderData(snapshot);
  }

  // Load all orders for the admin
  Future<void> loadAllOrdersForAdmin() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please login first.');
    }

    final userDocument = await _firestore
        .collection('Users')
        .doc(user.uid)
        .get();

    final isAdmin = userDocument.exists &&
        userDocument.data()?['role'] == 'admin';

    if (!isAdmin) {
      throw Exception('Access denied. Admin only.');
    }

    final snapshot = await _firestore
        .collection('orders')
        .get();

    _loadOrderData(snapshot);
  }

  // Add a new order
  Future<void> addOrder({
    required String customerName,
    required String phone,
    required String address,
    required List<Map<String, dynamic>> items,
    required double total,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Please login before placing an order.');
    }

    final orderData = {
      'userId': user.uid,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'items': items,
      'total': total,
      'status': 'Pending',
      'createdAt': FieldValue.serverTimestamp(),
    };

    final docRef =
    await _firestore.collection('orders').add(orderData);

    orders.add({
      'id': docRef.id,
      ...orderData,
    });

    notifyListeners();
  }

  // Update order status
  Future<void> updateOrderStatus(
      int index,
      String status,
      ) async {
    final orderId = orders[index]['id'];

    await _firestore
        .collection('orders')
        .doc(orderId)
        .update({'status': status});

    orders[index]['status'] = status;

    notifyListeners();
  }

  // Delete an order
  Future<void> deleteOrder(int index) async {
    final orderId = orders[index]['id'];

    await _firestore
        .collection('orders')
        .doc(orderId)
        .delete();

    orders.removeAt(index);

    notifyListeners();
  }
}


