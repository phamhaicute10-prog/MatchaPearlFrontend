import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../data/auth_repository.dart';
import '../../../core/api_config.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();
  
  bool isLoading = false;
  String? errorMessage;
  Map<String, dynamic>? currentUser;

  Future<bool> login(String username, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await _repository.login(username, password);
      currentUser = data['user'];
      ApiConfig.currentToken = data['token'];

      if (currentUser?['Status'] == 'inactive') {
        currentUser = null;
        throw Exception('Tài khoản của bạn đã bị vô hiệu hóa hoặc ngừng hoạt động.');
      }

      if (currentUser?['Role'] == 'staff') {
        ApiConfig.currentUserId = currentUser?['ManagerID'];
        ApiConfig.currentStaffId = currentUser?['UserID'];
      } else {
        ApiConfig.currentUserId = currentUser?['UserID'];
        ApiConfig.currentStaffId = null;
      }
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    currentUser = null;
    ApiConfig.currentUserId = null;
    ApiConfig.currentStaffId = null;
    ApiConfig.currentToken = null;
    notifyListeners();
  }

  Future<bool> register(String username, String password, String fullName, String phone, String email) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await _repository.register(username, password, fullName, phone, email);
      currentUser = data['user'];
      if (currentUser?['Role'] == 'staff') {
        ApiConfig.currentUserId = currentUser?['ManagerID'];
        ApiConfig.currentStaffId = currentUser?['UserID'];
      } else {
        ApiConfig.currentUserId = currentUser?['UserID'];
        ApiConfig.currentStaffId = null;
      }
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile(int userId, String fullName, String phone, String email, String? payosClientId, String? payosApiKey, String? payosChecksumKey, XFile? avatarFile) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.updateProfile(userId, fullName, phone, email, payosClientId, payosApiKey, payosChecksumKey, avatarFile);
      if (currentUser != null) {
        currentUser!['FullName'] = fullName;
        currentUser!['Phone'] = phone;
        currentUser!['Email'] = email;
        if (payosClientId != null) currentUser!['PayosClientId'] = payosClientId;
        if (payosApiKey != null) currentUser!['PayosApiKey'] = payosApiKey;
        if (payosChecksumKey != null) currentUser!['PayosChecksumKey'] = payosChecksumKey;
        if (result['avatarUrl'] != null) {
          currentUser!['Avatar'] = result['avatarUrl'];
        }
      }
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> changePassword(int userId, String oldPassword, String newPassword) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _repository.changePassword(userId, oldPassword, newPassword);
      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
      isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<String?> forgotPassword(String email) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final msg = await _repository.forgotPassword(email);
      isLoading = false;
      notifyListeners();
      return msg; // Success message
    } catch (e) {
      errorMessage = e.toString().replaceAll('Exception: ', '');
      isLoading = false;
      notifyListeners();
      return null;
    }
  }
}

