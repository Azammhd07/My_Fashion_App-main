import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_fashion_app/models/cartt.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Create and save order to Firestore
  Future<bool> placeOrder({
    required List<CartItem> items,
    required double totalPrice,
    required String fullName,
    required String deliveryAddress,
    required String phoneNumber,
    required String orderNotes,
  }) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw FirebaseAuthException(code: 'not-authenticated', message: 'User not authenticated');
    }

    if (items.isEmpty) {
      throw Exception('Cart is empty');
    }

    final orderId = _firestore.collection('orders').doc().id;
    final orderData = {
      'orderId': orderId,
      'userId': uid,
      'userEmail': _auth.currentUser?.email,
      'fullName': fullName,
      'deliveryAddress': deliveryAddress,
      'phoneNumber': phoneNumber,
      'orderNotes': orderNotes,
      'items': items.map((item) {
        return {
          'productId': item.productId,
          'name': item.name,
          'price': item.price,
          'image': item.image,
          'quantity': item.quantity,
          'subtotal': item.subtotal,
        };
      }).toList(),
      'totalPrice': totalPrice,
      'orderDate': FieldValue.serverTimestamp(),
      'status': 'pending',
    };

    final orderRef = _firestore.collection('orders').doc(orderId);
    const int maxAttempts = 2;

    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        debugPrint('OrderService.placeOrder attempt $attempt saving order $orderId for user $uid');
        await orderRef.set(orderData).timeout(
              const Duration(seconds: 10),
              onTimeout: () {
                throw FirebaseException(
                  plugin: 'cloud_firestore',
                  code: 'timeout',
                  message: 'Order creation timed out',
                );
              },
            );
        debugPrint('OrderService.placeOrder: order $orderId saved successfully');
        return true;
      } on TimeoutException catch (e) {
        debugPrint('OrderService.placeOrder timeout attempt $attempt: $e');
        if (attempt >= maxAttempts) {
          throw FirebaseException(
            plugin: 'cloud_firestore',
            code: 'timeout',
            message: 'Order creation timed out after $attempt attempts',
          );
        }
        await Future.delayed(const Duration(seconds: 2));
      } on FirebaseException catch (e) {
        debugPrint('OrderService.placeOrder FirebaseException attempt $attempt: ${e.code} ${e.message}');
        if (attempt >= maxAttempts || !_isRetryableFirestoreError(e)) {
          rethrow;
        }
        await Future.delayed(const Duration(seconds: 2));
      } catch (e, st) {
        debugPrint('OrderService.placeOrder unexpected error: $e');
        debugPrint(st.toString());
        rethrow;
      }
    }

    return false;
  }

  bool _isRetryableFirestoreError(FirebaseException exception) {
    return <String>{
      'timeout',
      'unavailable',
      'aborted',
      'internal',
      'deadline-exceeded',
      'network-request-failed',
    }.contains(exception.code);
  }

  // Get orders for current user
  Future<List<Map<String, dynamic>>> getUserOrders() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return [];

      final snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: uid)
          .orderBy('orderDate', descending: true)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      debugPrint('Error fetching orders: $e');
      return [];
    }
  }

  // Get order by ID
  Future<Map<String, dynamic>?> getOrder(String orderId) async {
    try {
      final doc = await _firestore.collection('orders').doc(orderId).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      debugPrint('Error fetching order: $e');
      return null;
    }
  }

  // Stream user's orders for real-time updates
  Stream<List<Map<String, dynamic>>> getUserOrdersStream() {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        return Stream.value([]);
      }

      return _firestore
          .collection('orders')
          .where('userId', isEqualTo: uid)
          .orderBy('orderDate', descending: true)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs.map((doc) => doc.data()).toList();
          });
    } catch (e) {
      debugPrint('Error streaming orders: $e');
      return Stream.value([]);
    }
  }
}
