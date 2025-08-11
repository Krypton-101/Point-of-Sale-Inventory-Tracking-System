import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
// import 'package:hive_flutter/hive_flutter.dart';
// import 'package:path_provider/path_provider.dart';
import 'package:pos_ims/Admin/admin_page.dart';
import 'package:pos_ims/firebase_options.dart';
import 'package:pos_ims/screens/inventory_screen.dart';
import 'package:pos_ims/screens/register_screen.dart';
import 'package:pos_ims/screens/reports_screen.dart';
import 'package:pos_ims/screens/sales_screen.dart';
import 'package:pos_ims/screens/user_profile_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // final dir = await getApplicationDocumentsDirectory();
  // Hive.init(dir.path);
  // await Hive.openBox('offline_sales');
  runApp(const POSApp());
}

class POSApp extends StatelessWidget {
  const POSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POS & Inventory System',
      theme: ThemeData(primarySwatch: Colors.blue),
      debugShowCheckedModeBanner: false,
      initialRoute: '/login',
      // initialRoute: '/admin',
      // initialRoute: '/dashboard',
      routes: {
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/register': (context) => const RegisterScreen(),
        '/sales': (context) => const SalesScreen(), 
        '/inventory': (context) => const InventoryScreen(), 
        '/reports': (context) => const ReportScreen(), 
        '/profile': (context) => const UserProfileScreen(),
        '/admin': (context) => const AdminPage(),
      },
    );
  }
}
