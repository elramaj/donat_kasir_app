import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/product.dart';

class TransactionHistoryPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('History Transaksi'),
        backgroundColor: Colors.orange,
      ),
      body: ValueListenableBuilder<Box<Transaction>>(
        valueListenable: Hive.box<Transaction>('transactions').listenable(),
        builder: (context, box, widget) {
          final transactions = box.values.toList().cast<Transaction>();
          transactions.sort((a, b) => b.date.compareTo(a.date)); // Urutkan terbaru dulu
          
          if (transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Belum ada transaksi',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  Text(
                    'Transaksi akan muncul di sini',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }
          
          // Hitung total pendapatan
          final totalRevenue = transactions.fold(0.0, (sum, transaction) => sum + transaction.totalAmount);
          
          return Column(
            children: [
              // Summary Card
              Container(
                padding: EdgeInsets.all(16),
                color: Colors.orange[50],
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem('Total Transaksi', '${transactions.length}'),
                    _buildStatItem('Total Pendapatan', 'Rp ${totalRevenue.toStringAsFixed(0)}'),
                  ],
                ),
              ),
              
              // List Transaksi
              Expanded(
                child: ListView.builder(
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final transaction = transactions[index];
                    return _buildTransactionCard(transaction, context);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
  
  Widget _buildStatItem(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.orange[700],
          ),
        ),
      ],
    );
  }
  
  Widget _buildTransactionCard(Transaction transaction, BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(transaction.date),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[700],
                  ),
                ),
                Chip(
                  label: Text(
                    transaction.paymentMethod,
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                  backgroundColor: Colors.orange,
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'Rp ${transaction.totalAmount.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.green[700],
              ),
            ),
            if (transaction.customerName.isNotEmpty) ...[
              SizedBox(height: 4),
              Text(
                'Customer: ${transaction.customerName}',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
            SizedBox(height: 8),
// Di dalam _buildTransactionCard, ganti bagian map items:
...transaction.items.map((item) => Padding(
  padding: EdgeInsets.symmetric(vertical: 2),
  child: Text(
    '• ${item.productName} (${item.quantity}x) - Rp ${(item.productPrice * item.quantity).toStringAsFixed(0)}',
    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
  ),
)).toList(),
          ],
        ),
      ),
    );
  }
  
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}