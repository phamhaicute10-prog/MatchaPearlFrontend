import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../../core/api_config.dart';

class RewardProvider with ChangeNotifier {
  List<dynamic> _availableRewards = [];
  List<dynamic> _myVouchers = [];
  List<dynamic> _pointHistory = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<dynamic> get availableRewards => _availableRewards;
  List<dynamic> get myVouchers => _myVouchers;
  List<dynamic> get pointHistory => _pointHistory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final futures = await Future.wait([
        http.get(Uri.parse('${ApiConfig.baseUrl}/api/customers/rewards'), headers: ApiConfig.headers),
        http.get(Uri.parse('${ApiConfig.baseUrl}/api/customers/me/vouchers'), headers: ApiConfig.headers),
        http.get(Uri.parse('${ApiConfig.baseUrl}/api/customers/me/point-history'), headers: ApiConfig.headers),
      ]);

      if (futures[0].statusCode == 200) _availableRewards = jsonDecode(futures[0].body)['data'];
      if (futures[1].statusCode == 200) _myVouchers = jsonDecode(futures[1].body)['data'];
      if (futures[2].statusCode == 200) _pointHistory = jsonDecode(futures[2].body)['data'];

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Lỗi kết nối máy chủ';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> exchangeReward(int voucherId) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/customers/rewards/exchange'),
        headers: ApiConfig.headers,
        body: jsonEncode({'voucherId': voucherId}),
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success']) {
        await fetchData(); // Tải lại dữ liệu sau khi đổi thành công
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Đổi quà thất bại';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Lỗi kết nối';
      notifyListeners();
      return false;
    }
  }
}
