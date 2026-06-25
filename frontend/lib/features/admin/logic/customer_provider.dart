import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../core/api_config.dart';
import '../../../core/models.dart';

class CustomerProvider extends ChangeNotifier {
  List<Customer> _customers = [];
  List<Customer> get customers => _customers;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Customer? _currentCustomer;
  Customer? get currentCustomer => _currentCustomer;

  Future<void> fetchCustomers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/customers'),
        headers: ApiConfig.headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          _customers = (data['customers'] as List).map((json) => Customer.fromJson(json)).toList();
        }
      } else {
        _errorMessage = 'Lỗi tải danh sách khách hàng';
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> searchCustomerByPhone(String phone) async {
    _isLoading = true;
    _errorMessage = null;
    _currentCustomer = null;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/customers/search?phone=$phone'),
        headers: ApiConfig.headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          _currentCustomer = Customer.fromJson(data['customer']);
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearCurrentCustomer() {
    _currentCustomer = null;
    notifyListeners();
  }

  Future<bool> createCustomer(String fullName, String phone, {String? email, String? password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/customers'),
        headers: ApiConfig.headers,
        body: jsonEncode({
          'fullName': fullName,
          'phone': phone,
          if (email != null && email.isNotEmpty) 'email': email,
          if (password != null && password.isNotEmpty) 'password': password,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 201 && data['success']) {
        await fetchCustomers(); // Refresh list
        await searchCustomerByPhone(phone); // Select the new customer
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Lỗi thêm khách hàng';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateCustomer(int id, String fullName, String phone, {String? email, String? password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/api/customers/$id'),
        headers: ApiConfig.headers,
        body: jsonEncode({
          'fullName': fullName,
          'phone': phone,
          if (email != null && email.isNotEmpty) 'email': email,
          if (password != null && password.isNotEmpty) 'password': password,
        }),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success']) {
        await fetchCustomers();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Lỗi cập nhật khách hàng';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCustomer(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/api/customers/$id'),
        headers: ApiConfig.headers,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success']) {
        await fetchCustomers();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Lỗi xóa khách hàng';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
