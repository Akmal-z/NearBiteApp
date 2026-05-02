import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../login_screen.dart'; // ✅ ADD THIS

import 'manage_users.dart';
import 'manage_vendors.dart';
import 'manage_menus.dart';
import 'manage_orders.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final confirm = await showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Logout"),
                  content: const Text("Are you sure you want to logout?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text(
                        "Logout",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                final appState =
                    Provider.of<AppState>(context, listen: false);

                await appState.logout();

                // ✅ FIX START (NAVIGATION AFTER LOGOUT)
                if (!context.mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(),
                  ),
                  (route) => false,
                );
                // ✅ FIX END
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          buildTile(
            context,
            "Manage Users",
            Icons.people,
            const ManageUsersScreen(),
          ),
          buildTile(
            context,
            "Manage Vendors",
            Icons.store,
            const ManageVendorsScreen(),
          ),
          buildTile(
            context,
            "Manage Menus",
            Icons.restaurant,
            const ManageMenusScreen(),
          ),
          buildTile(
            context,
            "Orders",
            Icons.receipt,
            const ManageOrdersScreen(),
          ),
        ],
      ),
    );
  }

  Widget buildTile(
    BuildContext context,
    String title,
    IconData icon,
    Widget screen,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Colors.green),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => screen),
          );
        },
      ),
    );
  }
}