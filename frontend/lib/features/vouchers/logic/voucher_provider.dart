import 'package:flutter/material.dart';
import '../data/voucher_model.dart';
import '../data/voucher_repository.dart';

class VoucherProvider with ChangeNotifier {
  final VoucherRepository _repository = VoucherRepository();
  List<Voucher> _vouchers = [];
  bool _isLoading = false;
  String _error = '';

  List<Voucher> get vouchers => _vouchers;
  bool get isLoading => _isLoading;
  String get error => _error;

  Future<void> fetchVouchers() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _vouchers = await _repository.getAllVouchers();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addVoucher(Voucher voucher) async {
    try {
      await _repository.createVoucher(voucher);
      await fetchVouchers();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateVoucher(Voucher voucher) async {
    try {
      await _repository.updateVoucher(voucher);
      await fetchVouchers();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteVoucher(int voucherId) async {
    try {
      await _repository.deleteVoucher(voucherId);
      await fetchVouchers();
    } catch (e) {
      rethrow;
    }
  }
}
