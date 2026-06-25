import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../core/api_config.dart';

class OverviewProvider extends ChangeNotifier {
  bool isLoading = false;
  String? errorMessage;
  
  double totalRevenue = 0;
  double totalCost = 0;
  double netProfit = 0;
  List<dynamic> chartData = [];

  Future<void> fetchOverviewData({String? startDate, String? endDate}) async {
    isLoading = true;
    notifyListeners();

    try {
      String url = '${ApiConfig.baseUrl}/api/reports/overview';
      if (startDate != null && endDate != null) {
        url += '?startDate=$startDate&endDate=$endDate';
      }

      final response = await http.get(Uri.parse(url), headers: ApiConfig.headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          totalRevenue = double.tryParse(data['totalRevenue']?.toString() ?? '0') ?? 0;
          totalCost = double.tryParse(data['totalCost']?.toString() ?? '0') ?? 0;
          netProfit = double.tryParse(data['netProfit']?.toString() ?? '0') ?? 0;
          chartData = data['chartData'] ?? [];
          errorMessage = null;
        } else {
          errorMessage = data['error'] ?? 'Lỗi tải dữ liệu tổng quan';
        }
      } else {
        errorMessage = 'Lỗi kết nối máy chủ';
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
