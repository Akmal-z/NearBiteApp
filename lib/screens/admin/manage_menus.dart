import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageMenusScreen extends StatelessWidget {
  const ManageMenusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Menus"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              showAddFoodDialog(context);
            },
          ),
        ],
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('foods')
            .snapshots(),

        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("No menu available"),
            );
          }

          final foods = snapshot.data!.docs;

          return ListView.builder(
            itemCount: foods.length,

            itemBuilder: (context, index) {

              final food = foods[index];

              final data =
                  food.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),

                child: ListTile(

                  leading: data['image'] != null &&
                          data['image']
                              .toString()
                              .isNotEmpty

                      ? ClipRRect(
                          borderRadius:
                              BorderRadius.circular(8),

                          child: Image.network(
                            data['image'],
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,

                            errorBuilder:
                                (context, error, stackTrace) {
                              return const Icon(
                                Icons.fastfood,
                              );
                            },
                          ),
                        )

                      : const Icon(Icons.fastfood),

                  title: Text(
                    data['name'] ?? "No Name",
                  ),

                  subtitle: Text(
                    "RM ${data['price']} • "
                    "${data['calories']} kcal\n"
                    "Category: ${data['category'] ?? 'No Category'}",
                  ),

                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,

                    children: [

                      // EDIT
                      IconButton(
                        icon: const Icon(
                          Icons.edit,
                          color: Colors.blue,
                        ),

                        onPressed: () {
                          showEditFoodDialog(
                            context,
                            food,
                          );
                        },
                      ),

                      // DELETE
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),

                        onPressed: () async {

                          await FirebaseFirestore
                              .instance
                              .collection('foods')
                              .doc(food.id)
                              .delete();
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

  // =========================
  // ADD FOOD
  // =========================

  void showAddFoodDialog(BuildContext context) {

    final nameController =
        TextEditingController();

    final priceController =
        TextEditingController();

    final caloriesController =
        TextEditingController();

    final imageController =
        TextEditingController();

    String selectedCategory = "Rice";

    showDialog(
      context: context,

      builder: (context) {

        return StatefulBuilder(

          builder: (context, setState) {

            return AlertDialog(

              title: const Text("Add Food"),

              content: SingleChildScrollView(

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [

                    TextField(
                      controller: nameController,

                      decoration:
                          const InputDecoration(
                        labelText: "Food Name",
                      ),
                    ),

                    TextField(
                      controller: priceController,

                      decoration:
                          const InputDecoration(
                        labelText: "Price",
                      ),

                      keyboardType:
                          TextInputType.number,
                    ),

                    TextField(
                      controller:
                          caloriesController,

                      decoration:
                          const InputDecoration(
                        labelText: "Calories",
                      ),

                      keyboardType:
                          TextInputType.number,
                    ),

                    TextField(
                      controller: imageController,

                      decoration:
                          const InputDecoration(
                        labelText: "Image URL",
                      ),
                    ),

                    const SizedBox(height: 15),

                    DropdownButtonFormField<String>(

                      value: selectedCategory,

                      decoration:
                          const InputDecoration(
                        labelText: "Category",
                        border:
                            OutlineInputBorder(),
                      ),

                      items: const [

                        DropdownMenuItem(
                          value: "Rice",
                          child: Text("Rice"),
                        ),

                        DropdownMenuItem(
                          value: "Healthy",
                          child: Text("Healthy"),
                        ),

                        DropdownMenuItem(
                          value: "Drinks",
                          child: Text("Drinks"),
                        ),
                      ],

                      onChanged: (value) {

                        setState(() {
                          selectedCategory =
                              value!;
                        });
                      },
                    ),
                  ],
                ),
              ),

              actions: [

                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  child: const Text("Cancel"),
                ),

                TextButton(
                  onPressed: () async {

                    await FirebaseFirestore
                        .instance
                        .collection('foods')
                        .add({

                      'name':
                          nameController.text,

                      'price':
                          double.tryParse(
                                priceController.text,
                              ) ??
                              0,

                      'calories':
                          int.tryParse(
                                caloriesController.text,
                              ) ??
                              0,

                      'image':
                          imageController.text,

                      'category':
                          selectedCategory,
                    });

                    Navigator.pop(context);
                  },

                  child: const Text("Add"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // =========================
  // EDIT FOOD
  // =========================

  void showEditFoodDialog(
    BuildContext context,
    QueryDocumentSnapshot food,
  ) {

    final data =
        food.data() as Map<String, dynamic>;

    final nameController =
        TextEditingController(
      text: data['name'],
    );

    final priceController =
        TextEditingController(
      text: data['price'].toString(),
    );

    final caloriesController =
        TextEditingController(
      text: data['calories'].toString(),
    );

    final imageController =
        TextEditingController(
      text: data['image'],
    );

    String selectedCategory =
        data['category'] ?? "Rice";

    showDialog(
      context: context,

      builder: (context) {

        return StatefulBuilder(

          builder: (context, setState) {

            return AlertDialog(

              title: const Text("Edit Food"),

              content: SingleChildScrollView(

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [

                    TextField(
                      controller: nameController,

                      decoration:
                          const InputDecoration(
                        labelText: "Food Name",
                      ),
                    ),

                    TextField(
                      controller: priceController,

                      decoration:
                          const InputDecoration(
                        labelText: "Price",
                      ),

                      keyboardType:
                          TextInputType.number,
                    ),

                    TextField(
                      controller:
                          caloriesController,

                      decoration:
                          const InputDecoration(
                        labelText: "Calories",
                      ),

                      keyboardType:
                          TextInputType.number,
                    ),

                    TextField(
                      controller: imageController,

                      decoration:
                          const InputDecoration(
                        labelText: "Image URL",
                      ),
                    ),

                    const SizedBox(height: 15),

                    DropdownButtonFormField<String>(

                      value: selectedCategory,

                      decoration:
                          const InputDecoration(
                        labelText: "Category",
                        border:
                            OutlineInputBorder(),
                      ),

                      items: const [

                        DropdownMenuItem(
                          value: "Rice",
                          child: Text("Rice"),
                        ),

                        DropdownMenuItem(
                          value: "Healthy",
                          child: Text("Healthy"),
                        ),

                        DropdownMenuItem(
                          value: "Drinks",
                          child: Text("Drinks"),
                        ),
                      ],

                      onChanged: (value) {

                        setState(() {
                          selectedCategory =
                              value!;
                        });
                      },
                    ),
                  ],
                ),
              ),

              actions: [

                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  child: const Text("Cancel"),
                ),

                TextButton(
                  onPressed: () async {

                    await FirebaseFirestore
                        .instance
                        .collection('foods')
                        .doc(food.id)
                        .update({

                      'name':
                          nameController.text,

                      'price':
                          double.tryParse(
                                priceController.text,
                              ) ??
                              0,

                      'calories':
                          int.tryParse(
                                caloriesController.text,
                              ) ??
                              0,

                      'image':
                          imageController.text,

                      'category':
                          selectedCategory,
                    });

                    Navigator.pop(context);
                  },

                  child: const Text("Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}