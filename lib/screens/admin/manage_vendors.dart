import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageVendorsScreen extends StatelessWidget {
  const ManageVendorsScreen({super.key});

  // 🔥 DELETE VENDOR
  Future<void> deleteVendor(String id) async {
    await FirebaseFirestore.instance
        .collection('vendors')
        .doc(id)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Vendors"),
        backgroundColor: Colors.green,
      ),

      // 🔥 LOAD VENDORS FROM FIREBASE
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('vendors')
            .snapshots(),
        builder: (context, snapshot) {

          // 🔄 LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // ❌ ERROR
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(color: Colors.red),
              ),
            );
          }

          // 📭 EMPTY
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No vendors available",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final vendors = snapshot.data!.docs;

          // 📋 VENDOR LIST
          return ListView.builder(
            itemCount: vendors.length,
            itemBuilder: (context, index) {

              final vendor =
                  vendors[index].data() as Map<String, dynamic>;

              final vendorId = vendors[index].id;

              // ✅ SAFE DATA
              final name =
                  vendor['name']?.toString() ?? "No Name";

              final description =
                  vendor['description']?.toString() ??
                      "No Description";

              // ✅ FIX CATEGORY ISSUE
              final category =
                  vendor['category']?.toString() ??
                  vendor['vendorCategory']?.toString() ??
                  vendor['foodCategory']?.toString() ??
                  vendor['type']?.toString() ??
                  "No Category";

              // ✅ SAFE LOCATION
              final latitude =
                  vendor['latitude'] ?? 0.0;

              final longitude =
                  vendor['longitude'] ?? 0.0;

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(12),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(12),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [

                      // 🏪 HEADER
                      Row(
                        children: [

                          CircleAvatar(
                            backgroundColor:
                                Colors.green,
                            child: const Icon(
                              Icons.store,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              name,
                              style:
                                  const TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ),

                          // 🗑 DELETE BUTTON
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () {

                              showDialog(
                                context: context,
                                builder: (context) =>
                                    AlertDialog(
                                  title: const Text(
                                      "Delete Vendor"),

                                  content: Text(
                                    "Are you sure you want to delete $name?",
                                  ),

                                  actions: [

                                    // CANCEL
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(
                                            context);
                                      },

                                      child:
                                          const Text(
                                              "Cancel"),
                                    ),

                                    // DELETE
                                    TextButton(
                                      onPressed:
                                          () async {

                                        await deleteVendor(
                                            vendorId);

                                        Navigator.pop(
                                            context);

                                        ScaffoldMessenger.of(
                                                context)
                                            .showSnackBar(
                                          SnackBar(
                                            content:
                                                Text(
                                              "$name deleted",
                                            ),
                                          ),
                                        );
                                      },

                                      child:
                                          const Text(
                                        "Delete",
                                        style:
                                            TextStyle(
                                          color:
                                              Colors
                                                  .red,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // 📝 DESCRIPTION
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 14,
                        ),
                      ),

                      const SizedBox(height: 10),

                      // 🍔 CATEGORY
                      Row(
                        children: [

                          const Icon(
                            Icons.category,
                            size: 18,
                            color: Colors.green,
                          ),

                          const SizedBox(width: 6),

                          Expanded(
                            child: Text(
                              "Category: $category",
                              style:
                                  const TextStyle(
                                fontWeight:
                                    FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // 📍 LATITUDE
                      Row(
                        children: [

                          const Icon(
                            Icons.location_on,
                            size: 18,
                            color: Colors.red,
                          ),

                          const SizedBox(width: 6),

                          Expanded(
                            child: Text(
                              "Latitude: $latitude",
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 6),

                      // 📍 LONGITUDE
                      Row(
                        children: [

                          const Icon(
                            Icons.map,
                            size: 18,
                            color: Colors.blue,
                          ),

                          const SizedBox(width: 6),

                          Expanded(
                            child: Text(
                              "Longitude: $longitude",
                            ),
                          ),
                        ],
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