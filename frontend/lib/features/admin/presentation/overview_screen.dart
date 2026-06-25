import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../logic/overview_provider.dart';
import '../../../core/app_theme.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OverviewProvider>().fetchOverviewData();
    });
  }

  String _formatNumber(dynamic value) {
    if (value == null) return '0';
    double val = double.tryParse(value.toString()) ?? 0;
    if (val % 1 == 0) {
      String str = val.toInt().toString();
      return str.replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
    }
    return val.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.creamBackground,
      body: Consumer<OverviewProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppTheme.greenHighlight));
          }
          if (provider.errorMessage != null) {
            return Center(child: Text(provider.errorMessage!, style: const TextStyle(color: Colors.red)));
          }

          final isProfitable = provider.netProfit >= 0;

          return Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tổng Quan Kinh Doanh',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                ),
                const SizedBox(height: 8),
                Text(
                  'Phân tích dòng tiền và đánh giá hiệu quả hoạt động (7 ngày gần nhất)',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                const SizedBox(height: 32),
                
                // Summary Cards
                Row(
                  children: [
                    _buildSummaryCard(
                      'TỔNG DOANH THU',
                      provider.totalRevenue,
                      Icons.trending_up,
                      AppTheme.greenHighlight,
                    ),
                    const SizedBox(width: 24),
                    _buildSummaryCard(
                      'CHI PHÍ NHẬP KHO',
                      provider.totalCost,
                      Icons.shopping_cart,
                      Colors.orange,
                    ),
                    const SizedBox(width: 24),
                    _buildSummaryCard(
                      'LỢI NHUẬN THUẦN',
                      provider.netProfit,
                      isProfitable ? Icons.account_balance_wallet : Icons.warning,
                      isProfitable ? Colors.blue : Colors.red,
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                
                // AI Assessment Alert
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: isProfitable ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isProfitable ? Colors.green.withOpacity(0.3) : Colors.red.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isProfitable ? Icons.check_circle : Icons.error,
                        color: isProfitable ? Colors.green : Colors.red,
                        size: 28,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isProfitable ? 'Doanh nghiệp đang hoạt động hiệu quả!' : 'Cảnh báo tài chính!',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: isProfitable ? Colors.green[800] : Colors.red[800],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isProfitable
                                  ? 'Tuyệt vời! Doanh thu đang bù đắp tốt các khoản chi phí nhập nguyên liệu. Hãy tiếp tục phát huy các chiến dịch marketing để gia tăng lợi nhuận.'
                                  : 'Chi phí nhập kho đang vượt quá doanh thu bán ra. Cần cân nhắc lại định mức nguyên liệu hoặc đẩy mạnh các chương trình khuyến mãi để giải phóng tồn kho.',
                              style: TextStyle(color: isProfitable ? Colors.green[700] : Colors.red[700], fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Chart Section
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Biểu đồ Doanh thu vs Chi phí',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                            ),
                            Row(
                              children: [
                                _buildLegend(AppTheme.greenHighlight, 'Doanh thu'),
                                const SizedBox(width: 16),
                                _buildLegend(Colors.orange, 'Chi phí'),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        Expanded(
                          child: provider.chartData.isEmpty
                              ? const Center(child: Text('Không có dữ liệu'))
                              : _buildChart(provider.chartData),
                        ),
                      ],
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

  Widget _buildSummaryCard(String title, double amount, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              '${_formatNumber(amount)} đ',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: amount < 0 ? Colors.red : AppTheme.darkBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: AppTheme.darkBrown, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildChart(List<dynamic> data) {
    List<FlSpot> revenueSpots = [];
    List<FlSpot> costSpots = [];
    double maxY = 0;

    for (int i = 0; i < data.length; i++) {
      final rev = double.tryParse(data[i]['revenue']?.toString() ?? '0') ?? 0;
      final cost = double.tryParse(data[i]['cost']?.toString() ?? '0') ?? 0;
      revenueSpots.add(FlSpot(i.toDouble(), rev));
      costSpots.add(FlSpot(i.toDouble(), cost));
      if (rev > maxY) maxY = rev;
      if (cost > maxY) maxY = cost;
    }
    
    // Add some padding to the top of chart
    maxY = maxY > 0 ? maxY * 1.2 : 100000;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 5 > 0 ? maxY / 5 : 1,
          getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey[200], strokeWidth: 1),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < data.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      data[value.toInt()]['date'] ?? '',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: maxY / 5 > 0 ? maxY / 5 : 1,
              reservedSize: 60,
              getTitlesWidget: (value, meta) {
                if (value == maxY) return const SizedBox();
                String formatted;
                if (value >= 1000000) {
                  formatted = '${(value / 1000000).toStringAsFixed(1)}M';
                } else if (value >= 1000) {
                  formatted = '${(value / 1000).toStringAsFixed(0)}K';
                } else {
                  formatted = value.toInt().toString();
                }
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Text(
                    formatted,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    textAlign: TextAlign.right,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (data.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: revenueSpots,
            isCurved: true,
            color: AppTheme.greenHighlight,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(radius: 4, color: Colors.white, strokeWidth: 2, strokeColor: AppTheme.greenHighlight);
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: AppTheme.greenHighlight.withOpacity(0.1),
            ),
          ),
          LineChartBarData(
            spots: costSpots,
            isCurved: true,
            color: Colors.orange,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(radius: 4, color: Colors.white, strokeWidth: 2, strokeColor: Colors.orange);
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              color: Colors.orange.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }
}
