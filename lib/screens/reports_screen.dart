import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  double totalRevenue = 0.0;
  List<Map<String, dynamic>> transactions = [];
  List<Map<String, dynamic>> lowStockItems = [];

  @override
  void initState() {
    super.initState();
    _loadReport();
    _checkLowStockItems();
  }

  Future<void> _loadReport() async {
    final querySnapshot = await _firestore
        .collection('Transactions')
        .orderBy('timestamp', descending: true)
        .get();

    double revenue = 0.0;
    List<Map<String, dynamic>> txs = [];

    for (var doc in querySnapshot.docs) {
      final data = doc.data();
      revenue += data['total'] ?? 0.0;
      txs.add(data);
    }

    setState(() {
      transactions = txs;
      totalRevenue = revenue;
    });
  }

  Future<void> _checkLowStockItems() async {
    final querySnapshot = await _firestore
        .collection('Inventory')
        .where('quantity', isLessThan: 10)
        .get();

    final List<Map<String, dynamic>> items = querySnapshot.docs.map((doc) => doc.data()).toList();

    setState(() {
      lowStockItems = items;
    });
  }

  String _formatTimestamp(Timestamp timestamp) {
    final date = timestamp.toDate();
    return DateFormat('yyyy-MM-dd HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Report Screen")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Total Revenue: Tsh $totalRevenue",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            const Text("Transactions:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView.builder(
  itemCount: transactions.length,
  itemBuilder: (context, index) {
    final tx = transactions[index];
    return ListTile(
      title: Text("${tx['item']} - Tsh ${tx['total'].toStringAsFixed(2)}"),
      subtitle: Text(
        "Qty: ${tx['quantity']} × Tsh ${tx['price']} on ${_formatTimestamp(tx['timestamp'])}",
      ),
    );
  },
),

            ),
            const SizedBox(height: 10),
            if (lowStockItems.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  const Text("Items to Restock:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ...lowStockItems.map((item) => ListTile(
                        title: Text(item['name'] ?? 'Unnamed Item'),
                        subtitle: Text("Qty: ${item['quantity']} (Below 10)"),
                      ))
                ],
              ),
          ],
        ),
      ),
    );
  }
}
