import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../../../core/app_theme.dart';
import '../../../core/api_config.dart';
import '../../auth/logic/auth_provider.dart';
import '../../rewards/presentation/reward_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> _news = [];
  bool _isLoadingNews = true;

  @override
  void initState() {
    super.initState();
    _fetchNews();
  }

  Future<void> _fetchNews() async {
    try {
      final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/api/news'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          setState(() {
            _news = data['data'];
            _isLoadingNews = false;
          });
        }
      }
    } catch (e) {
      setState(() => _isLoadingNews = false);
    }
  }

  Widget _buildMembershipCard(Map<String, dynamic> customer) {
    final rawPoints = customer['TotalPoints'] ?? 0;
    final int points = rawPoints is String ? double.parse(rawPoints).toInt() : (rawPoints as num).toInt();
    final rank = customer['MembershipLevel'] ?? 'Đồng';
    final name = customer['FullName'] ?? 'Khách hàng';

    // Tính toán thanh tiến trình giả định
    int maxPoints = rank == 'Đồng' ? 30 : (rank == 'Bạc' ? 60 : points);
    double progress = maxPoints == points && rank == 'Vàng' ? 1.0 : points / maxPoints;
    if (progress > 1.0) progress = 1.0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: AppTheme.primaryGreen.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Xin chào, $name', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(12)),
                    child: Text('Hạng: $rank', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const Icon(Icons.star, color: Colors.amber, size: 40),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Điểm khả dụng', style: TextStyle(color: Colors.white70, fontSize: 14)),
          Text('$points', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text(rank == 'Vàng' ? 'Bạn đã đạt hạng cao nhất' : 'Cần thêm ${maxPoints - points} điểm để thăng hạng', style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildNewsSection() {
    if (_isLoadingNews) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_news.isEmpty) {
      return const Text('Chưa có tin tức hay khuyến mãi nào.', style: TextStyle(color: Colors.grey));
    }

    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _news.length,
        itemBuilder: (context, index) {
          final item = _news[index];
          return Container(
            width: 280,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: AppTheme.cardCream,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppTheme.accentGreen.withOpacity(0.3),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    child: Center(child: Icon(Icons.campaign, color: AppTheme.primaryGreen, size: 48)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['Title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkText, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text(item['Content'] ?? '', style: const TextStyle(color: AppTheme.lightText, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customer = context.watch<AuthProvider>().customerData;

    return Scaffold(
      backgroundColor: AppTheme.creamBackground,
      appBar: AppBar(
        title: const Text('Matcha Pearl'),
        centerTitle: false,
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
        ],
      ),
      body: customer == null 
        ? const Center(child: Text('Vui lòng đăng nhập lại'))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMembershipCard(customer),
                const SizedBox(height: 32),
                
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Ưu đãi & Tin tức', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkText)),
                    Text('Xem tất cả', style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                _buildNewsSection(),
                
                const SizedBox(height: 32),
                const Text('Dành cho bạn', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkText)),
                const SizedBox(height: 16),
                InkWell(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => const RewardScreen()));
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: AppTheme.primaryGreen.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50, height: 50,
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                          child: const Icon(Icons.stars, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Điểm & Quà tặng', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18)),
                              SizedBox(height: 4),
                              Text('Tích điểm mỗi ngày, nhận ngàn ưu đãi!', style: TextStyle(color: Colors.white70, fontSize: 13)),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
    );
  }
}
