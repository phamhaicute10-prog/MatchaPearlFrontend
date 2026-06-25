import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../auth/logic/auth_provider.dart';
import '../../../core/api_config.dart';
import '../../../core/app_theme.dart';
import '../../../shared/widgets/invoice_dialog.dart';
import '../../../shared/widgets/pagination_widget.dart';

class OrdersScreen extends StatefulWidget {
  final bool isStaff;
  const OrdersScreen({super.key, this.isStaff = false});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  List<dynamic> _orders = [];
  bool _isLoading = true;
  String? _errorMessage;
  final NumberFormat _currencyFormat = NumberFormat.decimalPattern('vi_VN');
  
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  int _currentPage = 1;
  int _totalPages = 1;
  String _selectedStatus = 'Tất cả trạng thái';
  DateTime? _startDate;
  DateTime? _endDate;
  final int _limit = 5;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders({bool resetPage = false}) async {
    if (resetPage) _currentPage = 1;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final queryParams = {
        'page': _currentPage.toString(),
        'limit': _limit.toString(),
        'status': _selectedStatus,
        'search': _searchQuery,
      };
      
      if (_startDate != null) {
        queryParams['startDate'] = DateFormat('yyyy-MM-dd').format(_startDate!);
      }
      if (_endDate != null) {
        queryParams['endDate'] = DateFormat('yyyy-MM-dd').format(_endDate!);
      }

      final uri = Uri.parse('${ApiConfig.baseUrl}/api/orders').replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: ApiConfig.headers);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          setState(() {
            _orders = data['orders'] ?? [];
            _totalPages = data['totalPages'] ?? 1;
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = data['error'] ?? 'Lỗi tải danh sách hóa đơn';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Lỗi máy chủ: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Lỗi kết nối: $e';
        _isLoading = false;
      });
    }
  }

  Widget _buildFilterColumn(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
        const SizedBox(height: 6),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: child,
        ),
      ],
    );
  }

  Widget _buildStatusDropdown() {
    return _buildFilterColumn(
      'Trạng thái',
      DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedStatus,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down, size: 16),
          style: const TextStyle(fontSize: 13, color: AppTheme.darkBrown),
          onChanged: (String? newValue) {
            if (newValue != null) {
              setState(() {
                _selectedStatus = newValue;
              });
              _fetchOrders(resetPage: true);
            }
          },
          items: <String>['Tất cả trạng thái', 'Chờ xác nhận', 'Đang làm', 'Đang giao', 'Đã hoàn thành', 'Đã hủy']
              .map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value, style: const TextStyle(fontSize: 13)),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildDatePicker(bool isStartDate) {
    final DateTime? currentDate = isStartDate ? _startDate : _endDate;
    final String dateText = currentDate != null 
        ? DateFormat('dd/MM/yyyy').format(currentDate) 
        : 'mm/dd/yyyy';

    return _buildFilterColumn(
      isStartDate ? 'Từ ngày' : 'Đến ngày',
      InkWell(
        onTap: () async {
          final DateTime? picked = await showDatePicker(
            context: context,
            initialDate: currentDate ?? DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: AppTheme.greenHighlight,
                    onPrimary: Colors.white,
                    onSurface: AppTheme.darkBrown,
                  ),
                ),
                child: child!,
              );
            },
          );
          if (picked != null) {
            setState(() {
              if (isStartDate) {
                _startDate = picked;
              } else {
                _endDate = picked;
              }
            });
            _fetchOrders(resetPage: true);
          }
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(dateText, style: TextStyle(fontSize: 13, color: currentDate != null ? AppTheme.darkBrown : AppTheme.lightBrown)),
            const Icon(Icons.calendar_today, size: 14, color: AppTheme.darkBrown),
          ],
        ),
      ),
    );
  }

  Future<void> _cancelOrder(int orderId) async {
    // Show a loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppTheme.greenHighlight),
      ),
    );

    try {
      final response = await http.put(
        Uri.parse('${ApiConfig.baseUrl}/api/orders/$orderId/cancel'),
        headers: ApiConfig.headers,
      );

      Navigator.pop(context); // Close the loading dialog

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đã hủy hóa đơn thành công!'), backgroundColor: Colors.green),
          );
          _fetchOrders(); // Refresh orders
        } else {
          _showErrorSnackBar(data['error'] ?? 'Không thể hủy hóa đơn');
        }
      } else {
        _showErrorSnackBar('Lỗi hệ thống: ${response.statusCode}');
      }
    } catch (e) {
      Navigator.pop(context); // Close the loading dialog
      _showErrorSnackBar('Lỗi kết nối: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _checkPaymentStatus(BuildContext context, int orderId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: AppTheme.greenHighlight)),
    );

    try {
      final statusResponse = await http.get(Uri.parse('${ApiConfig.baseUrl}/api/payment/status/$orderId'), headers: ApiConfig.headers);
      if (statusResponse.statusCode == 200) {
        final statusData = jsonDecode(statusResponse.body);
        if (statusData['success'] == true && statusData['paid'] == true) {
          // Update order status to COMPLETED
          await http.put(
            Uri.parse('${ApiConfig.baseUrl}/api/orders/$orderId/status'),
            headers: ApiConfig.headers,
            body: jsonEncode({'status': 'COMPLETED'}),
          );
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tiền đã vào! Đơn hàng hoàn tất.'), backgroundColor: Colors.green));
          _fetchOrders();
          return;
        } else {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chưa nhận được tiền trên hệ thống PayOS.'), backgroundColor: Colors.orange));
          return;
        }
      }
    } catch (e) {
      print(e);
    }
    Navigator.pop(context);
    _showErrorSnackBar('Lỗi kết nối PayOS');
  }



  void _confirmCancelOrder(BuildContext context, int orderId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: const [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
              SizedBox(width: 8),
              Text('Xác nhận hủy hóa đơn', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
            ],
          ),
          content: Text(
            'Bạn có chắc chắn muốn hủy hóa đơn #ORD-$orderId không?\nHóa đơn sau khi hủy sẽ không được tính vào doanh thu nhưng vẫn được lưu trữ đầy đủ để phục vụ truy vết hệ thống.',
            style: const TextStyle(color: AppTheme.lightBrown),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Bỏ qua', style: TextStyle(color: AppTheme.lightBrown, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.pop(context); // Close confirmation
                _cancelOrder(orderId);
              },
              child: const Text('Hủy hóa đơn', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      children: [
        if (!widget.isStaff)
          // Filter and Search Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Tìm kiếm', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                          const SizedBox(height: 6),
                          Container(
                            height: 44,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey[200]!),
                            ),
                            child: TextField(
                              controller: _searchController,
                              onSubmitted: (val) {
                                _searchQuery = val;
                                _fetchOrders(resetPage: true);
                              },
                              style: const TextStyle(fontSize: 13),
                              decoration: InputDecoration(
                                icon: const Icon(Icons.search, color: AppTheme.lightBrown, size: 18),
                                hintText: 'Mã HĐ, Thu ngân...',
                                border: InputBorder.none,
                                hintStyle: const TextStyle(color: AppTheme.lightBrown, fontSize: 13),
                                suffixIcon: _searchController.text.isNotEmpty ? IconButton(
                                  icon: const Icon(Icons.clear, size: 16),
                                  onPressed: () {
                                    _searchController.clear();
                                    _searchQuery = '';
                                    _fetchOrders(resetPage: true);
                                    setState(() {});
                                  },
                                ) : null,
                              ),
                              onChanged: (val) {
                                setState(() {}); // For clear button
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: _buildStatusDropdown()),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: _buildDatePicker(true)),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: _buildDatePicker(false)),
                    const SizedBox(width: 16),
                    SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.darkBrown,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                        ),
                        onPressed: () {
                          _searchQuery = _searchController.text;
                          _fetchOrders(resetPage: true);
                        },
                        child: const Text('Lọc', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ),
                  ],
                ),
          ),
          if (widget.isStaff) const SizedBox(height: 16),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.greenHighlight))
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, color: Colors.red, size: 64),
                            const SizedBox(height: 16),
                            Text(_errorMessage!, style: const TextStyle(color: Colors.red, fontSize: 16)),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.greenHighlight),
                              onPressed: _fetchOrders,
                              child: const Text('Thử lại', style: TextStyle(color: Colors.white)),
                            )
                          ],
                        ),
                      )
                    : _orders.isEmpty
                        ? const Center(
                            child: Text('Không tìm thấy đơn hàng nào phù hợp.', style: TextStyle(fontSize: 16, color: AppTheme.lightBrown)),
                          )
                        : Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            child: SingleChildScrollView(
                              child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(24),
                                    boxShadow: [
                                      BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(24),
                                    child: Table(
                                    columnWidths: const {
                                      0: FlexColumnWidth(1.4),
                                      1: FlexColumnWidth(2.2),
                                      2: FlexColumnWidth(1.8),
                                      3: FlexColumnWidth(1.6),
                                      4: FlexColumnWidth(1.8),
                                      5: FlexColumnWidth(2.8),
                                    },
                                    children: [
                                      TableRow(
                                        decoration: const BoxDecoration(color: AppTheme.sidebarBackground),
                                        children: const [
                                          Padding(padding: EdgeInsets.all(18), child: Text('MÃ HĐ', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown))),
                                          Padding(padding: EdgeInsets.all(18), child: Text('THỜI GIAN', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown))),
                                          Padding(padding: EdgeInsets.all(18), child: Text('THU NGÂN / KHÁCH HÀNG', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown))),
                                          Padding(padding: EdgeInsets.all(18), child: Text('THANH TOÁN', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown))),
                                          Padding(padding: EdgeInsets.all(18), child: Text('TỔNG TIỀN', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown))),
                                          Padding(padding: EdgeInsets.all(18), child: Text('HÀNH ĐỘNG', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown), textAlign: TextAlign.center)),
                                        ],
                                      ),
                                      ..._orders.map((order) {
                                        final int orderId = order['OrderID'];
                                        final double totalAmount = double.tryParse(order['FinalAmount']?.toString() ?? '0') ?? 0;
                                        final String paymentMethod = order['PaymentMethod'] ?? 'Tiền mặt';
                                        final String createdAt = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(order['CreatedAt']));
                                        final String cashierName = order['CashierName'] ?? 'Không rõ';
                                        final String customerName = order['CustomerName'] ?? '';
                                        
                                        final String status = order['Status'] ?? 'COMPLETED';
                                        final bool isCancelled = status == 'CANCELLED';
                                        final bool isPending = status == 'PENDING';

                                        return TableRow(
                                          decoration: BoxDecoration(
                                            color: isCancelled ? Colors.grey[50] : (isPending ? Colors.orange[50] : Colors.transparent),
                                            border: Border(bottom: BorderSide(color: Colors.grey.withOpacity(0.15))),
                                          ),
                                          children: [
                                            Padding(
                                              padding: const EdgeInsets.all(18),
                                              child: Text(
                                                '#ORD-$orderId',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold, 
                                                  color: isCancelled ? AppTheme.lightBrown : AppTheme.darkBrown,
                                                  decoration: isCancelled ? TextDecoration.lineThrough : null,
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(18),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Text(createdAt, style: TextStyle(color: isCancelled ? AppTheme.lightBrown : Colors.black87)),
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(18),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Text(cashierName, style: TextStyle(color: isCancelled ? AppTheme.lightBrown : Colors.black87, fontWeight: FontWeight.bold)),
                                                  if (customerName.isNotEmpty) ...[
                                                    const SizedBox(height: 4),
                                                    Text(customerName, style: TextStyle(fontSize: 12, color: AppTheme.greenHighlight)),
                                                  ]
                                                ],
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                              child: Align(
                                                alignment: Alignment.centerLeft,
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: isCancelled 
                                                        ? Colors.grey[200] 
                                                        : (paymentMethod == 'Chuyển khoản' ? Colors.blue[50] : Colors.green[50]),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: Text(
                                                    paymentMethod,
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.bold,
                                                      color: isCancelled 
                                                          ? Colors.grey[600] 
                                                          : (paymentMethod == 'Chuyển khoản' ? Colors.blue[800] : Colors.green[800]),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(18),
                                              child: Text(
                                                '${_currencyFormat.format(totalAmount)}đ',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w900, 
                                                  color: isCancelled ? Colors.grey : AppTheme.greenHighlight,
                                                  decoration: isCancelled ? TextDecoration.lineThrough : null,
                                                ),
                                              ),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.all(12),
                                              child: Row(
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  ElevatedButton.icon(
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor: AppTheme.darkBrown,
                                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                                    ),
                                                    onPressed: () => _showInvoiceDialog(context, orderId),
                                                    icon: const Icon(Icons.receipt, size: 14, color: Colors.white),
                                                    label: const Text('Xem', style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
                                                  ),

                                                  if (!isCancelled && context.watch<AuthProvider>().currentUser?['Role'] == 'admin') ...[
                                                    const SizedBox(width: 8),
                                                    ElevatedButton.icon(
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: Colors.red[800],
                                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                                      ),
                                                      onPressed: () => _confirmCancelOrder(context, orderId),
                                                      icon: const Icon(Icons.cancel, size: 14, color: Colors.white),
                                                      label: const Text('Hủy', style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                          ],
                                        );
                                      }),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
          // Pagination UI
          if (_totalPages > 1 && !_isLoading)
            PaginationWidget(
              currentPage: _currentPage,
              totalPages: _totalPages,
              onPageChanged: (page) {
                setState(() => _currentPage = page);
                _fetchOrders();
              },
            ),
        ],
    );

    if (widget.isStaff) {
      return content;
    }

    return Scaffold(
      backgroundColor: AppTheme.creamBackground,
      appBar: AppBar(
        title: const Text('DANH SÁCH ĐƠN HÀNG', style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.darkBrown, letterSpacing: 1.2)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.darkBrown),
            onPressed: () {
              setState(() {
                _searchController.clear();
                _searchQuery = '';
                _selectedStatus = 'Tất cả trạng thái';
                _startDate = null;
                _endDate = null;
              });
              _fetchOrders(resetPage: true);
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: content,
    );
  }

  void _showInvoiceDialog(BuildContext context, int orderId) {
    showDialog(
      context: context,
      builder: (context) {
        return InvoiceDialog(orderId: orderId);
      },
    );
  }
}
