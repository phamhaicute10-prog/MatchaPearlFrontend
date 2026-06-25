import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../../core/app_theme.dart';
import '../../../core/api_config.dart';

class InvoiceDialog extends StatelessWidget {
  final int orderId;
  
  const InvoiceDialog({
    super.key, 
    required this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat('#,##0', 'vi_VN');

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: FutureBuilder<http.Response>(
        future: http.get(Uri.parse('${ApiConfig.baseUrl}/api/orders/$orderId'), headers: ApiConfig.headers),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container(
              width: 450,
              height: 300,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
              child: const Center(child: CircularProgressIndicator(color: AppTheme.greenHighlight)),
            );
          }
          if (snapshot.hasError || snapshot.data?.statusCode != 200) {
            return Container(
              width: 450,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  const Text('Không thể tải thông tin hóa đơn', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Thoát'),
                  ),
                ],
              ),
            );
          }

          final responseData = jsonDecode(snapshot.data!.body);
          final order = responseData['order'];
          final items = order['items'] as List;
          final String paymentMethod = order['PaymentMethod'] ?? 'Tiền mặt';
          final double finalTotalAmount = double.tryParse(order['FinalAmount']?.toString() ?? '0') ?? 0;
          final String createdAt = DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.parse(order['CreatedAt']));
          
          final String status = order['Status'] ?? 'COMPLETED';
          final bool isCancelled = status == 'CANCELLED';

          final String cashierName = order['CashierName'] ?? 'Không rõ';
          final String customerName = order['CustomerName'] ?? '';

          double originalTotalAmount = 0;
          for (var item in items) {
            originalTotalAmount += double.tryParse(item['SubTotal'].toString()) ?? 0;
          }
          double invoiceDiscountAmount = originalTotalAmount - finalTotalAmount;
          if (invoiceDiscountAmount < 0) invoiceDiscountAmount = 0;

          return Container(
            width: 450,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 20, offset: Offset(0, 10))
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 12,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isCancelled ? Colors.red : AppTheme.greenHighlight,
                    borderRadius: const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Column(
                            children: [
                              Text(
                                isCancelled ? 'HÓA ĐƠN ĐÃ HỦY' : 'HÓA ĐƠN BÁN HÀNG',
                                style: TextStyle(
                                  fontSize: 20, 
                                  fontWeight: FontWeight.bold, 
                                  color: isCancelled ? Colors.red : AppTheme.darkBrown, 
                                  letterSpacing: 1.2
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text('Số HĐ: #ORD-${order['OrderID']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.lightBrown)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Thời gian:', style: TextStyle(fontSize: 12, color: AppTheme.lightBrown)),
                            Text(createdAt, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Thu ngân:', style: TextStyle(fontSize: 12, color: AppTheme.lightBrown)),
                            Text(cashierName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                          ],
                        ),
                        if (customerName.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Khách hàng:', style: TextStyle(fontSize: 12, color: AppTheme.lightBrown)),
                              Text(customerName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.greenHighlight)),
                            ],
                          ),
                        ],
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Phương thức:', style: TextStyle(fontSize: 12, color: AppTheme.lightBrown)),
                            Text(paymentMethod, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.greenHighlight)),
                          ],
                        ),
                        
                        const SizedBox(height: 16),
                        const Divider(color: AppTheme.sidebarBackground, thickness: 1.5),
                        const SizedBox(height: 12),
                        
                        Row(
                          children: const [
                            Expanded(child: Text('TÊN MÓN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.lightBrown))),
                            SizedBox(width: 12),
                            Text('SL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
                            SizedBox(width: 24),
                            Text('THÀNH TIỀN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        
                        ...items.map((item) {
                          final double subTotal = double.tryParse(item['SubTotal'].toString()) ?? 0;
                          final toppings = item['toppings'] as List?;
                          final productName = item['ProductName'] ?? '';
                          final sugar = item['SugarLevel'] ?? '';
                          final ice = item['IceLevel'] ?? '';
                          
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        productName,
                                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text('${item['Quantity']}', style: const TextStyle(fontSize: 14, color: AppTheme.darkBrown)),
                                    const SizedBox(width: 24),
                                    Text('${currencyFormat.format(subTotal)} đ', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                                  ],
                                ),
                                if (sugar.isNotEmpty && sugar != '-' || ice.isNotEmpty && ice != '-')
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      'Đường: $sugar | Đá: $ice',
                                      style: const TextStyle(fontSize: 11, color: AppTheme.lightBrown, fontStyle: FontStyle.italic),
                                    ),
                                  ),
                                if (toppings != null && toppings.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2),
                                    child: Text(
                                      'Toppings: ${toppings.map((e) => e['ToppingName']?.toString() ?? '').join(', ')}',
                                      style: const TextStyle(fontSize: 11, color: AppTheme.lightBrown),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }),
                        
                        const SizedBox(height: 16),
                        const Divider(color: AppTheme.sidebarBackground, thickness: 1.5),
                        const SizedBox(height: 16),
                        
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Tổng tiền hàng', style: TextStyle(fontSize: 14, color: AppTheme.lightBrown)),
                            Text('${currencyFormat.format(originalTotalAmount)} đ', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                          ],
                        ),
                        if (invoiceDiscountAmount > 0) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Giảm giá', style: TextStyle(fontSize: 14, color: AppTheme.lightBrown)),
                              Text('-${currencyFormat.format(invoiceDiscountAmount)} đ', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red)),
                            ],
                          ),
                        ],
                        const SizedBox(height: 12),
                        const Divider(color: AppTheme.sidebarBackground, thickness: 1.5),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('TỔNG CỘNG', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.darkBrown)),
                            Text('${currencyFormat.format(finalTotalAmount)} VNĐ', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: isCancelled ? Colors.red : AppTheme.greenHighlight)),
                          ],
                        ),
                        const SizedBox(height: 32),
                        
                        Center(
                          child: Column(
                            children: const [
                              Text('Cảm ơn quý khách!', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                              SizedBox(height: 4),
                              Text('Hẹn gặp lại quý khách!', style: TextStyle(fontSize: 11, color: AppTheme.lightBrown)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isCancelled ? Colors.red : AppTheme.greenHighlight,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text('ĐÓNG', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
