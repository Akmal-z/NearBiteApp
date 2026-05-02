import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/food.dart';

class FavoriteService {
  final _firestore = FirebaseFirestore.instance;

  String? get userId => FirebaseAuth.instance.currentUser?.uid;

  // ❤️ Toggle favorite
  Future<void> toggleFavorite(Food food) async {
    if (userId == null) return;

    final docRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(food.id);

    final doc = await docRef.get();

    if (doc.exists) {
      await docRef.delete();
    } else {
      await docRef.set({
        'id': food.id,
        'name': food.name,
        'price': food.price,
        'imageUrl': food.imageUrl,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
  }

  // ❤️ Check favorite (REALTIME)
  Stream<bool> isFavorite(String foodId) {
    if (userId == null) return const Stream.empty();

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(foodId)
        .snapshots()
        .map((doc) => doc.exists);
  }

  // ❤️ Get all favorites
  Stream<QuerySnapshot> getFavorites() {
    if (userId == null) return const Stream.empty();

    return _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .snapshots();
  }
}