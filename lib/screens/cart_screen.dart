import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../models/food.dart';
import 'payment_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  // ================= REMOVE ITEM =================

  void _confirmRemove(
    BuildContext context,
    Food item,
  ) {

    showDialog(

      context: context,

      builder: (_) => AlertDialog(

        title:
            const Text("Remove Item"),

        content: const Text(
          "Remove this item from cart?",
        ),

        actions: [

          TextButton(

            onPressed: () =>
                Navigator.pop(context),

            child:
                const Text("Cancel"),
          ),

          TextButton(

            onPressed: () {

              Provider.of<AppState>(
                context,
                listen: false,
              ).removeFromCart(item);

              Navigator.pop(context);
            },

            child:
                const Text("Remove"),
          ),
        ],
      ),
    );
  }

  // ================= PAYMENT =================

  Future<void> processPayment(
    BuildContext context,
    AppState appState,
  ) async {

    try {

      // 🔥 EMPTY CART CHECK
      if (appState.cart.isEmpty) {

        ScaffoldMessenger.of(context)
            .showSnackBar(

          const SnackBar(
            content: Text(
              "Cart is empty",
            ),
          ),
        );

        return;
      }

      // 🔥 SAVE ORDER
      await appState.confirmOrder();

      // 🔥 REFRESH ORDERS
      await appState.loadOrders();

      // 🔥 SUCCESS MESSAGE
      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(

        const SnackBar(
          content: Text(
            "Payment Successful 🎉",
          ),
        ),
      );

      // 🔥 GO TO PAYMENT SCREEN
      Navigator.pushReplacement(

        context,

        MaterialPageRoute(

          builder: (_) =>
              const PaymentScreen(),
        ),
      );

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(

          content: Text(
            "Payment Failed: $e",
          ),
        ),
      );
    }
  }

  // ================= UI =================

  @override
  Widget build(BuildContext context) {

    final appState =
        Provider.of<AppState>(context);

    return Scaffold(

      appBar: AppBar(

        title:
            const Text("Your Cart 🛒"),

        backgroundColor:
            Colors.green,
      ),

      body: appState.cart.isEmpty

          // ================= EMPTY =================
          ? const Center(

              child: Text(

                "Cart is empty 😢",

                style:
                    TextStyle(fontSize: 18),
              ),
            )

          // ================= CART =================
          : Column(

              children: [

                // ================= ITEMS =================

                Expanded(

                  child: ListView.builder(

                    padding:
                        const EdgeInsets.all(10),

                    itemCount:
                        appState.cart.length,

                    itemBuilder:
                        (context, index) {

                      final item =
                          appState.cart[index];

                      return Card(

                        elevation: 3,

                        margin:
                            const EdgeInsets.symmetric(
                          vertical: 8,
                        ),

                        shape:
                            RoundedRectangleBorder(

                          borderRadius:
                              BorderRadius.circular(
                            12,
                          ),
                        ),

                        child: Padding(

                          padding:
                              const EdgeInsets.all(
                            12,
                          ),

                          child: Row(

                            children: [

                              const Icon(

                                Icons.fastfood,

                                color:
                                    Colors.green,

                                size: 30,
                              ),

                              const SizedBox(
                                width: 12,
                              ),

                              // ================= NAME =================

                              Expanded(

                                child: Column(

                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                  children: [

                                    Text(

                                      item.name,

                                      style:
                                          const TextStyle(

                                        fontWeight:
                                            FontWeight
                                                .bold,

                                        fontSize: 16,
                                      ),
                                    ),

                                    const SizedBox(
                                      height: 5,
                                    ),

                                    Text(

                                      "RM ${item.price.toStringAsFixed(2)}",

                                      style:
                                          const TextStyle(

                                        color:
                                            Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // ================= QUANTITY =================

                              Row(

                                children: [

                                  IconButton(

                                    icon:
                                        const Icon(

                                      Icons
                                          .remove_circle,

                                      color:
                                          Colors.red,
                                    ),

                                    onPressed: () {

                                      appState
                                          .decreaseQuantity(
                                        item,
                                      );
                                    },
                                  ),

                                  Text(

                                    item.quantity
                                        .toString(),

                                    style:
                                        const TextStyle(

                                      fontSize: 16,

                                      fontWeight:
                                          FontWeight
                                              .bold,
                                    ),
                                  ),

                                  IconButton(

                                    icon:
                                        const Icon(

                                      Icons
                                          .add_circle,

                                      color:
                                          Colors.green,
                                    ),

                                    onPressed: () {

                                      appState
                                          .increaseQuantity(
                                        item,
                                      );
                                    },
                                  ),
                                ],
                              ),

                              const SizedBox(
                                width: 10,
                              ),

                              // ================= TOTAL =================

                              Column(

                                children: [

                                  Text(

                                    "RM ${(item.price * item.quantity).toStringAsFixed(2)}",

                                    style:
                                        const TextStyle(

                                      fontWeight:
                                          FontWeight
                                              .bold,
                                    ),
                                  ),

                                  IconButton(

                                    icon:
                                        const Icon(

                                      Icons.delete,

                                      color:
                                          Colors.red,
                                    ),

                                    onPressed: () {

                                      _confirmRemove(
                                        context,
                                        item,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // ================= BOTTOM =================

                Container(

                  padding:
                      const EdgeInsets.all(16),

                  decoration:
                      const BoxDecoration(

                    color: Colors.white,

                    boxShadow: [

                      BoxShadow(

                        blurRadius: 10,

                        color:
                            Colors.black12,
                      ),
                    ],
                  ),

                  child: Column(

                    children: [

                      // ================= TOTAL =================

                      Row(

                        mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,

                        children: [

                          const Text(

                            "Total",

                            style: TextStyle(

                              fontSize: 18,

                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          Text(

                            "RM ${appState.total.toStringAsFixed(2)}",

                            style:
                                const TextStyle(

                              fontSize: 18,

                              fontWeight:
                                  FontWeight
                                      .bold,

                              color:
                                  Colors.green,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 15,
                      ),

                      // ================= PAYMENT BUTTON =================

                      SizedBox(

                        width:
                            double.infinity,

                        child:
                            ElevatedButton(

                          onPressed: () {

                            processPayment(
                              context,
                              appState,
                            );
                          },

                          style:
                              ElevatedButton
                                  .styleFrom(

                            backgroundColor:
                                Colors.green,

                            padding:
                                const EdgeInsets
                                    .symmetric(
                              vertical: 15,
                            ),
                          ),

                          child: const Text(

                            "Proceed to Payment 💳",

                            style:
                                TextStyle(
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}