import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/app_state.dart';
import '../../login_screen.dart'; // ✅ ADD THIS

import 'manage_menu_screen.dart';
import 'vendor_orders_screen.dart';

class VendorDashboard extends StatelessWidget {
  const VendorDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Vendor Dashboard"),

        // 🔥 LOGOUT BUTTON
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _showLogoutDialog(context),
          )
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔥 HEADER
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Welcome Vendor 👨‍🍳",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // 🍔 Manage Menu
            _buildButton(
              context,
              "Manage Menu",
              Icons.restaurant_menu,
              const ManageMenusScreen(),
            ),

            const SizedBox(height: 12),

            // 📦 Orders
            _buildButton(
              context,
              "View Orders",
              Icons.receipt_long,
              const VendorOrdersScreen(),
            ),
          ],
        ),
      ),
    );
  }

  // ================= BUTTON =================

  Widget _buildButton(
    BuildContext context,
    String title,
    IconData icon,
    Widget screen,
  ) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: Colors.green,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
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

  // ================= LOGOUT DIALOG =================

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          // ❌ CANCEL
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text("Cancel"),
          ),

          // 🔥 LOGOUT (FIXED)
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext); // close dialog

              await context.read<AppState>().logout();

              if (!context.mounted) return;

              // ✅ NAVIGATE TO LOGIN
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
                (route) => false,
              );

              // Optional message
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Logged out successfully")),
              );
            },
            child: const Text(
              "Logout",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}