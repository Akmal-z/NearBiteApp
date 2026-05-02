import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import 'menu_screen.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {

  @override
  void initState() {
    super.initState();

    // LOAD DATA FROM DATABASE
    Future.microtask(() {
      Provider.of<AppState>(context, listen: false).loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Orders 📦"),
        backgroundColor: Colors.green,
      ),

      body: Column(
        children: [
          // ================= ORDER LIST =================
          Expanded(
            child: appState.orders.isEmpty
                ? const Center(
                    child: Text(
                      "No orders yet",
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: appState.orders.length,
                    itemBuilder: (context, index) {
                      final order = appState.orders[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: ListTile(
                          title: Text(
                            "RM ${order.total.toStringAsFixed(2)}",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "${order.status}\n${order.date.toString().substring(0, 16)}",
                          ),
                          isThreeLine: true,
                          trailing: const Icon(
                            Icons.local_shipping,
                            color: Colors.green,
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // ================= BACK BUTTON =================
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MenuScreen(),
                  ),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.home),
              label: const Text("Back to Menu"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ),
        ],
      ),
    );
  }
}