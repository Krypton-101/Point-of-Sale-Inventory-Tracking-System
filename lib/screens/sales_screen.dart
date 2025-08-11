// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class SalesScreen extends StatefulWidget {
//   const SalesScreen({super.key});

//   @override
//   State<SalesScreen> createState() => _SalesScreenState();
// }

// class _SalesScreenState extends State<SalesScreen> {
//   final TextEditingController _itemController = TextEditingController();
//   final TextEditingController _quantityController = TextEditingController();

//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   List<String> itemSuggestions = [];
//   Map<String, dynamic> cart = {}; // Stores items with quantity and price
//   double totalAmount = 0.0;

//   Future<List<String>> _fetchSuggestions(String input) async {
//     final query = await _firestore.collection('Inventory').get();
//     List<String> allItems = query.docs.map((doc) => doc['name'].toString()).toList();
//     return allItems
//         .where((item) => item.toLowerCase().contains(input.toLowerCase()))
//         .toList();
//   }

//   Future<Map<String, dynamic>?> _getInventoryItem(String name) async {
//     final query = await _firestore
//         .collection('Inventory')
//         .where('name', isEqualTo: name)
//         .limit(1)
//         .get();

//     if (query.docs.isNotEmpty) {
//       return query.docs.first.data();
//     }
//     return null;
//   }

//   void _addToCart() async {
//     final itemName = _itemController.text.trim();
//     final quantity = int.tryParse(_quantityController.text.trim()) ?? 0;

//     if (itemName.isEmpty || quantity <= 0) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Enter valid item name and quantity.")),
//       );
//       return;
//     }

//     final itemData = await _getInventoryItem(itemName);
//     if (itemData == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Item '$itemName' not found in inventory.")),
//       );
//       return;
//     }

//     final availableQty = itemData['quantity'] ?? 0;
//     final price = itemData['price']?.toDouble() ?? 0.0;

//     if (availableQty < quantity) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Not enough stock for '$itemName'.")),
//       );
//       return;
//     }

//     // Alert if stock is low
//     if (availableQty < 10) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text("Warning: '$itemName' stock is low ($availableQty left). Consider restocking."),
//           backgroundColor: Colors.orange,
//         ),
//       );
//     }

//     setState(() {
//       if (cart.containsKey(itemName)) {
//         cart[itemName]['quantity'] += quantity;
//       } else {
//         cart[itemName] = {
//           'quantity': quantity,
//           'price': price,
//         };
//       }
//       totalAmount += price * quantity;
//     });

//     _itemController.clear();
//     _quantityController.clear();
//   }

//   void _clearCart() {
//   setState(() {
//     cart.clear();
//     _itemController.clear();
//     _quantityController.clear();
//     totalAmount = 0.0;
//   });

//   ScaffoldMessenger.of(context).showSnackBar(
//     const SnackBar(content: Text("Cart has been cleared.")),
//   );
// }


//   Future<void> _processSale() async {
//     if (cart.isEmpty) return;

//     try {
//       for (final entry in cart.entries) {
//         final itemName = entry.key;
//         final quantity = entry.value['quantity'];
//         final price = entry.value['price'];
//         final total = price * quantity;

//         await _firestore.collection('Transactions').add({
//           'item': itemName,
//           'quantity': quantity,
//           'price': price,
//           'total': total,
//           'timestamp': FieldValue.serverTimestamp(),
//         });

//         final query = await _firestore
//             .collection('Inventory')
//             .where('name', isEqualTo: itemName)
//             .limit(1)
//             .get();

//         if (query.docs.isNotEmpty) {
//           final doc = query.docs.first;
//           final currentQty = doc['quantity'];
//           await doc.reference.update({'quantity': currentQty - quantity});
//         }
//       }

//       setState(() {
//         cart.clear();
//         totalAmount = 0.0;
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Sale processed successfully.")),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error processing sale: $e")),
//       );
//     }
//   }

// // Widget overflow problem fix by single child scrollview
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Sales Screen")),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             Autocomplete<String>(
//               optionsBuilder: (TextEditingValue textEditingValue) async {
//                 if (textEditingValue.text == '') {
//                   return const Iterable<String>.empty();
//                 }
//                 itemSuggestions = await _fetchSuggestions(textEditingValue.text);
//                 return itemSuggestions;
//               },
//               onSelected: (String selection) {
//                 _itemController.text = selection;
//               },
//               fieldViewBuilder: (context, controller, focusNode, onEditingComplete) {
//                 return TextField(
//                   controller: controller,
//                   focusNode: focusNode,
//                   onEditingComplete: onEditingComplete,
//                   decoration: const InputDecoration(labelText: "Item Name"),
//                 );
//               },
//             ),
//             TextField(
//               controller: _quantityController,
//               keyboardType: TextInputType.number,
//               decoration: const InputDecoration(labelText: "Quantity"),
//             ),
//             const SizedBox(height: 10),
//             ElevatedButton(
//               onPressed: _addToCart,
//               child: const Text("Add to Cart"),
//             ),
//             const SizedBox(height: 20),
//             const Text("Cart Items:", style: TextStyle(fontWeight: FontWeight.bold)),
//             Expanded(
//               child: ListView(
//                 children: cart.entries.map((entry) {
//                   final item = entry.key;
//                   final data = entry.value;
//                   return ListTile(
//                       title: Text(item),
//                       subtitle: Text("Qty: ${data['quantity']} × ${data['price']} = ${data['quantity'] * data['price']}"));
//                 }).toList(),
//               ),
//             ),
//             Text("Total: Tsh $totalAmount", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 10),
//             ElevatedButton(
//   onPressed: _processSale,
//   child: const Text("Complete Sale"),
// ),
// const SizedBox(height: 10),
// ElevatedButton(
//   onPressed: () {
//     _clearCart();
//   },
//   style: ElevatedButton.styleFrom(
//     backgroundColor: Colors.red,
//   ),
//   child: const Text("Clear Cart"),
// ),

//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final TextEditingController _itemController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<String> itemSuggestions = [];
  Map<String, dynamic> cart = {}; // Stores items with quantity and price
  double totalAmount = 0.0;

  Future<List<String>> _fetchSuggestions(String input) async {
    final query = await _firestore.collection('Inventory').get();
    List<String> allItems =
        query.docs.map((doc) => doc['name'].toString()).toList();
    return allItems
        .where((item) => item.toLowerCase().contains(input.toLowerCase()))
        .toList();
  }

  Future<Map<String, dynamic>?> _getInventoryItem(String name) async {
    final query = await _firestore
        .collection('Inventory')
        .where('name', isEqualTo: name)
        .limit(1)
        .get();

    if (query.docs.isNotEmpty) {
      return query.docs.first.data();
    }
    return null;
  }

  void _addToCart() async {
    final itemName = _itemController.text.trim();
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 0;

    if (itemName.isEmpty || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter valid item name and quantity.")),
      );
      return;
    }

    final itemData = await _getInventoryItem(itemName);
    if (itemData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Item '$itemName' not found in inventory.")),
      );
      return;
    }

    final availableQty = itemData['quantity'] ?? 0;
    final price = itemData['price']?.toDouble() ?? 0.0;

    if (availableQty < quantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Not enough stock for '$itemName'.")),
      );
      return;
    }

    if (availableQty < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              "Warning: '$itemName' stock is low ($availableQty left). Consider restocking."),
          backgroundColor: Colors.orange,
        ),
      );
    }

    setState(() {
      if (cart.containsKey(itemName)) {
        cart[itemName]['quantity'] += quantity;
      } else {
        cart[itemName] = {
          'quantity': quantity,
          'price': price,
        };
      }
      totalAmount += price * quantity;
    });

    _itemController.clear();
    _quantityController.clear();
  }

  void _clearCart() {
    setState(() {
      cart.clear();
      _itemController.clear();
      _quantityController.clear();
      totalAmount = 0.0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Cart has been cleared.")),
    );
  }

  Future<void> _processSale() async {
    if (cart.isEmpty) return;

    try {
      for (final entry in cart.entries) {
        final itemName = entry.key;
        final quantity = entry.value['quantity'];
        final price = entry.value['price'];
        final total = price * quantity;

        await _firestore.collection('Transactions').add({
          'item': itemName,
          'quantity': quantity,
          'price': price,
          'total': total,
          'timestamp': FieldValue.serverTimestamp(),
        });

        final query = await _firestore
            .collection('Inventory')
            .where('name', isEqualTo: itemName)
            .limit(1)
            .get();

        if (query.docs.isNotEmpty) {
          final doc = query.docs.first;
          final currentQty = doc['quantity'];
          await doc.reference.update({'quantity': currentQty - quantity});
        }
      }

      setState(() {
        cart.clear();
        totalAmount = 0.0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sale processed successfully.")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error processing sale: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sales Screen")),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Autocomplete<String>(
                      optionsBuilder: (TextEditingValue textEditingValue) async {
                        if (textEditingValue.text == '') {
                          return const Iterable<String>.empty();
                        }
                        itemSuggestions =
                            await _fetchSuggestions(textEditingValue.text);
                        return itemSuggestions;
                      },
                      onSelected: (String selection) {
                        _itemController.text = selection;
                      },
                      fieldViewBuilder:
                          (context, controller, focusNode, onEditingComplete) {
                        return TextField(
                          controller: controller,
                          focusNode: focusNode,
                          onEditingComplete: onEditingComplete,
                          decoration:
                              const InputDecoration(labelText: "Item Name"),
                        );
                      },
                    ),
                    TextField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "Quantity"),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _addToCart,
                      child: const Text("Add to Cart"),
                    ),
                    const SizedBox(height: 20),
                    const Text("Cart Items:",
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(
                      height: 200,
                      child: ListView(
                        shrinkWrap: true,
                        children: cart.entries.map((entry) {
                          final item = entry.key;
                          final data = entry.value;
                          return ListTile(
                            title: Text(item),
                            subtitle: Text(
                                "Qty: ${data['quantity']} × ${data['price']} = ${data['quantity'] * data['price']}"),
                          );
                        }).toList(),
                      ),
                    ),
                    Text("Total: Tsh $totalAmount",
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _processSale,
                      child: const Text("Complete Sale"),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _clearCart,
                      style:
                          ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text("Clear Cart"),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

