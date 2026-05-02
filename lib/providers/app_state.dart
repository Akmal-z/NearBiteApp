import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/food.dart';
import '../models/order.dart' as myorder;
import '../database/db_helper.dart';

class AppState extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

String username = "User123";

void setUsername(String name) {
  username = name;
  notifyListeners();
}

  // ✅ MAIN USER (USED EVERYWHERE)
  String? user;
  String? role;

  bool get isLoggedIn => user != null;

  // 🔥 ADD THIS (FIX YOUR ERROR)
  void setUser(String newUser) {
    user = newUser;
    notifyListeners();
  }

  // ================= CART =================

  List<Food> cart = [];
  List<myorder.Order> orders = [];

  // ================= AUTH =================

  Future<String?> login(String email, String password) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        return "Please fill all fields";
      }

      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      user = userCredential.user?.email;

      final doc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      final data = doc.data();
      role = (data != null && data['role'] != null)
          ? data['role'] as String
          : 'user';

      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<String?> register(String email, String password) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        return "Please fill all fields";
      }

      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      user = userCredential.user?.email;

      await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({
        'email': email,
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
      });

      role = 'user';

      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  Future<void> logout() async {
    await _auth.signOut();

    user = null;
    role = null;
    cart.clear();
    orders.clear();

    notifyListeners();
  }

  // ================= CART =================

  void increaseQuantity(Food food) {
    final index = cart.indexWhere((item) => item.id == food.id);

    if (index != -1) {
      cart[index].quantity++;
    } else {
      cart.add(food.copyWith(quantity: 1));
    }

    notifyListeners();
  }

  void decreaseQuantity(Food food) {
    final index = cart.indexWhere((item) => item.id == food.id);

    if (index != -1) {
      if (cart[index].quantity > 1) {
        cart[index].quantity--;
      } else {
        cart.removeAt(index);
      }
    }

    notifyListeners();
  }

  void removeFromCart(Food food) {
    cart.removeWhere((item) => item.id == food.id);
    notifyListeners();
  }

  int getQuantity(Food food) {
    final index = cart.indexWhere((item) => item.id == food.id);
    return index != -1 ? cart[index].quantity : 0;
  }

  double get totalPrice {
    return cart.fold(
      0,
      (sum, item) => sum + (item.price * item.quantity),
    );
  }

  double get total => totalPrice;

  // ================= ORDER =================

  Future<void> confirmOrder() async {
    if (cart.isEmpty) return;

    final orderId = DateTime.now().toString();

    final orderData = {
      'id': orderId,
      'user': user ?? "guest",
      'items': cart.map((e) => {
            'name': e.name,
            'price': e.price,
            'quantity': e.quantity,
          }).toList(),
      'total': totalPrice,
      'status': "Preparing",
      'createdAt': FieldValue.serverTimestamp(),
    };

    await _firestore.collection('orders').add(orderData);

    await DBHelper.insertOrder({
      'id': orderId,
      'total': totalPrice,
      'date': DateTime.now().toIso8601String(),
      'status': "Preparing",
    });

    orders.insert(
      0,
      myorder.Order(
        id: orderId,
        total: totalPrice,
        date: DateTime.now(),
        status: "Preparing",
      ),
    );

    cart.clear();
    notifyListeners();
  }

  // ================= LOAD ORDERS =================

  Future<void> loadOrders() async {
    final data = await DBHelper.getOrders();

    orders = data.map((order) {
      return myorder.Order(
        id: order['id'] as String,
        total: (order['total'] as num).toDouble(),
        date: DateTime.parse(order['date'] as String),
        status: order['status'] as String,
      );
    }).toList();

    notifyListeners();
  }
}