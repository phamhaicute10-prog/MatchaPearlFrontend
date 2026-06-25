class User {
  final int id;
  final String username;
  final String fullName;

  User({required this.id, required this.username, required this.fullName});

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['UserID'],
        username: json['Username'],
        fullName: json['FullName'],
      );
}

class Category {
  final int id;
  final String name;

  Category({required this.id, required this.name});

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: int.tryParse(json['CategoryID']?.toString() ?? '0') ?? 0,
        name: json['CategoryName']?.toString() ?? '',
      );
}

class Product {
  final int id;
  final int categoryId;
  final String name;
  final double basePrice;
  final String? image;
  final String? description;
  final int status;
  final List<dynamic>? recipes;

  Product({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.basePrice,
    this.image,
    this.description,
    required this.status,
    this.recipes,
  });

    factory Product.fromJson(Map<String, dynamic> json) {
      var statusValue = json['Status'] ?? json['status'] ?? json['STATUS'];
      
      return Product(
        id: int.tryParse(json['ProductID']?.toString() ?? '0') ?? 0,
        categoryId: int.tryParse(json['CategoryID']?.toString() ?? '0') ?? 0,
        name: json['ProductName']?.toString() ?? '',
        basePrice: double.tryParse(json['BasePrice']?.toString() ?? '0') ?? 0,
        image: json['Image']?.toString(),
        description: json['Description']?.toString(),
        status: int.tryParse(statusValue?.toString() ?? '1') ?? 1,
        recipes: json['recipes'] as List<dynamic>?,
      );
    }
}

class Topping {
  final int id;
  final String name;
  final double price;
  final String? description;
  final String? image;
  final int status;
  final List<dynamic>? recipes;

  Topping({
    required this.id,
    required this.name,
    required this.price,
    this.description,
    this.image,
    required this.status,
    this.recipes,
  });

  factory Topping.fromJson(Map<String, dynamic> json) {
    var statusValue = json['Status'] ?? json['status'] ?? json['STATUS'];
    return Topping(
      id: int.tryParse(json['ToppingID']?.toString() ?? '0') ?? 0,
      name: json['ToppingName']?.toString() ?? '',
      price: double.tryParse(json['Price']?.toString() ?? '0') ?? 0,
      description: json['Description']?.toString(),
      image: json['Image']?.toString(),
      status: int.tryParse(statusValue?.toString() ?? '1') ?? 1,
      recipes: json['recipes'] as List<dynamic>?,
    );
  }
}

class OrderItem {
  final int? id;
  final Product product;
  final String sugarLevel;
  final String iceLevel;
  int quantity;
  final List<Topping> toppings;

  OrderItem({
    this.id,
    required this.product,
    required this.sugarLevel,
    required this.iceLevel,
    required this.quantity,
    this.toppings = const [],
  });

  double get subTotal {
    double toppingTotal = toppings.fold(0, (sum, item) => sum + item.price);
    return (product.basePrice + toppingTotal) * quantity;
  }
}

class Order {
  final int? id;
  final int userId;
  final double totalAmount;
  final String paymentMethod;
  final List<OrderItem> items;
  final DateTime? createdAt;

  Order({
    this.id,
    required this.userId,
    required this.totalAmount,
    required this.paymentMethod,
    required this.items,
    this.createdAt,
  });
}

class Customer {
  final int id;
  final String fullName;
  final String phone;
  final String? email;
  final double totalPoints;
  final String? membershipLevel;
  final int orderCount;
  final double totalSpent;
  final String? lastOrderDate;

  Customer({
    required this.id,
    required this.fullName,
    required this.phone,
    this.email,
    required this.totalPoints,
    this.membershipLevel,
    this.orderCount = 0,
    this.totalSpent = 0,
    this.lastOrderDate,
  });

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    id: int.tryParse(json['CustomerID']?.toString() ?? '0') ?? 0,
    fullName: json['FullName']?.toString() ?? '',
    phone: json['Phone']?.toString() ?? '',
    email: json['Email']?.toString(),
    totalPoints: double.tryParse(json['TotalPoints']?.toString() ?? '0') ?? 0,
    membershipLevel: json['MembershipLevel']?.toString(),
    orderCount: int.tryParse(json['OrderCount']?.toString() ?? '0') ?? 0,
    totalSpent: double.tryParse(json['TotalSpent']?.toString() ?? '0') ?? 0,
    lastOrderDate: json['LastOrderDate']?.toString(),
  );
}
