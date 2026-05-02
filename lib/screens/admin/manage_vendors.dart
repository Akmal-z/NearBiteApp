import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageVendorsScreen extends StatelessWidget {
  const ManageVendorsScreen({super.key});

  // 🔥 DELETE VENDOR
  void deleteVendor(String id) async {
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

      // 🔥 STREAM FROM FIREBASE
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('vendors')
            .snapshots(),
        builder: (context, snapshot) {
          // 🔄 Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ Error
          if (snapshot.hasError) {
            return const Center(child: Text("Error loading vendors"));
          }

          // 📭 No data
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No vendors available"));
          }

          final vendors = snapshot.data!.docs;

          // 📋 List
          return ListView.builder(
            itemCount: vendors.length,
            itemBuilder: (context, index) {
              final vendor = vendors[index];

              final name = vendor['name'] ?? "No Name";
              final lat = vendor['lat'] ?? 0;
              final lng = vendor['lng'] ?? 0;

              return Card(
                margin: const EdgeInsets.all(10),
                elevation: 3,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),

                  // 📌 Vendor Info
                  title: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),

                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 5),
                      Text("Latitude: $lat"),
                      Text("Longitude: $lng"),
                    ],
                  ),

                  // 🗑 DELETE BUTTON
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text("Delete Vendor"),
                          content: const Text(
                              "Are you sure you want to delete this vendor?"),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () {
                                deleteVendor(vendor.id);
                                Navigator.pop(context);
                              },
                              child: const Text("Delete",
                                  style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                    },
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