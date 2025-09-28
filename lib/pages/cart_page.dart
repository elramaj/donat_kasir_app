import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/product.dart';

class CartPage extends StatefulWidget {
  final List<CartItem> cartItems;
  final double totalPrice;
  final VoidCallback onTransactionSuccess; // ← TAMBAH INI

  const CartPage({
    required this.cartItems,
    required this.totalPrice,
    required this.onTransactionSuccess, // ← TAMBAH INI
  });

  @override
  _CartPageState createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  String _paymentMethod = 'Cash';
  final _customerNameController = TextEditingController();

  void _processPayment() {
    if (widget.cartItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Keranjang kosong!')),
      );
      return;
    }

    // Simpan transaksi ke database
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      items: widget.cartItems.map((item) => CartItem(
        productId: item.productId,
        productName: item.productName,
        productPrice: item.productPrice,
        quantity: item.quantity,
      )).toList(),
      totalAmount: widget.totalPrice,
      paymentMethod: _paymentMethod,
      customerName: _customerNameController.text,
    );

    final transactionsBox = Hive.box<Transaction>('transactions');
    transactionsBox.add(transaction);

    _showSuccessDialog(context);
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Transaksi Berhasil!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total: Rp ${widget.totalPrice.toStringAsFixed(0)}'),
            SizedBox(height: 8),
            Text('Metode: $_paymentMethod'),
            if (_customerNameController.text.isNotEmpty)
              Text('Customer: ${_customerNameController.text}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Panggil callback untuk reset keranjang ← TAMBAH INI
              widget.onTransactionSuccess();
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Keranjang Belanja'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: widget.cartItems.length,
              itemBuilder: (context, index) {
                final item = widget.cartItems[index];
                return ListTile(
                  leading: Icon(Icons.donut_large),
                  title: Text(item.productName),
                  subtitle: Text('Rp ${item.productPrice.toStringAsFixed(0)} x ${item.quantity}'),
                  trailing: Text(
                    'Rp ${(item.productPrice * item.quantity).toStringAsFixed(0)}',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),
          ),
          
          // Form Customer & Payment
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Column(
              children: [
                TextField(
                  controller: _customerNameController,
                  decoration: InputDecoration(
                    labelText: 'Nama Customer (Opsional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _paymentMethod,
                  decoration: InputDecoration(
                    labelText: 'Metode Pembayaran',
                    border: OutlineInputBorder(),
                  ),
                  items: ['Cash', 'Transfer Bank', 'QRIS'].map((method) {
                    return DropdownMenuItem(
                      value: method,
                      child: Text(method),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _paymentMethod = value!;
                    });
                  },
                ),
                SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Belanja:',
                      style: TextStyle(fontSize: 18),
                    ),
                    Text(
                      'Rp ${widget.totalPrice.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[700],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _processPayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: Text(
                      'PROSES PEMBAYARAN',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    super.dispose();
  }
}