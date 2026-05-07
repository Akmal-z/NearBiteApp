// SAME IMPORTS (UNCHANGED)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../providers/app_state.dart';
import '../models/food.dart';
import '../services/favorite_service.dart';
import 'cart_screen.dart';
import 'order_screen.dart';
import 'map_screen.dart';
import 'login_screen.dart';
import 'favorite_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {

  String selectedCategory = "All";

  // ✅ SEARCH TEXT
  String searchText = "";

  // ✅ REAL LOCATION
  String currentPlace = "Loading location...";

  @override
  void initState() {
    super.initState();

    getCurrentLocation();
  }

  // ✅ GET REAL USER LOCATION
  Future<void> getCurrentLocation() async {

    try {

      LocationPermission permission =
          await Geolocator.requestPermission();

      if (permission ==
              LocationPermission.denied ||
          permission ==
              LocationPermission.deniedForever) {

        setState(() {
          currentPlace = "Location denied";
        });

        return;
      }

      Position position =
          await Geolocator.getCurrentPosition(
        desiredAccuracy:
            LocationAccuracy.high,
      );

      List<Placemark> placemarks =
          await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark place = placemarks.first;

      setState(() {

        currentPlace =
            place.locality ??
            place.subAdministrativeArea ??
            place.administrativeArea ??
            "Unknown Location";
      });

    } catch (e) {

      setState(() {
        currentPlace = "Location Error";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final favoriteService = FavoriteService();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),

      drawer: _buildDrawer(appState),

      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(appState),
            _buildCategory(),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('foods')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                        child: CircularProgressIndicator());
                  }

                  var docs = snapshot.data!.docs;

                  // ✅ CATEGORY FILTER
                  if (selectedCategory != "All") {
                    docs = docs.where((doc) {
                      final data =
                          doc.data() as Map<String, dynamic>;

                      return data['category'] == selectedCategory;
                    }).toList();
                  }

                  // ✅ SEARCH FILTER
                  if (searchText.isNotEmpty) {
                    docs = docs.where((doc) {
                      final data =
                          doc.data() as Map<String, dynamic>;

                      final foodName =
                          (data['name'] ?? "")
                              .toString()
                              .toLowerCase();

                      return foodName.contains(
                        searchText.toLowerCase(),
                      );
                    }).toList();
                  }

                  // ✅ FOOD NOT FOUND
                  if (docs.isEmpty) {
                    return const Center(
                      child: Text(
                        "Food not found",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 120),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data =
                          docs[index].data() as Map<String, dynamic>;

                      final food = Food(
                        id: docs[index].id,
                        name: data['name'] ?? "Unknown",
                        price: (data['price'] as num?)?.toDouble() ?? 0.0,
                        calories: data['calories'] ?? 0,
                        imageUrl: data['image'] ?? "",
                      );

                      final qty = appState.getQuantity(food);

                      return Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(16),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 6,
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(12),
                              child: Image.network(
                                data['image'] ??
                                    "https://picsum.photos/200",
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.image_not_supported, size: 70),
                              ),
                            ),

                            const SizedBox(width: 12),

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
                                  const SizedBox(height: 4),
                                  Row(
                                    children: const [
                                      Icon(Icons.star,
                                          color: Colors.orange,
                                          size: 16),
                                      SizedBox(width: 4),
                                      Text("4.5"),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${food.calories} kcal",
                                    style: TextStyle(color: Colors.grey[600]),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "RM ${food.price.toStringAsFixed(2)}",
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Column(
                              children: [
                                qty == 0
                                    ? ElevatedButton(
                                        onPressed: () {
                                          appState.increaseQuantity(food);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text("${food.name} added"),
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                        ),
                                        child: const Text("+ Add"),
                                      )
                                    : Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.remove),
                                            onPressed: () {
                                              appState.decreaseQuantity(food);
                                            },
                                          ),
                                          Text(qty.toString()),
                                          IconButton(
                                            icon: const Icon(Icons.add),
                                            onPressed: () {
                                              appState.increaseQuantity(food);
                                            },
                                          ),
                                        ],
                                      ),

                                StreamBuilder<bool>(
                                  stream: favoriteService.isFavorite(food.id),
                                  builder: (context, snapshot) {
                                    final isFav = snapshot.data ?? false;

                                    return IconButton(
                                      icon: Icon(
                                        isFav
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: Colors.red,
                                      ),
                                      onPressed: () {
                                        favoriteService.toggleFavorite(food);
                                      },
                                    );
                                  },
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
            ),
          ],
        ),
      ),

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
              label: Text("RM ${appState.total.toStringAsFixed(2)}"),
            )
          : null,
    );
  }

  // 🔥 HEADER
  Widget _buildHeader(AppState appState) {
    String displayName = appState.username;

    if (displayName.contains("@")) {
      displayName = displayName.split("@")[0];
    }

    displayName =
        displayName[0].toUpperCase() + displayName.substring(1);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
        ),
        borderRadius:
            BorderRadius.vertical(bottom: Radius.circular(25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [

              Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu, color: Colors.white),
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                ),
              ),

              Expanded(
                child: Text(
                  "Hello, $displayName 👋",
                  style: const TextStyle(color: Colors.white),
                ),
              ),

              IconButton(
                icon: const Icon(Icons.map, color: Colors.white),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MapScreen(),
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 8),

          // ✅ REAL LOCATION
          Text(
            "📍 $currentPlace",
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),

          const SizedBox(height: 12),

          // ✅ SEARCH BAR
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
              decoration: const InputDecoration(
                icon: Icon(Icons.search),
                hintText: "Search food...",
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 🔥 FIXED DRAWER
  Widget _buildDrawer(AppState appState) {
    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                GestureDetector(
                  onTap: () => _editName(context, appState),
                  child: Text(
                    appState.username,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 18),
                  ),
                ),

                const SizedBox(height: 5),

                Text(appState.user ?? "",
                    style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),

          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Home"),
            onTap: () => Navigator.pop(context),
          ),

          ListTile(
            leading: const Icon(Icons.shopping_cart),
            title: const Text("Cart"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CartScreen()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.receipt),
            title: const Text("Orders"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrderScreen()),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text("Favorite"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavoriteScreen()),
              );
            },
          ),

          const Spacer(),

          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: () async {
              await appState.logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
    );
  }

  // 🔥 EDIT NAME FUNCTION
 void _editName(BuildContext context, AppState appState) {
  final controller = TextEditingController(
    text: appState.username,
  );

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text("Edit Name"),
      content: TextField(
        controller: controller,
        decoration: const InputDecoration(
          hintText: "Enter your name",
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            appState.setUsername(controller.text);
            Navigator.pop(context);
          },
          child: const Text("Save"),
        ),
      ],
    ),
  );
}

  // KEEP CATEGORY SAME
  Widget _buildCategory() {
    final categories = ["All", "Rice", "Healthy", "Drinks"];

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = selectedCategory == cat;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory = cat;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isSelected ? Colors.green : Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Text(cat),
            ),
          );
        },
      ),
    );
  }
}