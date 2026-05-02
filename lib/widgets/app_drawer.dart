import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';

class AppDrawer extends StatelessWidget {
  final Function(int) onSelectPage;
  final int currentIndex;

  const AppDrawer({
    super.key,
    required this.onSelectPage,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Drawer(
      child: Column(
        children: [

          // 🔥 PREMIUM HEADER
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: Colors.green),
                ),

                const SizedBox(height: 10),

                GestureDetector(
                  onTap: () => _editName(context, appState),
                  child: Row(
                    children: [
                      Text(
                        appState.username,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Icon(Icons.edit, color: Colors.white, size: 16),
                    ],
                  ),
                ),

                Text(
                  appState.email,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              children: [

                _item(Icons.home, "Home", 0),
                _item(Icons.receipt, "Orders", 1),
                _item(Icons.history, "Order History", 2),
                _item(Icons.favorite, "Favorite", 3),

                const Divider(),

                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text("Logout"),
                  onTap: () {
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(IconData icon, String title, int index) {
    return Builder(
      builder: (context) {
        final selected = currentIndex == index;

        return ListTile(
          leading: Icon(icon, color: selected ? Colors.green : Colors.black),
          title: Text(
            title,
            style: TextStyle(
              color: selected ? Colors.green : Colors.black,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          onTap: () {
            onSelectPage(index);
            Navigator.pop(context);
          },
        );
      },
    );
  }

  void _editName(BuildContext context, AppState appState) {
    final controller = TextEditingController(text: appState.username);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Username"),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              appState.updateUsername(controller.text);
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}