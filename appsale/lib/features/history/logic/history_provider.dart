import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/api_config.dart';

class HistoryProvider with ChangeNotifier {
  List<dynamic> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<dynamic> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchOrders({bool isPolling = false}) async {
    if (!isPolling && _orders.isEmpty) {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();
    }

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/customers/me/orders'),
        headers: ApiConfig.headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success']) {
        _orders = data['data'];
      } else {
        _errorMessage = data['message'] ?? 'Lỗi tải lịch sử';
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Lỗi kết nối máy chủ';
      _isLoading = false;
      notifyListeners();
    }
  }
}
