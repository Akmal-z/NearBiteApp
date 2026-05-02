import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../../../providers/app_state.dart'; // 🔥 FIXED PATH
import '../../../models/food.dart';        // 🔥 FIXED PATH

class VendorMenuScreen extends StatelessWidget {
  final String vendorId;
  final String vendorName;

  const VendorMenuScreen({
    super.key,
    required this.vendorId,
    required this.vendorName,
  });

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(vendorName),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.pushNamed(context, '/cart');
            },
          )
        ],
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('foods')
            .where('vendorId', isEqualTo: vendorId)
            .snapshots(),
        builder: (context, snapshot) {

          // 🔄 Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ Error
          if (snapshot.hasError) {
            return const Center(child: Text("Error loading menu"));
          }

          // 📭 Empty
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No menu available"));
          }

          final foods = snapshot.data!.docs;

          return ListView.builder(
            itemCount: foods.length,
            itemBuilder: (context, index) {
              final doc = foods[index];
              final data = doc.data() as Map<String, dynamic>;

              // 🔥 SAFE DATA HANDLING
              final food = Food(
                id: doc.id,
                name: data['name'] ?? 'No Name',
                price: (data['price'] as num?)?.toDouble() ?? 0.0,
                image: data['image'] ?? '',
              );

              final quantity = appState.getQuantity(food);

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: food.image.isNotEmpty
                      ? Image.network(
                          food.image,
                          width: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image_not_supported),
                        )
                      : const Icon(Icons.fastfood),

                  title: Text(food.name),
                  subtitle: Text("RM ${food.price.toStringAsFixed(2)}"),

                  trailing: quantity == 0
                      ? ElevatedButton(
                          onPressed: () {
                            appState.increaseQuantity(food);
                          },
                          child: const Text("Add"),
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: () {
                                appState.decreaseQuantity(food);
                              },
                            ),
                            Text(quantity.toString()),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: () {
                                appState.increaseQuantity(food);
                              },
                            ),
                          ],
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}