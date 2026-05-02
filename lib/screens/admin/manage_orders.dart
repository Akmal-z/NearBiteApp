import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageOrdersScreen extends StatelessWidget {
  const ManageOrdersScreen({super.key});

  Color getStatusColor(String status) {
    switch (status) {
      case "Pending":
        return Colors.orange;
      case "Preparing":
        return Colors.blue;
      case "Completed":
        return Colors.green;
      case "Cancelled":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> updateStatus(String docPath, String status) async {
    await FirebaseFirestore.instance.doc(docPath).update({
      "status": status,
    });
  }

  Future<void> deleteOrder(String docPath) async {
    await FirebaseFirestore.instance.doc(docPath).delete();
  }

  String normalizeStatus(dynamic rawStatus) {
    String status = (rawStatus ?? "Pending").toString().trim();
    if (status.isEmpty) return "Pending";

    status =
        status[0].toUpperCase() + status.substring(1).toLowerCase();

    const valid = ["Pending", "Preparing", "Completed", "Cancelled"];
    return valid.contains(status) ? status : "Pending";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Manage Orders")),

      body: StreamBuilder<QuerySnapshot>(
        // 🔥 TRY THIS FIRST
        stream: FirebaseFirestore.instance
            .collectionGroup('orders')
            .snapshots(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data!.docs;

          // 🔥 FALLBACK (if empty)
          if (orders.isEmpty) {
            return StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  .snapshots(),
              builder: (context, snap2) {
                if (!snap2.hasData || snap2.data!.docs.isEmpty) {
                  return const Center(child: Text("No orders found"));
                }

                return buildList(context, snap2.data!.docs);
              },
            );
          }

          return buildList(context, orders);
        },
      ),
    );
  }

  Widget buildList(BuildContext context, List docs) {
    return ListView.builder(
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        final data = doc.data() as Map<String, dynamic>;

        final items =
            List<Map<String, dynamic>>.from(data['items'] ?? []);

        final status = normalizeStatus(data['status']);
        final docPath = doc.reference.path;

        return Card(
          margin: const EdgeInsets.all(10),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("User: ${data['userName'] ?? "Unknown"}",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold)),

                const SizedBox(height: 6),

                const Text("Items:",
                    style: TextStyle(fontWeight: FontWeight.bold)),

                ...items.map((item) => Text(
                    "- ${item['name']} x${item['quantity']}")),

                const SizedBox(height: 8),

                Text("Total: RM ${data['total'] ?? 0}"),

                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Chip(
                      label: Text(status,
                          style:
                              const TextStyle(color: Colors.white)),
                      backgroundColor: getStatusColor(status),
                    ),

                    Row(
                      children: [
                        DropdownButton<String>(
                          value: status,
                          items: const [
                            DropdownMenuItem(
                                value: "Pending",
                                child: Text("Pending")),
                            DropdownMenuItem(
                                value: "Preparing",
                                child: Text("Preparing")),
                            DropdownMenuItem(
                                value: "Completed",
                                child: Text("Completed")),
                            DropdownMenuItem(
                                value: "Cancelled",
                                child: Text("Cancelled")),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              updateStatus(docPath, value);
                            }
                          },
                        ),

                        IconButton(
                          icon: const Icon(Icons.delete,
                              color: Colors.red),
                          onPressed: () {
                            deleteOrder(docPath);
                          },
                        ),
                      ],
                    )
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}