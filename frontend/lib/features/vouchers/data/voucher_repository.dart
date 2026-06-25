import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/api_config.dart';
import 'voucher_model.dart';

class VoucherRepository {
  Future<List<Voucher>> getAllVouchers() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/api/vouchers'),
      headers: ApiConfig.headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Voucher.fromJson(json)).toList();
    } else {
      throw Exception('Không thể tải mã giảm giá');
    }
  }

  Future<void> createVoucher(Voucher voucher) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/api/vouchers'),
      headers: ApiConfig.headers,
      body: json.encode(voucher.toJson()),
    );

    if (response.statusCode != 201) {
      final data = json.decode(response.body);
      throw Exception(data['message'] ?? 'Lỗi khi tạo mã giảm giá');
    }
  }

  Future<void> updateVoucher(Voucher voucher) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/api/vouchers/${voucher.id}'),
      headers: ApiConfig.headers,
      body: json.encode(voucher.toJson()),
    );

    if (response.statusCode != 200) {
      final data = json.decode(response.body);
      throw Exception(data['message'] ?? 'Lỗi khi cập nhật mã giảm giá');
    }
  }

  Future<void> deleteVoucher(int voucherId) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/api/vouchers/$voucherId'),
      headers: ApiConfig.headers,
    );

    if (response.statusCode != 200) {
      final data = json.decode(response.body);
      throw Exception(data['message'] ?? 'Lỗi khi xóa mã giảm giá');
    }
  }
}
