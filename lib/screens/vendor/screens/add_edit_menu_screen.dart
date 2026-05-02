import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddEditMenuScreen extends StatefulWidget {
  final Map<String, dynamic>? menu; // ✅ FIXED
  final String? docId;              // ✅ FIXED

  const AddEditMenuScreen({
    super.key,
    this.menu,
    this.docId,
  });

  @override
  State<AddEditMenuScreen> createState() => _AddEditMenuScreenState();
}

class _AddEditMenuScreenState extends State<AddEditMenuScreen> {
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final caloriesController = TextEditingController();
  final imageController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // 🔥 PREFILL IF EDIT
    if (widget.menu != null) {
      nameController.text = widget.menu!['name'] ?? "";
      priceController.text =
          (widget.menu!['price'] ?? "").toString();
      caloriesController.text =
          (widget.menu!['calories'] ?? "").toString();
      imageController.text = widget.menu!['image'] ?? "";
    }
  }

  Future<void> saveMenu() async {
    final data = {
      "name": nameController.text,
      "price": double.tryParse(priceController.text) ?? 0,
      "calories": int.tryParse(caloriesController.text) ?? 0,
      "image": imageController.text,
    };

    if (widget.docId == null) {
      // ➕ ADD
      await FirebaseFirestore.instance.collection('foods').add(data);
    } else {
      // ✏️ UPDATE
      await FirebaseFirestore.instance
          .collection('foods')
          .doc(widget.docId)
          .update(data);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.docId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Menu" : "Add Menu"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: "Price"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: caloriesController,
              decoration:
                  const InputDecoration(labelText: "Calories"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: imageController,
              decoration:
                  const InputDecoration(labelText: "Image URL"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveMenu,
              child: Text(isEdit ? "Update Menu" : "Add Menu"),
            ),
          ],
        ),
      ),
    );
  }
}