// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class AdminPage extends StatefulWidget {
//   const AdminPage({super.key});

//   @override
//   State<AdminPage> createState() => _AdminPageState();
// }

// class _AdminPageState extends State<AdminPage> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   final TextEditingController _supplierNameController = TextEditingController();
//   final TextEditingController _supplierContactController = TextEditingController();

//   Future<void> _addSupplier() async {
//     final name = _supplierNameController.text.trim();
//     final contact = _supplierContactController.text.trim();

//     if (name.isEmpty || contact.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please enter valid supplier details.")),
//       );
//       return;
//     }

//     await _firestore.collection('Suppliers').add({
//       'name': name,
//       'contact': contact,
//     });

//     _supplierNameController.clear();
//     _supplierContactController.clear();

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Supplier added successfully.")),
//     );
//   }

//   Future<void> _deleteSupplier(String docId) async {
//     await _firestore.collection('Suppliers').doc(docId).delete();
//   }

//   Future<void> _deleteUserDataOnly(String userId) async {
//     await _firestore.collection('users').doc(userId).delete();
//   }

//   void _showDeleteUserOptions(String userId) {
//     showModalBottomSheet(
//       context: context,
//       builder: (context) {
//         return Wrap(
//           children: [
//             ListTile(
//               leading: const Icon(Icons.delete_forever, color: Colors.red),
//               title: const Text("Delete User Account & Data"),
//               onTap: () {
//                 Navigator.pop(context);
//                 _deleteUserDataOnly(userId);
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text("User data deleted. Auth deletion must be handled in Admin SDK.")),
//                 );
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.person_remove, color: Colors.orange),
//               title: const Text("Delete Data Only"),
//               onTap: () {
//                 Navigator.pop(context);
//                 _deleteUserDataOnly(userId);
//               },
//             ),
//             ListTile(
//               leading: const Icon(Icons.cancel),
//               title: const Text("Cancel"),
//               onTap: () => Navigator.pop(context),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   void dispose() {
//     _supplierNameController.dispose();
//     _supplierContactController.dispose();
//     super.dispose();
//   }

//   Widget sectionTitle(String title) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 12.0),
//       child: Text(
//         title,
//         style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueGrey),
//       ),
//     );
//   }

//   Widget decoratedCard({required Widget child}) {
//     return Card(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       elevation: 3,
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       child: Padding(
//         padding: const EdgeInsets.all(12.0),
//         child: child,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//   title: const Text("Admin Dashboard"),
//   backgroundColor: Colors.indigo,
//   actions: [
//     IconButton(
//       icon: const Icon(Icons.logout),
//       tooltip: "Logout",
//       onPressed: () {
//         Navigator.of(context).pushReplacementNamed('/login');
//       },
//     )
//   ],
// ),

//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             sectionTitle("All Users"),
//             decoratedCard(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: _firestore.collection('users').snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//                   final docs = snapshot.data!.docs;
//                   return ListView.builder(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     itemCount: docs.length,
//                     itemBuilder: (context, index) {
//                       final data = docs[index].data() as Map<String, dynamic>;
//                       return ListTile(
//                         title: Text(data['name'] ?? 'No name'),
//                         subtitle: Text("Email: ${data['email']} | Role: ${data['role']}"),
//                         trailing: PopupMenuButton<String>(
//                           onSelected: (value) {
//                             if (value == 'delete') {
//                               _showDeleteUserOptions(docs[index].id);
//                             }
//                           },
//                           itemBuilder: (BuildContext context) => [
//                             const PopupMenuItem<String>(
//                               value: 'delete',
//                               child: Text("Manage Deletion"),
//                             ),
//                           ],
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//             ),
//             sectionTitle("Manage Suppliers"),
//             decoratedCard(
//               child: Column(
//                 children: [
//                   TextField(
//                     controller: _supplierNameController,
//                     decoration: const InputDecoration(labelText: "Supplier Name"),
//                   ),
//                   TextField(
//                     controller: _supplierContactController,
//                     decoration: const InputDecoration(labelText: "Supplier Contact"),
//                   ),
//                   const SizedBox(height: 10),
//                   ElevatedButton(
//                     onPressed: _addSupplier,
//                     child: const Text("Add Supplier"),
//                   ),
//                 ],
//               ),
//             ),
//             decoratedCard(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: _firestore.collection('Suppliers').snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//                   final docs = snapshot.data!.docs;
//                   return ListView.builder(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     itemCount: docs.length,
//                     itemBuilder: (context, index) {
//                       final data = docs[index].data() as Map<String, dynamic>;
//                       return ListTile(
//                         title: Text(data['name'] ?? ''),
//                         subtitle: Text("Contact: ${data['contact'] ?? ''}"),
//                         trailing: IconButton(
//                           icon: const Icon(Icons.delete, color: Colors.red),
//                           onPressed: () => _deleteSupplier(docs[index].id),
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//             ),
//             sectionTitle("Low Stock Alerts"),
//             decoratedCard(
//               child: StreamBuilder<QuerySnapshot>(
//                 stream: _firestore.collection('Inventory').where('quantity', isLessThan: 10).snapshots(),
//                 builder: (context, snapshot) {
//                   if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//                   final docs = snapshot.data!.docs;
//                   if (docs.isEmpty) return const Text("No low stock items.");
//                   return ListView.builder(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     itemCount: docs.length,
//                     itemBuilder: (context, index) {
//                       final data = docs[index].data() as Map<String, dynamic>;
//                       return ListTile(
//                         leading: const Icon(Icons.warning, color: Colors.red),
//                         title: Text(data['name'] ?? ''),
//                         subtitle: Text("Qty: ${data['quantity']}"),
//                       );
//                     },
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _supplierNameController = TextEditingController();
  final TextEditingController _supplierContactController = TextEditingController();

  Future<void> _addSupplier() async {
    final name = _supplierNameController.text.trim();
    final contact = _supplierContactController.text.trim();

    if (name.isEmpty || contact.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter valid supplier details.")),
      );
      return;
    }

    await _firestore.collection('Suppliers').add({
      'name': name,
      'contact': contact,
    });

    _supplierNameController.clear();
    _supplierContactController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Supplier added successfully.")),
    );
  }

  Future<void> _deleteSupplier(String docId) async {
    await _firestore.collection('Suppliers').doc(docId).delete();
  }

  Future<void> _deleteUser(String userId) async {
    await _firestore.collection('users').doc(userId).delete();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("User deleted from Firestore.")),
    );
  }

  @override
  void dispose() {
    _supplierNameController.dispose();
    _supplierContactController.dispose();
    super.dispose();
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueGrey),
      ),
    );
  }

  Widget decoratedCard({required Widget child}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Page"),
        backgroundColor: Colors.indigo,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () {
              Navigator.of(context).pushReplacementNamed('/login');
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            sectionTitle("All Users"),
            decoratedCard(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('users').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final docs = snapshot.data!.docs;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      return ListTile(
                        title: Text(data['name'] ?? 'No name'),
                        subtitle: Text("Email: ${data['email']} | Role: ${data['role']}"),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          tooltip: "Delete User",
                          onPressed: () => _deleteUser(docs[index].id),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            sectionTitle("Manage Suppliers"),
            decoratedCard(
              child: Column(
                children: [
                  TextField(
                    controller: _supplierNameController,
                    decoration: const InputDecoration(labelText: "Supplier Name"),
                  ),
                  TextField(
                    controller: _supplierContactController,
                    decoration: const InputDecoration(labelText: "Supplier Contact"),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _addSupplier,
                    child: const Text("Add Supplier"),
                  ),
                ],
              ),
            ),
            decoratedCard(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('Suppliers').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final docs = snapshot.data!.docs;
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      return ListTile(
                        title: Text(data['name'] ?? ''),
                        subtitle: Text("Contact: ${data['contact'] ?? ''}"),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteSupplier(docs[index].id),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            sectionTitle("Low Stock Alerts"),
            decoratedCard(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('Inventory').where('quantity', isLessThan: 10).snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) return const Text("No low stock items.");
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      return ListTile(
                        leading: const Icon(Icons.warning, color: Colors.red),
                        title: Text(data['name'] ?? ''),
                        subtitle: Text("Qty: ${data['quantity']}"),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
