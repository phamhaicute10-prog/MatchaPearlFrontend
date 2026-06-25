import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/api_config.dart';

class CartItem {
  final int productId;
  final String name;
  final double price;
  final String image;
  int quantity;
  String sugarLevel;
  String iceLevel;
  List<dynamic> toppings; // Danh sách topping đã chọn

  CartItem({
    required this.productId,
    required this.name,
    required this.price,
    required this.image,
    this.quantity = 1,
    this.sugarLevel = '100%',
    this.iceLevel = '100%',
    this.toppings = const [],
  });

  double get subTotal {
    double toppingTotal = toppings.fold(0, (sum, t) => sum + (t['price'] as double));
    return (price + toppingTotal) * quantity;
  }
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];
  bool _isCheckingOut = false;
  String? _checkoutError;

  List<CartItem> get items => _items;
  bool get isCheckingOut => _isCheckingOut;
  String? get checkoutError => _checkoutError;

  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);
  
  double get totalAmount => _items.fold(0, (sum, item) => sum + item.subTotal);

  void addToCart(CartItem item) {
    // Tạo chữ ký (signature) cho toppings để so sánh chính xác
    final toppingSignature = (item.toppings.map((t) => t['id']).toList()..sort()).join(',');

    int index = _items.indexWhere((i) {
      final iToppingSignature = (i.toppings.map((t) => t['id']).toList()..sort()).join(',');
      return i.productId == item.productId && 
             i.sugarLevel == item.sugarLevel && 
             i.iceLevel == item.iceLevel &&
             iToppingSignature == toppingSignature;
    });
        
    if (index >= 0) {
      _items[index].quantity += item.quantity;
    } else {
      _items.add(item);
    }
    notifyListeners();
  }

  void updateQuantity(int index, int newQuantity) {
    if (newQuantity <= 0) {
      _items.removeAt(index);
    } else {
      _items[index].quantity = newQuantity;
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  Future<bool> checkout(String orderType, String address, String paymentMethod, int? voucherId) async {
    if (_items.isEmpty) return false;
    
    _isCheckingOut = true;
    _checkoutError = null;
    notifyListeners();

    try {
      final payload = {
        'orderType': orderType,
        'shippingAddress': address,
        'paymentMethod': paymentMethod,
        'voucherId': voucherId,
        'items': _items.map((e) => {
          'productId': e.productId,
          'quantity': e.quantity,
          'sugarLevel': e.sugarLevel,
          'iceLevel': e.iceLevel,
          'toppings': e.toppings.map((t) => {'toppingId': t['id']}).toList()
        }).toList()
      };

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/customers/orders'),
        headers: ApiConfig.headers,
        body: jsonEncode(payload),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success']) {
        _items.clear();
        _isCheckingOut = false;
        notifyListeners();
        return true;
      } else {
        _checkoutError = data['message'] ?? 'Đặt hàng thất bại';
        _isCheckingOut = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _checkoutError = 'Lỗi kết nối máy chủ';
      _isCheckingOut = false;
      notifyListeners();
      return false;
    }
  }
}
