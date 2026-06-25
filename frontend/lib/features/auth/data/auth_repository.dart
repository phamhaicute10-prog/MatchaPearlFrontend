import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../../../core/api_config.dart';

class AuthRepository {
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/login'),
      headers: ApiConfig.headers,
      body: jsonEncode({
        'username': username,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Đăng nhập thất bại');
    }
  }

  Future<Map<String, dynamic>> register(String username, String password, String fullName, String phone, String email) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/register'),
      headers: ApiConfig.headers,
      body: jsonEncode({
        'username': username,
        'password': password,
        'fullName': fullName,
        'phone': phone,
        'email': email,
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Đăng ký thất bại');
    }
  }

  Future<Map<String, dynamic>> updateProfile(int userId, String fullName, String phone, String email, String? payosClientId, String? payosApiKey, String? payosChecksumKey, XFile? avatarFile) async {
    final request = http.MultipartRequest('PUT', Uri.parse('${ApiConfig.baseUrl}/api/update-profile'));
    
    // Add headers
    request.headers.addAll(ApiConfig.headers);
    request.headers['Content-Type'] = 'multipart/form-data';
    
    // Add fields
    request.fields['userId'] = userId.toString();
    request.fields['fullName'] = fullName;
    request.fields['phone'] = phone;
    request.fields['email'] = email;
    if (payosClientId != null) request.fields['payosClientId'] = payosClientId;
    if (payosApiKey != null) request.fields['payosApiKey'] = payosApiKey;
    if (payosChecksumKey != null) request.fields['payosChecksumKey'] = payosChecksumKey;

    // Add file
    if (avatarFile != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'avatar',
        avatarFile.path,
      ));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Cập nhật thất bại');
    }
  }

  Future<void> changePassword(int userId, String oldPassword, String newPassword) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/api/change-password'),
      headers: ApiConfig.headers,
      body: jsonEncode({
        'userId': userId,
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      }),
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Đổi mật khẩu thất bại');
    }
  }

  Future<String> forgotPassword(String email) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/forgot-password'),
      headers: ApiConfig.headers,
      body: jsonEncode({'email': email}),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return data['message'] ?? 'Thành công';
    } else {
      throw Exception(data['message'] ?? 'Có lỗi xảy ra');
    }
  }
}

