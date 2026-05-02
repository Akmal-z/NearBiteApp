import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class VendorOrdersScreen extends StatelessWidget {
  const VendorOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Vendor Orders")),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          // 🔄 Loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ Error
          if (snapshot.hasError) {
            return const Center(child: Text("Error loading orders"));
          }

          // 📭 No data
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No orders yet"));
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final data = order.data() as Map<String, dynamic>;
              final currentStatus = data['status'];

              return Card(
                margin: const EdgeInsets.all(10),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 💰 TOTAL
                      Text(
                        "RM ${data['total']}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      // 👤 USER
                      Text("User: ${data['user']}"),

                      const SizedBox(height: 5),

                      // 🔥 STATUS WITH COLOR
                      Row(
                        children: [
                          const Text("Status: "),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatusColor(currentStatus),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              currentStatus,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // 🍔 ITEMS
                      if (data['items'] != null)
                        ...List.generate(
                          data['items'].length,
                          (i) {
                            final item = data['items'][i];
                            return Text(
                              "- ${item['name']} x${item['quantity']}",
                              style: const TextStyle(fontSize: 12),
                            );
                          },
                        ),

                      const SizedBox(height: 10),

                      // 🔥 STATUS BUTTONS + DELETE
                      Row(
                        children: [
                          _statusButton(
                              context, order.id, "Preparing", currentStatus),
                          _statusButton(
                              context, order.id, "Ready", currentStatus),
                          _statusButton(
                              context, order.id, "Completed", currentStatus),

                          const SizedBox(width: 8),

                          // 🗑 DELETE BUTTON (ONLY ADDITION)
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              FirebaseFirestore.instance
                                  .collection('orders')
                                  .doc(order.id)
                                  .delete();

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Order deleted")),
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
          );
        },
      ),
    );
  }

  // 🔥 SMART BUTTON
  Widget _statusButton(
      BuildContext context, String docId, String status, String currentStatus) {
    final isActive = status == currentStatus;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ElevatedButton(
        onPressed: isActive
            ? null
            : () => _confirmUpdate(context, docId, status),
        style: ElevatedButton.styleFrom(
          backgroundColor:
              isActive ? Colors.grey : _getStatusColor(status),
        ),
        child: Text(status),
      ),
    );
  }

  // 🔥 CONFIRM + UPDATE + NOTIFICATION
  void _confirmUpdate(BuildContext context, String docId, String status) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Update Status"),
        content: Text("Change order status to '$status'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              // 🔥 UPDATE ORDER STATUS
              await FirebaseFirestore.instance
                  .collection('orders')
                  .doc(docId)
                  .update({'status': status});

              // 🔔 ADD NOTIFICATION
              await FirebaseFirestore.instance
                  .collection('notifications')
                  .add({
                'title': 'Order Update',
                'body': 'Your order is now $status',
                'createdAt': FieldValue.serverTimestamp(),
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Status updated to $status")),
              );
            },
            child: const Text(
              "Confirm",
              style: TextStyle(color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }

  // 🎨 STATUS COLOR
  Color _getStatusColor(String status) {
    switch (status) {
      case "Preparing":
        return Colors.orange;
      case "Ready":
        return Colors.blue;
      case "Completed":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}