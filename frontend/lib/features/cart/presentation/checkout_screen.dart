import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../../features/auth/logic/auth_provider.dart';
import '../../../core/api_config.dart';
import '../../../core/app_theme.dart';
import '../../../core/models.dart';
import '../../../shared/widgets/invoice_dialog.dart';
import '../../vouchers/logic/voucher_provider.dart';
import '../../vouchers/data/voucher_model.dart';
import '../../admin/logic/customer_provider.dart';

class CheckoutScreen extends StatefulWidget {
  final List<OrderItem> cart;
  final double totalAmount;

  const CheckoutScreen({super.key, required this.cart, required this.totalAmount});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _amountGivenStr = '0';
  String _selectedPaymentMethod = 'Tiền mặt';
  String _selectedOrderType = 'Tại chỗ';
  final NumberFormat _currencyFormat = NumberFormat('#,##0', 'vi_VN');
  Voucher? _selectedVoucher;
  double _discountAmount = 0;
  
  bool _usePoints = false;
  double _pointsDiscount = 0;
  Customer? _currentCustomer;

  double get _finalTotal {
    double total = widget.totalAmount - _discountAmount - _pointsDiscount;
    return total < 0 ? 0 : total;
  }
  
  double get _amountGiven => double.tryParse(_amountGivenStr) ?? 0;
  double get _returnAmount => _amountGiven > _finalTotal ? _amountGiven - _finalTotal : 0;

  Future<void> _calculateDiscount() async {
    if (_selectedVoucher == null) {
      setState(() {
        _discountAmount = 0;
      });
      return;
    }

    try {
      final itemsPayload = widget.cart.map((item) {
        return {
          'productId': item.product.id,
          'sugarLevel': item.sugarLevel,
          'iceLevel': item.iceLevel,
          'quantity': item.quantity,
          'toppings': item.toppings.map((t) => {'toppingId': t.id}).toList(),
        };
      }).toList();

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/orders/calculate'),
        headers: ApiConfig.headers,
        body: jsonEncode({
          'items': itemsPayload,
          'voucherId': _selectedVoucher!.id,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          setState(() {
            _discountAmount = double.parse(data['discountAmount'].toString());
            if (_amountGivenStr == widget.totalAmount.toInt().toString()) {
               _amountGivenStr = _finalTotal.toInt().toString();
            }
          });
        }
      }
    } catch (e) {
      print('Lỗi tính toán giảm giá: $e');
    }
  }

  void _showVoucherSelectionDialog() {
    context.read<VoucherProvider>().fetchVouchers();

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: 500,
            height: 500,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Chọn Mã Giảm Giá', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                const SizedBox(height: 16),
                Expanded(
                  child: Consumer<VoucherProvider>(
                    builder: (context, provider, child) {
                      if (provider.isLoading) return const Center(child: CircularProgressIndicator());
                      
                      final activeVouchers = provider.vouchers.where((v) => v.status == 1).toList();
                      if (activeVouchers.isEmpty) return const Center(child: Text('Không có mã giảm giá nào khả dụng.'));
                      
                      return ListView.builder(
                        itemCount: activeVouchers.length,
                        itemBuilder: (context, index) {
                          final v = activeVouchers[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              title: Text(v.code, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.greenHighlight)),
                              subtitle: Text(v.description),
                              trailing: ElevatedButton(
                                  onPressed: () async {
                                    setState(() => _selectedVoucher = v);
                                    await _calculateDiscount();
                                    if (context.mounted) Navigator.pop(context);
                                  },
                                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.greenHighlight, foregroundColor: Colors.white),
                                child: const Text('Áp dụng'),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    setState(() => _selectedVoucher = null);
                    await _calculateDiscount();
                    if (context.mounted) Navigator.pop(context);
                  },
                  icon: const Icon(Icons.cancel, color: Colors.white, size: 18),
                  label: const Text('Bỏ chọn mã', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }



  void _showVietQRDialog() {
    String? qrCode;
    int? orderCodeValue;
    String? errorMessage;
    bool isLoading = true;
    Timer? checkStatusTimer;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            
            // Function to fetch QR code from backend
            Future<void> fetchPayOSLink() async {
              try {
                // Sinh mã orderId ảo để đẩy lên PayOS tránh trùng lặp
                final int dummyOrderCode = int.parse(DateTime.now().millisecondsSinceEpoch.toString().substring(5));

                final response = await http.post(
                  Uri.parse('${ApiConfig.baseUrl}/api/payment/create-payos-link'),
                  headers: ApiConfig.headers,
                  body: jsonEncode({
                    'amount': _finalTotal.toInt(),
                    'description': 'Thanh toan don hang',
                    'orderId': dummyOrderCode,
                  }),
                );

                if (response.statusCode == 200) {
                  final data = jsonDecode(response.body);
                  if (data['success'] == true) {
                    setDialogState(() {
                      qrCode = data['qrCode'];
                      orderCodeValue = data['orderCode'];
                      isLoading = false;
                    });

                    // Start polling payment status once orderCode is available
                    if (orderCodeValue != null) {
                      checkStatusTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
                        try {
                          final statusResponse = await http.get(
                            Uri.parse('${ApiConfig.baseUrl}/api/payment/status/$orderCodeValue'),
                          );
                          if (statusResponse.statusCode == 200) {
                            final statusData = jsonDecode(statusResponse.body);
                            if (statusData['success'] == true && statusData['paid'] == true) {
                              timer.cancel();
                              
                              if (context.mounted) {
                                Navigator.pop(context); // Close the QR dialog
                                
                                // Submit order only when successfully paid
                                setState(() {
                                  _selectedPaymentMethod = 'Chuyển khoản';
                                });
                                await _submitOrderAndShowInvoice();
                              }
                            }
                          }
                        } catch (e) {
                          print('Error polling status: $e');
                        }
                      });
                    }
                  } else {
                    setDialogState(() {
                      errorMessage = data['error'] ?? 'Lỗi từ PayOS';
                      isLoading = false;
                    });
                  }
                } else {
                  setDialogState(() {
                    errorMessage = 'Lỗi kết nối Server (Mã: ${response.statusCode})';
                    isLoading = false;
                  });
                }
              } catch (e) {
                setDialogState(() {
                  errorMessage = 'Lỗi kết nối: ${e.toString()}';
                  isLoading = false;
                });
              }
            }

            // Start fetching if we haven't loaded yet and have no error
            if (isLoading && qrCode == null && errorMessage == null) {
              fetchPayOSLink();
            }

            String qrUrl = '';
            if (qrCode != null) {
              qrUrl = 'https://quickchart.io/qr?text=${Uri.encodeComponent(qrCode!)}&size=300';
            }

            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Container(
                width: 450,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('QUÉT MÃ THANH TOÁN', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                      const SizedBox(height: 4),
                      const Text('VietQR - Thanh toán tự động qua PayOS', style: TextStyle(fontSize: 12, color: AppTheme.lightBrown)),
                      const SizedBox(height: 16),
                      Container(
                        width: 274,
                        height: 274,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.sidebarBackground, width: 2),
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(color: AppTheme.greenHighlight)
                            : errorMessage != null
                                ? Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.error_outline, color: Colors.red, size: 48),
                                      const SizedBox(height: 12),
                                      Text(
                                        errorMessage!,
                                        style: const TextStyle(color: Colors.red, fontSize: 13),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 12),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.greenHighlight),
                                        onPressed: () {
                                          setDialogState(() {
                                            isLoading = true;
                                            errorMessage = null;
                                          });
                                        },
                                        child: const Text('Thử lại', style: TextStyle(color: Colors.white)),
                                      )
                                    ],
                                  )
                                : Image.network(
                                    qrUrl,
                                    width: 250,
                                    height: 250,
                                    fit: BoxFit.contain,
                                    loadingBuilder: (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return const Center(child: CircularProgressIndicator(color: AppTheme.greenHighlight));
                                    },
                                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                                  ),
                      ),
                      const SizedBox(height: 16),
                      Text('${_currencyFormat.format(_finalTotal)} VNĐ', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.greenHighlight)),
                      const SizedBox(height: 4),
                      const Text('Vui lòng quét mã để thực hiện chuyển khoản', style: TextStyle(fontSize: 11, color: AppTheme.lightBrown)),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () async {
                          checkStatusTimer?.cancel();
                          if (context.mounted) {
                            Navigator.pop(context); // Tắt bảng QR
                            // Giữ nguyên giỏ hàng để có thể chọn Tiền mặt
                          }
                        },
                        child: const Text('Hủy', style: TextStyle(color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    ).then((_) {
      checkStatusTimer?.cancel();
    });
  }

  void _onNumpadPress(String val) {
    setState(() {
      if (val == 'C') {
        _amountGivenStr = '0';
      } else if (val == 'BACK') {
        if (_amountGivenStr.length > 1) {
          _amountGivenStr = _amountGivenStr.substring(0, _amountGivenStr.length - 1);
        } else {
          _amountGivenStr = '0';
        }
      } else {
        if (_amountGivenStr == '0') {
          _amountGivenStr = val;
        } else {
          _amountGivenStr += val;
        }
      }
    });
  }

  void _onQuickAmount(double amount) {
    setState(() {
      _amountGivenStr = amount.toInt().toString();
    });
  }

  @override
  void initState() {
    super.initState();
    _amountGivenStr = widget.totalAmount.toInt().toString();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cart.isEmpty) {
      return Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: AppTheme.creamBackground,
        appBar: AppBar(
          backgroundColor: AppTheme.creamBackground,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.greenHighlight),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('Thanh toán', style: TextStyle(color: AppTheme.darkBrown, fontWeight: FontWeight.bold)),
        ),
        body: const Center(child: Text('Giỏ hàng trống', style: TextStyle(color: AppTheme.lightBrown))),
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppTheme.creamBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: AppTheme.greenHighlight),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Matcha Pearl', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppTheme.greenHighlight, fontStyle: FontStyle.italic)),
                      Text('THANH TOÁN CHI TIẾT', style: TextStyle(fontSize: 10, letterSpacing: 2, color: AppTheme.lightBrown)),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.sidebarBackground,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.person, size: 16, color: AppTheme.greenHighlight),
                        SizedBox(width: 8),
                        Text('Nhân viên: Matcha', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Icon(Icons.settings, color: AppTheme.darkBrown),
                ],
              ),
              const SizedBox(height: 24),

              // Main Content
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Panel (Order Details)
                    Expanded(
                      flex: 12,
                      child: Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: AppTheme.creamBackground,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Phiếu thanh toán', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                            const SizedBox(height: 8),
                            Text('Mã đơn: #ORD-${DateFormat('yyyyMMdd').format(DateTime.now())} • ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}', style: const TextStyle(color: AppTheme.lightBrown)),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Text('Loại đơn:', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                                const SizedBox(width: 16),
                                _buildOrderTypeChip('Tại chỗ'),
                                const SizedBox(width: 12),
                                _buildOrderTypeChip('Mang về'),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Items List
                            Expanded(
                              child: ListView.builder(
                                itemCount: widget.cart.length,
                                itemBuilder: (context, index) {
                                  final item = widget.cart[index];
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 24),
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 5))
                                      ]
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(item.product.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                                                  const SizedBox(width: 8),
                                                  Text('x${item.quantity}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.greenHighlight)),
                                                ],
                                              ),
                                              const SizedBox(height: 12),
                                              Text('• Đường: ${item.sugarLevel}', style: const TextStyle(color: AppTheme.lightBrown)),
                                              Text('• Đá: ${item.iceLevel}', style: const TextStyle(color: AppTheme.lightBrown)),
                                              if (item.toppings.isNotEmpty)
                                                Text('• Topping: ${item.toppings.map((e) => e.name).join(", ")}', style: const TextStyle(color: AppTheme.lightBrown)),
                                            ],
                                          ),
                                        ),
                                        Text('${_currencyFormat.format(item.subTotal)} VNĐ', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),

                            // Summary
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Tổng tiền hàng', style: TextStyle(color: AppTheme.lightBrown, fontSize: 16)),
                                Text('${_currencyFormat.format(widget.totalAmount)} VNĐ', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.lightBrown, fontSize: 16)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Mã giảm giá', style: TextStyle(color: AppTheme.lightBrown, fontSize: 16)),
                                InkWell(
                                  onTap: _showVoucherSelectionDialog,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: _selectedVoucher != null ? AppTheme.greenHighlight.withOpacity(0.1) : Colors.grey[200],
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: _selectedVoucher != null ? AppTheme.greenHighlight : Colors.grey[300]!)
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          _selectedVoucher != null ? _selectedVoucher!.code : 'Chọn mã',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold, 
                                            color: _selectedVoucher != null ? AppTheme.greenHighlight : AppTheme.darkBrown
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(Icons.arrow_forward_ios, size: 14, color: AppTheme.lightBrown),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (_discountAmount > 0) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Được giảm', style: TextStyle(color: AppTheme.lightBrown, fontSize: 16)),
                                  Text('-${_currencyFormat.format(_discountAmount)} VNĐ', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 16)),
                                ],
                              ),
                            ],
                            const SizedBox(height: 16),
                            _buildCustomerSection(),
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.green[50],
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('KHÁCH CẦN TRẢ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.greenHighlight)),
                                  Text('${_currencyFormat.format(_finalTotal)} VNĐ', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppTheme.darkBrown)),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 24),

                    // Right Panel (Payment Calculation)
                    Expanded(
                      flex: 10,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.sidebarBackground,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Given / Return Amounts
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('TIỀN KHÁCH ĐƯA', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
                                        const SizedBox(height: 4),
                                        Text(_currencyFormat.format(_amountGiven), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(color: AppTheme.greenHighlight, borderRadius: BorderRadius.circular(16)),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('TIỀN TRẢ LẠI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white70)),
                                        const SizedBox(height: 4),
                                        Text(_currencyFormat.format(_returnAmount), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Numpad (Expanded để lấp đầy khoảng trống)
                            Expanded(
                              child: Column(
                                children: [
                                  Expanded(child: Row(children: [ _buildNumpadBtn('1'), const SizedBox(width: 8), _buildNumpadBtn('2'), const SizedBox(width: 8), _buildNumpadBtn('3') ])),
                                  const SizedBox(height: 8),
                                  Expanded(child: Row(children: [ _buildNumpadBtn('4'), const SizedBox(width: 8), _buildNumpadBtn('5'), const SizedBox(width: 8), _buildNumpadBtn('6') ])),
                                  const SizedBox(height: 8),
                                  Expanded(child: Row(children: [ _buildNumpadBtn('7'), const SizedBox(width: 8), _buildNumpadBtn('8'), const SizedBox(width: 8), _buildNumpadBtn('9') ])),
                                  const SizedBox(height: 8),
                                  Expanded(child: Row(children: [ 
                                    _buildNumpadBtn('C', color: Colors.red[100], textColor: Colors.red), 
                                    const SizedBox(width: 8), 
                                    _buildNumpadBtn('0'), 
                                    const SizedBox(width: 8), 
                                    _buildNumpadBtn('BACK', icon: Icons.backspace) 
                                  ])),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Payment Methods
                            const Text('PHƯƠNG THỨC THANH TOÁN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                _buildPaymentMethod('Tiền mặt', Icons.money),
                                const SizedBox(width: 8),
                                _buildPaymentMethod('Thẻ', Icons.credit_card),
                                const SizedBox(width: 8),
                                _buildPaymentMethod('Chuyển khoản', Icons.account_balance),
                                const SizedBox(width: 8),
                                _buildPaymentMethod('Ví điện tử', Icons.account_balance_wallet),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Confirm Button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.greenHighlight,
                                  padding: const EdgeInsets.symmetric(vertical: 20),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                ),
                                onPressed: _submitOrderAndShowInvoice,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Text('XÁC NHẬN & IN HÓA ĐƠN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                                    SizedBox(width: 12),
                                    Icon(Icons.print, color: Colors.white),
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumpadBtn(String label, {Color? color, Color? textColor, IconData? icon}) {
    return Expanded(
      child: InkWell(
        onTap: () => _onNumpadPress(label),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: color ?? AppTheme.creamBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: icon != null 
              ? Icon(icon, color: AppTheme.darkBrown)
              : Text(label, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor ?? AppTheme.darkBrown)),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethod(String method, IconData icon) {
    bool isSelected = _selectedPaymentMethod == method;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _selectedPaymentMethod = method);
          if (method == 'Chuyển khoản') {
            _showVietQRDialog();
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.greenHighlight : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected ? [] : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)],
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.white : AppTheme.lightBrown),
              const SizedBox(height: 8),
              Text(method, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : AppTheme.darkBrown), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  final TextEditingController _phoneController = TextEditingController();

  Future<void> _handleCustomerSearch(String val) async {
    if (val.isEmpty) return;
    bool found = await context.read<CustomerProvider>().searchCustomerByPhone(val);
    if (found) {
      setState(() => _currentCustomer = context.read<CustomerProvider>().currentCustomer);
    } else {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Không tìm thấy khách hàng', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            content: Text('Số điện thoại $val chưa có trên hệ thống.\nVui lòng hướng dẫn khách hàng tự tải App và đăng ký tài khoản để được tích điểm.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context), 
                child: const Text('Đã hiểu', style: TextStyle(color: AppTheme.greenHighlight, fontWeight: FontWeight.bold))
              ),
            ],
          );
        }
      );
    }
  }

  Widget _buildOrderTypeChip(String type) {
    final isSelected = _selectedOrderType == type;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedOrderType = type;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.greenHighlight : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppTheme.greenHighlight : AppTheme.lightBrown),
        ),
        child: Text(
          type,
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.lightBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildCustomerSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Khách hàng thành viên', style: TextStyle(color: AppTheme.lightBrown, fontSize: 16)),
        const SizedBox(height: 8),
        if (_currentCustomer == null)
          TextField(
            controller: _phoneController,
            decoration: InputDecoration(
              hintText: 'Nhập SĐT để tích/tiêu điểm',
              suffixIcon: IconButton(
                icon: const Icon(Icons.search, color: AppTheme.greenHighlight),
                onPressed: () => _handleCustomerSearch(_phoneController.text),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            keyboardType: TextInputType.number,
            onSubmitted: _handleCustomerSearch,
          )
        else
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppTheme.greenHighlight.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.person, color: AppTheme.greenHighlight),
                        const SizedBox(width: 8),
                        Text(_currentCustomer!.fullName, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                      onPressed: () {
                        setState(() {
                          _currentCustomer = null;
                          _usePoints = false;
                          _pointsDiscount = 0;
                        });
                      },
                    )
                  ],
                ),
                if (_currentCustomer!.totalPoints > 0) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Điểm tích lũy: ${_currentCustomer!.totalPoints.toStringAsFixed(0)}', style: const TextStyle(color: AppTheme.lightBrown, fontWeight: FontWeight.bold)),
                  )
                ] else ...[
                  const Align(alignment: Alignment.centerLeft, child: Text('Chưa có điểm tích lũy', style: TextStyle(color: AppTheme.lightBrown, fontSize: 12)))
                ]
              ],
            ),
          )
      ],
    );
  }

  Future<void> _submitOrderAndShowInvoice() async {
    // Show a loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppTheme.greenHighlight),
      ),
    );

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.currentUser?['UserID'] ?? 1;

      final itemsPayload = widget.cart.map((item) {
        return {
          'productId': item.product.id,
          'sugarLevel': item.sugarLevel,
          'iceLevel': item.iceLevel,
          'quantity': item.quantity,
          'toppings': item.toppings.map((t) => {
            'toppingId': t.id,
          }).toList(),
        };
      }).toList();

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/api/orders'),
        headers: ApiConfig.headers,
        body: jsonEncode({
          'paymentMethod': _selectedPaymentMethod,
          'items': itemsPayload,
          'voucherId': _selectedVoucher?.id,
          'customerId': _currentCustomer?.id,
          'pointsUsed': _usePoints && _currentCustomer != null ? (_pointsDiscount / 1000).toInt() : 0,
          'orderType': _selectedOrderType,
        }),
      );

      // Close the loading dialog
      Navigator.pop(context);

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final orderId = data['orderId'];
        if (orderId != null) {
          // Show the gorgeous invoice dialog!
          _showInvoiceDialog(context, orderId);
        } else {
          _showErrorSnackBar('Không nhận được mã hóa đơn từ máy chủ');
        }
      } else {
        String errorMsg = 'Lỗi lưu đơn hàng: ${response.statusCode}';
        try {
          final errData = jsonDecode(response.body);
          if (errData['error'] != null) {
            errorMsg = errData['error'];
          }
        } catch (_) {}
        _showErrorSnackBar(errorMsg);
      }
    } catch (e) {
      // Close the loading dialog in case of exception
      Navigator.pop(context);
      _showErrorSnackBar('Lỗi kết nối lưu đơn hàng: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showInvoiceDialog(BuildContext context, int orderId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return InvoiceDialog(orderId: orderId);
      },
    ).then((_) {
      Navigator.pop(this.context, true); // Pop checkout with success when invoice closes
    });
  }
}
