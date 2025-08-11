import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<String> _suggestions = [];

  Future<void> _addOrUpdateInventory() async {
    final name = _nameController.text.trim();
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 0;
    final price = double.tryParse(_priceController.text.trim()) ?? 0.0;

    if (name.isEmpty || quantity <= 0 || price <= 0.0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter valid item details.")),
      );
      return;
    }

    final query = await _firestore
        .collection('Inventory')
        .where('name', isEqualTo: name)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      final doc = query.docs.first;
      final currentQty = doc['quantity'];
      await doc.reference.update({
        'quantity': currentQty + quantity,
        'price': price,
      });
    } else {
      await _firestore.collection('Inventory').add({
        'name': name,
        'quantity': quantity,
        'price': price,
      });
    }

    _nameController.clear();
    _quantityController.clear();
    _priceController.clear();
    setState(() {
      _suggestions.clear();
    });
  }

  Future<void> _getSuggestions(String input) async {
    if (input.isEmpty) {
      setState(() => _suggestions = []);
      return;
    }

    final query = await _firestore.collection('Inventory').get();
    final matches = query.docs
        .map((doc) => doc.data()['name'].toString())
        .where((name) => name.toLowerCase().contains(input.toLowerCase()))
        .toList();

    setState(() {
      _suggestions = matches;
    });
  }

  void _onSuggestionTap(String name) async {
    _nameController.text = name;
    final query = await _firestore
        .collection('Inventory')
        .where('name', isEqualTo: name)
        .limit(1)
        .get();
    if (query.docs.isNotEmpty) {
      final item = query.docs.first.data();
      _priceController.text = item['price'].toString();
    }
    setState(() => _suggestions.clear());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Inventory Screen")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Item Name"),
              onChanged: _getSuggestions,
            ),
            if (_suggestions.isNotEmpty)
              ..._suggestions.map(
                (s) => ListTile(
                  title: Text(s),
                  onTap: () => _onSuggestionTap(s),
                ),
              ),
            TextField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Quantity"),
            ),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Price"),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _addOrUpdateInventory,
              child: const Text("Add / Update Item"),
            ),
            const SizedBox(height: 20),
            const Text("Inventory Items", style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('Inventory').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data?.docs ?? [];

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final item = docs[index].data() as Map<String, dynamic>;
                      final quantity = item['quantity'] ?? 0;
                      final isLowStock = quantity < 10;

                      return ListTile(
                        title: Text(item['name'] ?? ''),
                        subtitle: Text("Qty: $quantity | Price: ${item['price'] ?? 0}"),
                        trailing: isLowStock
                            ? const Icon(Icons.warning, color: Colors.red)
                            : null,
                        tileColor: isLowStock ? Colors.red.shade50 : null,
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
