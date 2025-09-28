import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import 'cart_page.dart';
import 'product_management_page.dart';
import 'transaction_history_page.dart';

class KasirPage extends StatefulWidget {
  @override
  _KasirPageState createState() => _KasirPageState();
}

class _KasirPageState extends State<KasirPage> {
  late Box<DonatProduct> productsBox;
  List<CartItem> cartItems = [];

  @override
  void initState() {
    super.initState();
    productsBox = Hive.box<DonatProduct>('products');
    _initializeProducts();
  }

  void _initializeProducts() {
    if (productsBox.isEmpty) {
      final sampleProducts = [
        DonatProduct(id: '1', name: 'Donat Coklat', price: 5000, category: 'Classic'),
        DonatProduct(id: '2', name: 'Donat Keju', price: 6000, category: 'Classic'),
        DonatProduct(id: '3', name: 'Donat Greentea', price: 7000, category: 'Premium'),
        DonatProduct(id: '4', name: 'Donat Red Velvet', price: 8000, category: 'Premium'),
      ];
      
      for (final product in sampleProducts) {
        productsBox.add(product);
      }
    }
  }

  void _addToCart(DonatProduct product) {
    setState(() {
      final existingItemIndex = cartItems.indexWhere(
        (item) => item.productId == product.id,
      );

      if (existingItemIndex != -1) {
        cartItems[existingItemIndex].quantity++;
        cartItems[existingItemIndex].save();
      } else {
        final newCartItem = CartItem(
          productId: product.id,
          productName: product.name,
          productPrice: product.price,
          quantity: 1,
        );
        cartItems.add(newCartItem);
      }
    });
  }

  // TAMBAH METHOD INI ↓
  void _resetCart() {
    setState(() {
      cartItems.clear();
    });
  }

  double get _totalPrice {
    return cartItems.fold(0, (sum, item) => sum + (item.productPrice * item.quantity));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Kasir Donat DEEL'),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TransactionHistoryPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.inventory_2),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductManagementPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: Badge(
              label: Text(cartItems.length.toString()),
              child: Icon(Icons.shopping_cart),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CartPage(
                    cartItems: cartItems,
                    totalPrice: _totalPrice,
                    onTransactionSuccess: _resetCart, // ← TAMBAH INI
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: Rp ${_totalPrice.toStringAsFixed(0)}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${cartItems.length} Items',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<Box<DonatProduct>>(
              valueListenable: productsBox.listenable(),
              builder: (context, box, widget) {
                final products = box.values.toList().cast<DonatProduct>();
                
                return GridView.builder(
                  padding: EdgeInsets.all(16),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ProductCard(
                      product: product,
                      onTap: () => _addToCart(product),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}