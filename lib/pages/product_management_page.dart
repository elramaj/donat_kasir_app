import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/product.dart';

class ProductManagementPage extends StatefulWidget {
  @override
  _ProductManagementPageState createState() => _ProductManagementPageState();
}

class _ProductManagementPageState extends State<ProductManagementPage> {
  late Box<DonatProduct> productsBox;
  final _formKey = GlobalKey<FormState>();
  
  // Controller untuk form
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _categoryController = TextEditingController();
  
  String _selectedCategory = 'Classic';
  bool _isEditing = false;
  String _editingProductId = '';

  @override
  void initState() {
    super.initState();
    productsBox = Hive.box<DonatProduct>('products');
  }

  void _addProduct() {
    if (_formKey.currentState!.validate()) {
      final newProduct = DonatProduct(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        price: double.parse(_priceController.text),
        category: _selectedCategory,
      );

      productsBox.add(newProduct);
      _resetForm();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Produk berhasil ditambahkan!')),
      );
    }
  }

  void _editProduct(DonatProduct product) {
    setState(() {
      _isEditing = true;
      _editingProductId = product.id;
      _nameController.text = product.name;
      _priceController.text = product.price.toString();
      _selectedCategory = product.category;
    });
  }

  void _updateProduct() {
    if (_formKey.currentState!.validate()) {
      final productIndex = productsBox.values.toList().indexWhere(
        (p) => p.id == _editingProductId,
      );

      if (productIndex != -1) {
        final updatedProduct = DonatProduct(
          id: _editingProductId,
          name: _nameController.text,
          price: double.parse(_priceController.text),
          category: _selectedCategory,
        );

        productsBox.putAt(productIndex, updatedProduct);
        _resetForm();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Produk berhasil diupdate!')),
        );
      }
    }
  }

  void _deleteProduct(DonatProduct product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus Produk'),
        content: Text('Yakin hapus ${product.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              final productIndex = productsBox.values.toList().indexWhere(
                (p) => p.id == product.id,
              );
              
              if (productIndex != -1) {
                productsBox.deleteAt(productIndex);
                Navigator.pop(context);
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Produk dihapus!')),
                );
              }
            },
            child: Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _resetForm() {
    setState(() {
      _isEditing = false;
      _editingProductId = '';
      _nameController.clear();
      _priceController.clear();
      _selectedCategory = 'Classic';
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Management Produk Donat'),
        backgroundColor: Colors.orange,
        actions: [
          if (_isEditing)
            IconButton(
              icon: Icon(Icons.close),
              onPressed: _resetForm,
            ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Form Tambah/Edit Produk
            Card(
              elevation: 2,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Text(
                        _isEditing ? 'Edit Produk' : 'Tambah Produk Baru',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 16),
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Nama Donat',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Nama donat harus diisi';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 12),
                      TextFormField(
                        controller: _priceController,
                        decoration: InputDecoration(
                          labelText: 'Harga',
                          border: OutlineInputBorder(),
                          prefixText: 'Rp ',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Harga harus diisi';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Harga harus angka';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        decoration: InputDecoration(
                          labelText: 'Kategori',
                          border: OutlineInputBorder(),
                        ),
                        items: ['Classic', 'Premium', 'Special'].map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value!;
                          });
                        },
                      ),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isEditing ? _updateProduct : _addProduct,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                padding: EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: Text(
                                _isEditing ? 'UPDATE PRODUK' : 'TAMBAH PRODUK',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                          if (_isEditing) ...[
                            SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _resetForm,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey,
                                padding: EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: Text(
                                'BATAL',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 16),
            
            // List Produk
            Expanded(
              child: ValueListenableBuilder<Box<DonatProduct>>(
                valueListenable: productsBox.listenable(),
                builder: (context, box, widget) {
                  final products = box.values.toList().cast<DonatProduct>();
                  
                  if (products.isEmpty) {
                    return Center(
                      child: Text(
                        'Belum ada produk\nTambahkan produk donat pertama kamu!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }
                  
                  return ListView.builder(
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return Card(
                        margin: EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Icon(Icons.donut_large, color: Colors.orange),
                          title: Text(product.name),
                          subtitle: Text(
                            'Rp ${product.price.toStringAsFixed(0)} • ${product.category}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _editProduct(product),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteProduct(product),
                              ),
                            ],
                          ),
                        ),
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