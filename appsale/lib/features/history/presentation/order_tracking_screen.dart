import 'dart:convert';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/api_config.dart';
import '../../../core/app_theme.dart';
import '../logic/history_provider.dart';

class OrderTrackingScreen extends StatefulWidget {
  final Map<String, dynamic> initialOrderData;
  const OrderTrackingScreen({super.key, required this.initialOrderData});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _orderDetail;
  final NumberFormat _currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'đ');
  Timer? _pollingTimer;

  final List<String> _steps = ['PENDING', 'IN_PROGRESS', 'DELIVERING', 'COMPLETED'];
  final Map<String, String> _stepNames = {
    'PENDING': 'Chờ xác nhận',
    'IN_PROGRESS': 'Đang làm',
    'DELIVERING': 'Đang giao',
    'COMPLETED': 'Hoàn thành'
  };

  @override
  void initState() {
    super.initState();
    _fetchOrderDetails();
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _fetchOrderDetails(isPolling: true);
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchOrderDetails({bool isPolling = false}) async {
    if (!isPolling) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/customers/me/orders/${widget.initialOrderData['OrderID']}'),
        headers: ApiConfig.headers,
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          setState(() {
            _orderDetail = data['data'];
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = data['message'];
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Lỗi hệ thống';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Lỗi kết nối mạng';
        _isLoading = false;
      });
    }
  }

  Future<void> _cancelOrder() async {
    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/api/customers/me/orders/${widget.initialOrderData['OrderID']}/cancel'),
        headers: ApiConfig.headers,
      );
      Navigator.pop(context);
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success']) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hủy đơn hàng thành công'), backgroundColor: Colors.green));
        context.read<HistoryProvider>().fetchOrders();
        _fetchOrderDetails();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message'] ?? 'Không thể hủy đơn hàng'), backgroundColor: Colors.red));
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lỗi kết nối'), backgroundColor: Colors.red));
    }
  }

  Future<void> _completeOrder() async {
    showDialog(context: context, barrierDismissible: false, builder: (_) => const Center(child: CircularProgressIndicator()));
    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/api/customers/me/orders/${widget.initialOrderData['OrderID']}/complete'),
        headers: ApiConfig.headers,
      );
      Navigator.pop(context);
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success']) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã xác nhận nhận hàng!'), backgroundColor: Colors.green));
        context.read<HistoryProvider>().fetchOrders();
        _fetchOrderDetails();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message'] ?? 'Lỗi xác nhận'), backgroundColor: Colors.red));
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lỗi kết nối'), backgroundColor: Colors.red));
    }
  }

  int _getCurrentStepIndex(String status) {
    if (status == 'CANCELLED') return -1;
    return _steps.indexOf(status);
  }

  Widget _buildStepper(String status) {
    if (status == 'CANCELLED') {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        alignment: Alignment.center,
        child: const Text('Đơn hàng đã bị hủy', style: TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold)),
      );
    }

    final currentIndex = _getCurrentStepIndex(status);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double stepWidth = constraints.maxWidth / _steps.length;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(_steps.length, (index) {
              final isCompleted = index <= currentIndex;
              final isCurrent = index == currentIndex;

              return SizedBox(
                width: stepWidth,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 2,
                            color: index == 0 ? Colors.transparent : (isCompleted ? AppTheme.primaryGreen : Colors.grey.shade300),
                          ),
                        ),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCompleted ? AppTheme.primaryGreen : Colors.grey.shade300,
                            border: isCurrent ? Border.all(color: AppTheme.primaryGreen.withOpacity(0.3), width: 4) : null,
                          ),
                          child: Center(
                            child: isCompleted
                                ? const Icon(Icons.check, color: Colors.white, size: 16)
                                : Text('${index + 1}', style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 2,
                            color: index == _steps.length - 1 ? Colors.transparent : (isCompleted && index < currentIndex ? AppTheme.primaryGreen : Colors.grey.shade300),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _stepNames[_steps[index]]!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: constraints.maxWidth < 400 ? 10 : 12, // Responsive font size
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        color: isCompleted ? AppTheme.primaryGreen : Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              );
            }),
          );
        }
      ),
    );
  }

  Widget _buildOrderItem(dynamic item) {
    String name = item['ProductName'] ?? 'Sản phẩm';
    String toppingNames = '';
    if (item['toppings'] != null && item['toppings'].isNotEmpty) {
      toppingNames = (item['toppings'] as List).map((t) => t['ToppingName']).join(', ');
    }
    
    final sugar = item['SugarLevel'] != null ? '${item['SugarLevel']}% Đường' : '';
    final ice = item['IceLevel'] != null ? '${item['IceLevel']}% Đá' : '';
    
    List<String> details = [];
    if (sugar.isNotEmpty) details.add(sugar);
    if (ice.isNotEmpty) details.add(ice);
    if (toppingNames.isNotEmpty) details.add('Thêm: $toppingNames');
    
    final detailsStr = details.join(', ');

    final String imageUrl = item['Image'] ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: imageUrl.isNotEmpty
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    '${ApiConfig.baseUrl}${imageUrl.startsWith('/') ? '' : '/'}$imageUrl',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(Icons.fastfood, color: Colors.grey),
                  ),
                )
              : const Icon(Icons.fastfood, color: Colors.grey),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${item['Quantity']}x $name', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.darkText)),
                if (detailsStr.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(detailsStr, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                ],
              ],
            ),
          ),
          Text(
            _currencyFormat.format(double.tryParse(item['SubTotal'].toString()) ?? 0),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.darkText),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = _orderDetail ?? widget.initialOrderData;
    final status = order['Status'] ?? 'PENDING';
    final date = order['CreatedDate'] != null ? DateFormat('HH:mm:ss dd/MM/yyyy').format(DateTime.parse(order['CreatedDate'])) : '';

    return Scaffold(
      backgroundColor: AppTheme.creamBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Theo dõi đơn hàng', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen))
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!, style: const TextStyle(color: Colors.red)))
              : SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600), // Responsive tablet
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10)),
                            ],
                          ),
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Order Header
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Đơn hàng #${order['OrderID']}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.darkText)),
                                        const SizedBox(height: 4),
                                        Text(date, style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: status == 'CANCELLED' ? Colors.red.shade50 : AppTheme.primaryGreen.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      status == 'CANCELLED' ? 'Đã hủy' : (_stepNames[status] ?? status),
                                      style: TextStyle(
                                        color: status == 'CANCELLED' ? Colors.red : AppTheme.primaryGreen,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(height: 40),
                              
                              // Stepper
                              _buildStepper(status),
                              
                              const Divider(height: 40),
                              
                              // Items
                              const Text('Món đã đặt', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkText)),
                              const SizedBox(height: 16),
                              if (_orderDetail != null && _orderDetail!['items'] != null)
                                ...(_orderDetail!['items'] as List).map((item) => _buildOrderItem(item))
                              else
                                const Center(child: Text('Đang tải chi tiết món...', style: TextStyle(color: Colors.grey))),
                                
                              const Divider(height: 40),
                              
                              // Total
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Tổng thanh toán', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkText)),
                                  Text(
                                    _currencyFormat.format(double.tryParse((order['FinalAmount'] ?? 0).toString()) ?? 0),
                                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppTheme.errorRed), // Red for total like in the sample image
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 40),
                              
                              // Actions
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: status == 'DELIVERING' ? AppTheme.primaryGreen : Colors.grey.shade200,
                                    foregroundColor: status == 'DELIVERING' ? Colors.white : Colors.grey.shade400,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    elevation: 0,
                                  ),
                                  onPressed: status == 'DELIVERING' ? _completeOrder : null,
                                  child: const Text('ĐÃ NHẬN ĐƯỢC HÀNG', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                ),
                              ),
                              if (status == 'DELIVERING')
                                const Padding(
                                  padding: EdgeInsets.only(top: 8.0),
                                  child: Center(child: Text('Bạn có thể xác nhận khi đơn hàng chuyển sang trạng thái "Đang giao"', style: TextStyle(color: Colors.grey, fontSize: 12), textAlign: TextAlign.center)),
                                ),
                                
                              const SizedBox(height: 16),
                              if (status == 'PENDING' || status == 'IN_PROGRESS')
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppTheme.errorRed,
                                      side: const BorderSide(color: AppTheme.errorRed),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                    onPressed: _cancelOrder,
                                    child: const Text('Hủy đơn hàng', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  ),
                                ),
                                
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
    );
  }
}
