import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildDashboardButton(
              context,
              title: 'POS (Sales)',
              icon: Icons.point_of_sale,
              color: Colors.blue,
              onTap: () => Navigator.pushNamed(context, '/sales'),
            ),
            _buildDashboardButton(
              context,
              title: 'Inventory Tracking',
              icon: Icons.inventory,
              color: Colors.pink,
              onTap: () => Navigator.pushNamed(context, '/inventory'),
            ),
            _buildDashboardButton(
              context,
              title: 'Reports',
              icon: Icons.bar_chart,
              color: Colors.orange,
              onTap: () => Navigator.pushNamed(context, '/reports'),
            ),
            _buildDashboardButton(
              context,
              title: 'User Profile',
              icon: Icons.person,
              color: Colors.purple,
              onTap: () => Navigator.pushNamed(context, '/profile'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardButton(BuildContext context,
      {required String title,
      required IconData icon,
      required Color color,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            )
          ],
        ),
      ),
    );
  }
}
