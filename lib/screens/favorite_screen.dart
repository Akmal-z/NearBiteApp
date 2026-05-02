import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../services/favorite_service.dart';
import '../providers/app_state.dart';
import '../models/food.dart';
import 'cart_screen.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoriteService = FavoriteService();
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      appBar: AppBar(
        title: const Text("My Favorites ❤️"),
        backgroundColor: Colors.green,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: favoriteService.getFavorites(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text("No favorites yet 😢"),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data =
                  docs[index].data() as Map<String, dynamic>;

              // 🔥 Convert Firebase data → Food object
              final food = Food(
                id: data['id'],
                name: data['name'],
                price: (data['price'] as num).toDouble(),
                calories: 0,
                imageUrl: data['imageUrl'] ?? "",
              );

              final qty = appState.getQuantity(food);

              return Container(
                margin: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 6)
                  ],
                ),
                child: Row(
                  children: [
                    // 🖼 IMAGE
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        data['imageUrl'] ??
                            "https://picsum.photos/200",
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                      ),
                    ),

                    const SizedBox(width: 12),

                    // 📄 INFO
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            food.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "RM ${food.price}",
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 🔥 ACTION AREA
                    Column(
                      children: [
                        // ❤️ REMOVE
                        IconButton(
                          icon: const Icon(Icons.favorite,
                              color: Colors.red),
                          onPressed: () async {
                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(favoriteService.userId)
                                .collection('favorites')
                                .doc(docs[index].id)
                                .delete();
                          },
                        ),

                        // 🔥 ADD TO CART (NEW)
                        qty == 0
                            ? ElevatedButton(
                                onPressed: () {
                                  appState.increaseQuantity(food);

                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    SnackBar(
                                      content: Text(
                                          "${food.name} added to cart"),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10),
                                ),
                                child: const Text("+ Add"),
                              )
                            : Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6),
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                  borderRadius:
                                      BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                          Icons.remove_circle,
                                          color: Colors.red),
                                      onPressed: () {
                                        appState
                                            .decreaseQuantity(food);
                                      },
                                    ),
                                    Text(qty.toString()),
                                    IconButton(
                                      icon: const Icon(
                                          Icons.add_circle,
                                          color: Colors.green),
                                      onPressed: () {
                                        appState
                                            .increaseQuantity(food);
                                      },
                                    ),
                                  ],
                                ),
                              ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),

      // 🛒 QUICK GO TO CART
      floatingActionButton: appState.cart.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const CartScreen()),
                );
              },
              backgroundColor: Colors.green,
              icon: const Icon(Icons.shopping_cart),
              label:
                  Text("RM ${appState.total.toStringAsFixed(2)}"),
            )
          : null,
    );
  }
}