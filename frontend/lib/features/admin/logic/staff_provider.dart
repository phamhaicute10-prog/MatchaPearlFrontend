import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../core/api_config.dart';

class StaffProvider extends ChangeNotifier {
  bool isLoading = false;
  String? errorMessage;
  
  List<dynamic> staffs = [];

  Future<void> fetchStaffs() async {
    isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/staffs'),
        headers: ApiConfig.headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        staffs = data['staffs'] ?? [];
        errorMessage = null;
      } else {
        errorMessage = 'Lỗi tải danh sách nhân viên';
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addStaff(String username, String password, String fullName, String phone, String email, String role, String status) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/staffs'),
        headers: ApiConfig.headers,
        body: json.encode({
          'username': username,
          'password': password,
          'fullName': fullName,
          'phone': phone,
          'email': email,
          'role': role,
          'status': status,
        }),
      );
      if (response.statusCode == 201) {
        await fetchStaffs();
        return true;
      } else {
        errorMessage = json.decode(response.body)['message'] ?? 'Lỗi thêm nhân viên';
        return false;
      }
    } catch (e) {
      errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> updateStaff(int id, String password, String fullName, String phone, String email, String role, String status) async {
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/api/staffs/$id'),
        headers: ApiConfig.headers,
        body: json.encode({
          'password': password,
          'fullName': fullName,
          'phone': phone,
          'email': email,
          'role': role,
          'status': status,
        }),
      );
      if (response.statusCode == 200) {
        await fetchStaffs();
        return true;
      } else {
        errorMessage = json.decode(response.body)['message'] ?? 'Lỗi cập nhật nhân viên';
        return false;
      }
    } catch (e) {
      errorMessage = e.toString();
      return false;
    }
  }

  Future<bool> deleteStaff(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/api/staffs/$id'),
        headers: ApiConfig.headers,
      );
      if (response.statusCode == 200) {
        await fetchStaffs();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
