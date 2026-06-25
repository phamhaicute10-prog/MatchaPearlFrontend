import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../../../core/api_config.dart';

class KitchenProvider extends ChangeNotifier {
  List<dynamic> _pendingOrders = [];
  List<dynamic> _inProgressOrders = [];
  List<dynamic> _deliveringOrders = [];
  
  bool _isLoading = true;
  String? _errorMessage;
  Timer? _pollingTimer;

  List<dynamic> get pendingOrders => _pendingOrders;
  List<dynamic> get inProgressOrders => _inProgressOrders;
  List<dynamic> get deliveringOrders => _deliveringOrders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  KitchenProvider() {
    _startPolling();
  }

  void _startPolling() {
    fetchOrders();
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      fetchOrders(isPolling: true);
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchOrders({bool isPolling = false}) async {
    if (!isPolling) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/orders?limit=100'),
        headers: ApiConfig.headers
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final List<dynamic> allOrders = data['orders'] ?? [];
          
          _pendingOrders = allOrders.where((o) => o['Status'] == 'PENDING').toList();
          _inProgressOrders = allOrders.where((o) => o['Status'] == 'IN_PROGRESS').toList();
          _deliveringOrders = allOrders.where((o) => o['Status'] == 'DELIVERING').toList();
          
          _errorMessage = null;
        } else {
          _errorMessage = data['error'] ?? 'Lỗi tải đơn hàng';
        }
      } else {
        _errorMessage = 'Lỗi máy chủ: ${response.statusCode}';
      }
    } catch (e) {
      if (!isPolling) {
        _errorMessage = 'Lỗi kết nối: $e';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateOrderStatus(int orderId, String newStatus) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/api/orders/$orderId/status'),
        headers: ApiConfig.headers,
        body: jsonEncode({'status': newStatus})
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          await fetchOrders(); // Reload sau khi đổi trạng thái
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
