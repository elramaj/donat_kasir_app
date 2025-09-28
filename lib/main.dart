import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'pages/kasir_page.dart';
import 'models/product.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register adapters
  Hive.registerAdapter(DonatProductAdapter());
  Hive.registerAdapter(TransactionAdapter());
  Hive.registerAdapter(CartItemAdapter());
  
  // Open boxes
  await Hive.openBox<DonatProduct>('products');
  await Hive.openBox<Transaction>('transactions');
  
  runApp(DonatKasirApp());
}

class DonatKasirApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Donat Kasir App',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        fontFamily: 'Inter',
      ),
      home: KasirPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}