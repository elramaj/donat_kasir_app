import 'package:hive/hive.dart';

part 'product.g.dart';

@HiveType(typeId: 0)
class DonatProduct extends HiveObject {
  @HiveField(0)
  String id;
  
  @HiveField(1)
  String name;
  
  @HiveField(2)
  double price;
  
  @HiveField(3)
  String category;
  
  @HiveField(4)
  String imageUrl;
  
  @HiveField(5)
  bool isAvailable;

  DonatProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.imageUrl = '',
    this.isAvailable = true,
  });
}

@HiveType(typeId: 1)
class CartItem extends HiveObject {
  @HiveField(0)
  String productId;
  
  @HiveField(1)
  String productName;
  
  @HiveField(2)
  double productPrice;
  
  @HiveField(3)
  int quantity;

  CartItem({
    required this.productId,
    required this.productName,
    required this.productPrice,
    required this.quantity,
  });

  double get totalPrice => productPrice * quantity;
}

@HiveType(typeId: 2)
class Transaction extends HiveObject {
  @HiveField(0)
  String id;
  
  @HiveField(1)
  DateTime date;
  
  @HiveField(2)
  List<CartItem> items;
  
  @HiveField(3)
  double totalAmount;
  
  @HiveField(4)
  String paymentMethod;
  
  @HiveField(5)
  String customerName;

  Transaction({
    required this.id,
    required this.date,
    required this.items,
    required this.totalAmount,
    this.paymentMethod = 'Cash',
    this.customerName = '',
  });
}