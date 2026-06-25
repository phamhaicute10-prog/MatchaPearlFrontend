import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/app_theme.dart';
import '../logic/reward_provider.dart';
import '../../auth/logic/auth_provider.dart';

class RewardScreen extends StatefulWidget {
  const RewardScreen({super.key});

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RewardProvider>().fetchData();
    });
  }

  void _handleExchange(int voucherId, int pointsRequired) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xác nhận đổi quà', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Bạn có chắc muốn dùng $pointsRequired điểm để đổi voucher này?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryGreen,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final provider = context.read<RewardProvider>();
              final success = await provider.exchangeReward(voucherId);
              if (success && mounted) {
                final auth = context.read<AuthProvider>();
                if (auth.customerData != null) {
                  final current = auth.customerData!['TotalPoints'];
                  if (current is String) {
                    auth.customerData!['TotalPoints'] = (double.parse(current) - pointsRequired).toString();
                  } else {
                    auth.customerData!['TotalPoints'] = (current as num) - pointsRequired;
                  }
                }
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đổi quà thành công!'), backgroundColor: AppTheme.primaryGreen));
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(provider.errorMessage ?? 'Lỗi'), backgroundColor: AppTheme.errorRed));
              }
            },
            child: const Text('Đồng ý', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  Widget _buildExchangeTab(RewardProvider provider, int currentPoints) {
    if (provider.availableRewards.isEmpty) {
      return const Center(child: Text('Hiện chưa có ưu đãi nào để đổi.', style: TextStyle(color: Colors.grey)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: provider.availableRewards.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = provider.availableRewards[index];
        final pointsRequired = item['PointsRequired'] is String ? int.parse(item['PointsRequired']) : (item['PointsRequired'] as num).toInt();
        final canExchange = currentPoints >= pointsRequired;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: const BoxDecoration(
                  color: AppTheme.creamBackground,
                  borderRadius: BorderRadius.horizontal(left: Radius.circular(16)),
                ),
                child: const Icon(Icons.card_giftcard, color: AppTheme.primaryGreen, size: 40),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item['Title']?.isNotEmpty == true ? item['Title'] : 'Mã: ${item['Code']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text(item['DiscountType'] == 'PERCENTAGE' ? 'Giảm ${item['DiscountValue']}%' : 'Giảm ${NumberFormat.currency(locale: 'vi_VN', symbol: 'đ').format(double.tryParse(item['DiscountValue'].toString()) ?? 0)}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.stars, color: AppTheme.warningOrange, size: 16),
                              const SizedBox(width: 4),
                              Text('$pointsRequired điểm', style: const TextStyle(color: AppTheme.warningOrange, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: canExchange ? AppTheme.primaryGreen : Colors.grey.shade300,
                              foregroundColor: canExchange ? Colors.white : Colors.grey.shade600,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              minimumSize: Size.zero,
                            ),
                            onPressed: canExchange ? () => _handleExchange(item['VoucherID'], pointsRequired) : null,
                            child: const Text('Đổi ngay'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMyVouchersTab(RewardProvider provider) {
    if (provider.myVouchers.isEmpty) {
      return const Center(child: Text('Ví voucher của bạn đang trống.', style: TextStyle(color: Colors.grey)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: provider.myVouchers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = provider.myVouchers[index];
        final isUsed = item['Status'] == 'Đã dùng';

        return Container(
          decoration: BoxDecoration(
            color: isUsed ? Colors.grey.shade100 : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isUsed ? Colors.grey.shade300 : AppTheme.primaryGreen.withOpacity(0.3)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: CircleAvatar(
              backgroundColor: isUsed ? Colors.grey.shade300 : AppTheme.creamBackground,
              child: Icon(Icons.confirmation_num, color: isUsed ? Colors.grey : AppTheme.primaryGreen),
            ),
            title: Text(item['Title']?.isNotEmpty == true ? item['Title'] : 'Mã: ${item['Code']}', style: TextStyle(fontWeight: FontWeight.bold, decoration: isUsed ? TextDecoration.lineThrough : null, color: isUsed ? Colors.grey : Colors.black87)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text('Giảm ${item['DiscountType'] == 'PERCENTAGE' ? '${item['DiscountValue']}%' : NumberFormat.currency(locale: 'vi_VN', symbol: 'đ').format(double.tryParse(item['DiscountValue'].toString()) ?? 0)}\nHSD: Không thời hạn', style: TextStyle(color: Colors.grey.shade600)),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isUsed ? Colors.grey.shade200 : AppTheme.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(item['Status'], style: TextStyle(color: isUsed ? Colors.grey : AppTheme.primaryGreen, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPointHistoryTab(RewardProvider provider) {
    if (provider.pointHistory.isEmpty) {
      return const Center(child: Text('Chưa có lịch sử điểm.', style: TextStyle(color: Colors.grey)));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: provider.pointHistory.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (context, index) {
        final item = provider.pointHistory[index];
        final rawPoints = item['PointsChange'];
        final double points = rawPoints is String ? double.parse(rawPoints) : (rawPoints as num).toDouble();
        final isPositive = points > 0;

        return ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isPositive ? AppTheme.primaryGreen.withOpacity(0.1) : AppTheme.errorRed.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(isPositive ? Icons.add_circle_outline : Icons.remove_circle_outline, color: isPositive ? AppTheme.primaryGreen : AppTheme.errorRed),
          ),
          title: Text(item['Reason'] ?? item['Type'], style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(DateFormat('dd/MM/yyyy HH:mm').format(DateTime.parse(item['CreatedDate'])), style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          trailing: Text('${isPositive ? '+' : ''}${points.toInt()}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isPositive ? AppTheme.primaryGreen : AppTheme.errorRed)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final customer = context.watch<AuthProvider>().customerData;
    final totalPointsRaw = customer?['TotalPoints'] ?? 0;
    final int currentPoints = totalPointsRaw is String ? double.parse(totalPointsRaw).toInt() : (totalPointsRaw as num).toInt();
    final membershipLevel = customer?['MembershipLevel'] ?? 'Thành viên mới';
    final fullName = customer?['FullName'] ?? 'Khách hàng';

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: Column(
        children: [
          // Header Đẹp
          Container(
            padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryGreen, Color(0xFF2E7D32)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Xin chào, $fullName', style: const TextStyle(color: Colors.white70, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text('Hạng $membershipLevel', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
                      child: const Icon(Icons.workspace_premium, color: AppTheme.warningOrange, size: 32),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Điểm tích lũy', style: TextStyle(color: Colors.grey, fontSize: 14)),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text('$currentPoints', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)),
                              const SizedBox(width: 4),
                              const Text('điểm', style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                      const Icon(Icons.qr_code_scanner, color: AppTheme.primaryGreen, size: 40),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // TabBar
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.primaryGreen,
              unselectedLabelColor: Colors.grey,
              indicatorColor: AppTheme.primaryGreen,
              indicatorWeight: 3,
              labelStyle: const TextStyle(fontWeight: FontWeight.bold),
              tabs: const [
                Tab(text: 'Đổi quà'),
                Tab(text: 'Ví Voucher'),
                Tab(text: 'Lịch sử'),
              ],
            ),
          ),
          // TabBarView
          Expanded(
            child: Consumer<RewardProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) return const Center(child: CircularProgressIndicator(color: AppTheme.primaryGreen));
                
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildExchangeTab(provider, currentPoints),
                    _buildMyVouchersTab(provider),
                    _buildPointHistoryTab(provider),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
