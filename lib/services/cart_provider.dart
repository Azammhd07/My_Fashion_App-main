import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_fashion_app/models/cartt.dart';

class Cart with ChangeNotifier {
  final List<CartItem> _items = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isLoading = false;

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;

  // Calculate total price
  double get totalPrice => _items.fold<double>(0.0, (sum, item) => sum + item.subtotal);

  // Calculate total items
  int get itemCount => _items.fold<int>(0, (sum, item) => sum + item.quantity);

  Cart() {
    _loadCartFromFirestore();
  }

  // Load cart from Firestore for current user
  Future<void> _loadCartFromFirestore() async {
    _isLoading = true;
    notifyListeners();

    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      final doc = await _firestore.collection('cart').doc(uid).get();
      _items.clear();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final itemsList = data['items'] as List<dynamic>? ?? [];

        for (var itemData in itemsList) {
          _items.add(CartItem.fromMap(Map<String, dynamic>.from(itemData as Map)));
        }
      }
    } catch (e) {
      if (kDebugMode) print('Error loading cart: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Save cart to Firestore
  Future<void> _saveCartToFirestore() async {
    try {
      final uid = _auth.currentUser?.uid;
      if (uid == null) return;

      if (_items.isEmpty) {
        await _firestore.collection('cart').doc(uid).delete();
      } else {
        await _firestore.collection('cart').doc(uid).set({
          'items': _items.map((item) => item.toMap()).toList(),
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      if (kDebugMode) print('Error saving cart: $e');
    }
  }

  // Add item to cart (or increase quantity if exists)
  void addItem(CartItem item) {
    final existingIndex = _items.indexWhere((i) => i.productId == item.productId);

    if (existingIndex >= 0) {
      _items[existingIndex].quantity += item.quantity;
    } else {
      _items.add(item);
    }

    _saveCartToFirestore();
    notifyListeners();
  }

  // Increase quantity of item by productId
  void increaseQuantity(String productId) {
    final index = _items.indexWhere((i) => i.productId == productId);
    if (index >= 0) {
      _items[index].quantity++;
      _saveCartToFirestore();
      notifyListeners();
    }
  }

  // Decrease quantity of item by productId
  void decreaseQuantity(String productId) {
    final index = _items.indexWhere((i) => i.productId == productId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      _saveCartToFirestore();
      notifyListeners();
    }
  }

  // Remove item by productId
  void removeItem(String productId) {
    _items.removeWhere((item) => item.productId == productId);
    _saveCartToFirestore();
    notifyListeners();
  }

  // Clear cart
  void clear() {
    _items.clear();
    _saveCartToFirestore();
    notifyListeners();
  }

  // Refresh cart from Firestore
  Future<void> refresh() async {
    await _loadCartFromFirestore();
  }
}
