import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../../../providers/app_state.dart';
import '../../../models/food.dart';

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

    final appState =
        Provider.of<AppState>(context);

    return Scaffold(

      appBar: AppBar(
        title: Text(vendorName),

        actions: [
          IconButton(
            icon: const Icon(
              Icons.shopping_cart,
            ),

            onPressed: () {
              Navigator.pushNamed(
                context,
                '/cart',
              );
            },
          ),
        ],
      ),

      body: StreamBuilder<QuerySnapshot>(

        stream: FirebaseFirestore.instance
            .collection('foods')
            .where(
              'vendorId',
              isEqualTo: vendorId,
            )
            .snapshots(),

        builder: (context, snapshot) {

          // 🔄 LOADING
          if (snapshot.connectionState ==
              ConnectionState.waiting) {

            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          // ❌ ERROR
          if (snapshot.hasError) {

            return const Center(
              child: Text(
                "Error loading menu",
              ),
            );
          }

          // 📭 EMPTY
          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {

            return const Center(
              child: Text(
                "No menu available",
              ),
            );
          }

          final foods =
              snapshot.data!.docs;

          return ListView.builder(

            itemCount: foods.length,

            itemBuilder: (context, index) {

              final doc = foods[index];

              final data =
                  doc.data()
                      as Map<String, dynamic>;

              // 🔥 SAFE FOOD OBJECT
              final food = Food(
                id: doc.id,

                name:
                    data['name'] ??
                        'No Name',

                price:
                    (data['price']
                                as num?)
                            ?.toDouble() ??
                        0.0,

                calories:
                    data['calories'] ?? 0,

                imageUrl:
                    data['image'] ?? '',
              );

              final quantity =
                  appState.getQuantity(food);

              return Card(

                margin:
                    const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),

                child: ListTile(

                  leading:
                      food.imageUrl.isNotEmpty

                          ? ClipRRect(
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                          8),

                              child:
                                  Image.network(
                                food.imageUrl,

                                width: 55,
                                height: 55,

                                fit: BoxFit.cover,

                                errorBuilder:
                                    (
                                  context,
                                  error,
                                  stackTrace,
                                ) {

                                  return const Icon(
                                    Icons
                                        .image_not_supported,
                                  );
                                },
                              ),
                            )

                          : const Icon(
                              Icons.fastfood,
                            ),

                  title: Text(
                    food.name,
                  ),

                  subtitle: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [

                      const SizedBox(
                          height: 4),

                      Text(
                        "${food.calories} kcal",
                      ),

                      const SizedBox(
                          height: 4),

                      Text(
                        "RM ${food.price.toStringAsFixed(2)}",

                        style:
                            const TextStyle(
                          color: Colors.green,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(
                          height: 4),

                      Text(
                        "Category: ${data['category'] ?? 'No Category'}",
                      ),
                    ],
                  ),

                  trailing: quantity == 0

                      ? ElevatedButton(

                          onPressed: () {

                            appState
                                .increaseQuantity(
                                    food);
                          },

                          child:
                              const Text("Add"),
                        )

                      : Row(
                          mainAxisSize:
                              MainAxisSize.min,

                          children: [

                            IconButton(
                              icon: const Icon(
                                Icons.remove,
                              ),

                              onPressed: () {

                                appState
                                    .decreaseQuantity(
                                        food);
                              },
                            ),

                            Text(
                              quantity
                                  .toString(),
                            ),

                            IconButton(
                              icon: const Icon(
                                Icons.add,
                              ),

                              onPressed: () {

                                appState
                                    .increaseQuantity(
                                        food);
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