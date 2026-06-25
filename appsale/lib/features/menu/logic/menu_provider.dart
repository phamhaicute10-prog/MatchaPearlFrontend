import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/api_config.dart';

class MenuProvider with ChangeNotifier {
  List<dynamic> _products = [];
  List<dynamic> _categories = [];
  List<dynamic> _toppings = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<dynamic> get products => _products;
  List<dynamic> get categories => _categories;
  List<dynamic> get toppings => _toppings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchMenuData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Fetch categories
      final catResponse = await http.get(Uri.parse('${ApiConfig.baseUrl}/api/customers/categories'));
      if (catResponse.statusCode == 200) {
        _categories = jsonDecode(catResponse.body);
      }

      // Fetch products
      final prodResponse = await http.get(Uri.parse('${ApiConfig.baseUrl}/api/customers/products'));
      if (prodResponse.statusCode == 200) {
        _products = jsonDecode(prodResponse.body);
      }

      // Fetch toppings
      final topResponse = await http.get(Uri.parse('${ApiConfig.baseUrl}/api/customers/toppings'));
      if (topResponse.statusCode == 200) {
        _toppings = jsonDecode(topResponse.body);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Lỗi kết nối máy chủ khi tải thực đơn';
      _isLoading = false;
      notifyListeners();
    }
  }
}
