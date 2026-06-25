import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';
import '../../../core/api_config.dart';
import '../../../core/app_theme.dart';
import '../../../shared/widgets/invoice_dialog.dart';
import '../../../shared/widgets/pagination_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<dynamic> _orders = [];
  bool _isLoading = true;
  String? _errorMessage;
  final NumberFormat _currencyFormat = NumberFormat.decimalPattern('vi_VN');

  double _todayRevenue = 0;
  double _weekRevenue = 0;
  double _monthRevenue = 0;
  int _weekOrderCount = 0;
  List<dynamic> _chartData = [];
  List<dynamic> _topItems = [];
  int _currentOrderPage = 1;
  int _totalOrderPages = 1;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      String dashboardUrl = '${ApiConfig.baseUrl}/api/reports/dashboard';
      if (_startDate != null && _endDate != null) {
        dashboardUrl += '?startDate=${DateFormat('yyyy-MM-dd').format(_startDate!)}&endDate=${DateFormat('yyyy-MM-dd').format(_endDate!)}';
      }
      final dashboardResponse = await http.get(Uri.parse(dashboardUrl), headers: ApiConfig.headers);
      final ordersResponse = await http.get(Uri.parse('${ApiConfig.baseUrl}/api/orders?limit=5&page=$_currentOrderPage'), headers: ApiConfig.headers);
      
      if (dashboardResponse.statusCode == 200 && ordersResponse.statusCode == 200) {
        final dashData = jsonDecode(dashboardResponse.body);
        final ordersData = jsonDecode(ordersResponse.body);
        
        if (dashData['success'] == true) {
          setState(() {
            _todayRevenue = double.tryParse(dashData['todayRevenue']?.toString() ?? '0') ?? 0;
            _weekRevenue = double.tryParse(dashData['weekRevenue']?.toString() ?? '0') ?? 0;
            _monthRevenue = double.tryParse(dashData['monthRevenue']?.toString() ?? '0') ?? 0;
            _weekOrderCount = dashData['weekOrderCount'] ?? 0;
            _chartData = dashData['chartData'] ?? [];
            _topItems = dashData['topItems'] ?? [];
            _orders = ordersData['orders'] ?? [];
            _totalOrderPages = ordersData['totalPages'] ?? 1;
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = dashData['error'] ?? 'Lỗi tải dữ liệu báo cáo';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Lỗi kết nối máy chủ: ${dashboardResponse.statusCode}';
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

  Future<void> _fetchRecentOrders() async {
    try {
      final ordersResponse = await http.get(Uri.parse('${ApiConfig.baseUrl}/api/orders?limit=5&page=$_currentOrderPage'), headers: ApiConfig.headers);
      if (ordersResponse.statusCode == 200) {
        final ordersData = jsonDecode(ordersResponse.body);
        if (ordersData['success'] == true) {
          setState(() {
            _orders = ordersData['orders'] ?? [];
            _totalOrderPages = ordersData['totalPages'] ?? 1;
          });
        }
      }
    } catch(e) {}
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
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
                      onPressed: _fetchDashboardData,
                      child: const Text('Thử lại', style: TextStyle(color: Colors.white)),
                    )
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Báo cáo doanh thu',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.greenHighlight,
                              ),
                            ),
                            const SizedBox(height: 4),
                            StreamBuilder(
                              stream: Stream.periodic(const Duration(seconds: 1)),
                              builder: (context, snapshot) {
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      DateFormat('HH:mm').format(DateTime.now()),
                                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.darkBrown, letterSpacing: 1),
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      DateFormat(':ss').format(DateTime.now()),
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.lightBrown),
                                    ),
                                    const SizedBox(width: 16),
                                    Container(width: 2, height: 20, color: AppTheme.lightBrown.withOpacity(0.3)),
                                    const SizedBox(width: 16),
                                    const Icon(Icons.calendar_month, size: 16, color: AppTheme.lightBrown),
                                    const SizedBox(width: 6),
                                    Text(
                                      DateFormat('dd/MM/yyyy').format(DateTime.now()),
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppTheme.lightBrown),
                                    ),
                                  ],
                                );
                              }
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            InkWell(
                              onTap: () async {
                                if (_startDate != null) {
                                  setState(() {
                                    _startDate = null;
                                    _endDate = null;
                                  });
                                  _fetchDashboardData();
                                  return;
                                }
                                final DateTimeRange? picked = await showDateRangePicker(
                                  context: context,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2101),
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
                                    _startDate = picked.start;
                                    _endDate = picked.end;
                                  });
                                  _fetchDashboardData();
                                }
                              },
                              borderRadius: BorderRadius.circular(24),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                decoration: BoxDecoration(
                                  color: _startDate != null ? AppTheme.greenHighlight : AppTheme.sidebarBackground,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: AppTheme.lightBrown.withOpacity(0.2)),
                                ),
                                child: Row(
                                  children: [
                                    Icon(_startDate != null ? Icons.close : Icons.date_range, size: 18, color: _startDate != null ? Colors.white : AppTheme.darkBrown),
                                    const SizedBox(width: 8),
                                    Text(
                                      _startDate != null 
                                          ? '${DateFormat('dd/MM').format(_startDate!)} - ${DateFormat('dd/MM').format(_endDate!)}'
                                          : 'Lọc thời gian', 
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: _startDate != null ? Colors.white : AppTheme.darkBrown)
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            InkWell(
                              onTap: () {
                                if (_startDate != null) {
                                  setState(() {
                                    _startDate = null;
                                    _endDate = null;
                                  });
                                }
                                _fetchDashboardData();
                              },
                              child: CircleAvatar(
                                backgroundColor: AppTheme.greenHighlight,
                                child: const Icon(Icons.refresh, color: Colors.white, size: 20),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 40),

                    // Summary Cards
                    Row(
                          children: [
                        _buildSummaryCard(
                          title: _startDate != null ? 'TỔNG DOANH THU' : 'HÔM NÀY',
                          amount: _currencyFormat.format(_todayRevenue),
                          unit: 'VNĐ',
                          subtitle: _startDate != null ? 'Trong khoảng thời gian chọn' : 'Tổng thu trong ngày',
                          subtitleColor: AppTheme.greenHighlight,
                          isDark: false,
                        ),
                        const SizedBox(width: 24),
                        _buildSummaryCard(
                          title: _startDate != null ? 'ĐƠN HÀNG' : 'TUẦN NÀY',
                          amount: _startDate != null ? '$_weekOrderCount' : _currencyFormat.format(_weekRevenue),
                          unit: _startDate != null ? 'Đơn' : 'VNĐ',
                          subtitle: _startDate != null ? 'Số đơn hoàn tất' : '$_weekOrderCount Đơn hàng hoàn tất',
                          icon: Icons.receipt_long,
                          isDark: true,
                        ),
                        if (_startDate == null) ...[
                          const SizedBox(width: 24),
                          _buildSummaryCard(
                            title: 'THÁNG NÀY',
                            amount: _currencyFormat.format(_monthRevenue),
                            unit: 'VNĐ',
                            subtitle: 'Doanh thu tích lũy tháng',
                            subtitleColor: Colors.pink[300],
                            icon: Icons.calendar_month,
                            isDark: false,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 40),

                    // Chart and Top Items Row
                    Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        // Chart Section
                        Expanded(
                          flex: 5,
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _startDate != null ? 'Biểu đồ Doanh thu' : 'Biểu đồ Doanh thu (7 Ngày Gần Nhất)',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkBrown,
                                  ),
                                ),
                                const SizedBox(height: 32),
                                SizedBox(
                                  height: 300,
                                  child: _buildRevenueChart(),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        // Top Items Section
                        Expanded(
                          flex: 3,
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Top Món Bán Chạy',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkBrown,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                if (_topItems.isEmpty)
                                  const Center(
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(vertical: 40),
                                      child: Text('Chưa có dữ liệu', style: TextStyle(color: AppTheme.lightBrown)),
                                    ),
                                  )
                                else
                                  ..._topItems.map((item) {
                                    final String name = item['ItemName'] ?? '';
                                    final int qty = int.tryParse(item['TotalSold']?.toString() ?? '0') ?? 0;
                                    final double revenue = double.tryParse(item['TotalRevenue']?.toString() ?? '0') ?? 0;
                                    final String imageUrl = item['Image'] ?? '';
                                    
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 20),
                                      child: Row(
                                        children: [
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: imageUrl.isNotEmpty 
                                                ? Image.network('${ApiConfig.baseUrl}${imageUrl.startsWith('/') ? '' : '/'}$imageUrl', width: 44, height: 44, fit: BoxFit.cover, errorBuilder: (_,_,_) => Container(width: 44, height: 44, color: AppTheme.sidebarBackground, child: const Icon(Icons.star_rounded, color: Colors.orange, size: 20)))
                                                : Container(width: 44, height: 44, color: AppTheme.sidebarBackground, child: const Icon(Icons.star_rounded, color: Colors.orange, size: 20)),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                                                const SizedBox(height: 6),
                                                Text('Đã bán: $qty ly', style: const TextStyle(fontSize: 12, color: AppTheme.lightBrown)),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            '${_currencyFormat.format(revenue)}đ',
                                            style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.greenHighlight, fontSize: 14),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),

                    // Recent Orders Title
                    const Text(
                      'Lịch sử đơn hàng gần nhất',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkBrown,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Recent Orders List (Paginated)
                    if (_orders.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Text('Chưa có đơn hàng nào trong hôm nay.', style: TextStyle(color: AppTheme.lightBrown)),
                        ),
                      )
                    else
                      ..._orders.map((order) {
                        final int orderId = order['OrderID'];
                        final double totalAmount = double.tryParse(order['TotalAmount']?.toString() ?? '0') ?? 0;
                        final String paymentMethod = order['PaymentMethod'] ?? 'Tiền mặt';
                        final String cashierName = order['CashierName'] ?? 'Nhân viên';
                        final String createdAt = DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(order['CreatedAt']));
                        
                        final String status = order['Status'] ?? 'COMPLETED';
                        final bool isCancelled = status == 'CANCELLED';

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Opacity(
                            opacity: isCancelled ? 0.65 : 1.0,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))
                                ],
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: AppTheme.sidebarBackground,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(Icons.receipt, color: isCancelled ? Colors.grey : AppTheme.greenHighlight),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    flex: 2,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '#ORD-$orderId', 
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold, 
                                            fontSize: 16, 
                                            color: AppTheme.darkBrown,
                                            decoration: isCancelled ? TextDecoration.lineThrough : null,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(createdAt, style: const TextStyle(color: AppTheme.lightBrown, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('PHƯƠNG THỨC', style: TextStyle(color: AppTheme.lightBrown, fontSize: 10, fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 4),
                                        Text(order['PaymentMethod'] ?? 'Tiền mặt', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.darkBrown)),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        const Text('TỔNG TIỀN', style: TextStyle(color: AppTheme.lightBrown, fontSize: 10, fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${_currencyFormat.format(totalAmount)}đ', 
                                          style: TextStyle(
                                            fontWeight: FontWeight.w900, 
                                            fontSize: 18, 
                                            color: isCancelled ? Colors.grey : AppTheme.greenHighlight,
                                            decoration: isCancelled ? TextDecoration.lineThrough : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 24),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: isCancelled 
                                              ? Colors.red[50] 
                                              : (paymentMethod == 'Chuyển khoản' ? Colors.blue[50] : Colors.green[50]),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          isCancelled ? 'ĐÃ HỦY' : paymentMethod,
                                          style: TextStyle(
                                            color: isCancelled 
                                                ? Colors.red[800] 
                                                : (paymentMethod == 'Chuyển khoản' ? Colors.blue[800] : Colors.green[800]),
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      InkWell(
                                        onTap: () => _showInvoiceDialog(context, orderId),
                                        child: Row(
                                          children: const [
                                            Text('Xem hóa đơn', style: TextStyle(fontSize: 12, color: AppTheme.darkBrown, fontWeight: FontWeight.bold)),
                                            Icon(Icons.keyboard_arrow_right, size: 16, color: AppTheme.darkBrown),
                                          ],
                                        ),
                                      )
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                      // Pagination Controls
                      if (_totalOrderPages > 1)
                        PaginationWidget(
                          currentPage: _currentOrderPage,
                          totalPages: _totalOrderPages,
                          onPageChanged: (page) {
                            setState(() => _currentOrderPage = page);
                            _fetchRecentOrders();
                          },
                        ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
  }

  Widget _buildSummaryCard({
    required String title,
    required String amount,
    required String unit,
    required String subtitle,
    Color? subtitleColor,
    IconData? icon,
    required bool isDark,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkGreen : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            if (!isDark)
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white70 : AppTheme.lightBrown,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  amount,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : AppTheme.darkBrown,
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    unit,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white70 : AppTheme.lightBrown,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 16, color: isDark ? Colors.white : subtitleColor),
                  const SizedBox(width: 8),
                ],
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : subtitleColor ?? AppTheme.lightBrown,
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueChart() {
    if (_chartData.isEmpty) return const Center(child: Text('Không có dữ liệu biểu đồ'));
    
    List<FlSpot> spots = [];
    double maxY = 0;
    
    for (int i = 0; i < _chartData.length; i++) {
      final double val = double.tryParse(_chartData[i]['revenue']?.toString() ?? '0') ?? 0;
      if (val > maxY) maxY = val;
      spots.add(FlSpot(i.toDouble(), val));
    }
    
    if (maxY == 0) {
      maxY = 100000;
    } else {
      maxY = maxY * 1.2;
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey[200], strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < _chartData.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(_chartData[value.toInt()]['date'] ?? '', style: const TextStyle(color: AppTheme.lightBrown, fontSize: 11)),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: maxY > 500000 ? maxY / 5 : 100000,
              reservedSize: 45,
              getTitlesWidget: (value, meta) {
                if (value == maxY) return const Text('');
                return Text(
                  value >= 1000000 ? '${(value / 1000000).toStringAsFixed(1)}M' : '${(value / 1000).toInt()}k',
                  style: const TextStyle(color: AppTheme.lightBrown, fontSize: 11),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (_chartData.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: AppTheme.greenHighlight,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: AppTheme.greenHighlight.withOpacity(0.15),
            ),
          ),
        ],
      ),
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
