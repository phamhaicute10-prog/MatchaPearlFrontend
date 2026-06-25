import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/auth/logic/auth_provider.dart';
import '../core/app_theme.dart';
import '../features/admin/presentation/dashboard_screen.dart';
import '../features/admin/presentation/overview_screen.dart';
import '../features/pos_menu/presentation/pos_screen.dart';
import '../features/admin/presentation/inventory_screen.dart';
import '../features/admin/presentation/payment_config_screen.dart';
import '../features/vouchers/presentation/vouchers_screen.dart';
import '../features/cart/presentation/orders_screen.dart';
import '../features/admin/presentation/warehouse_screen.dart';
import '../features/admin/presentation/staff_screen.dart';
import '../features/kitchen/presentation/kitchen_screen.dart';
import '../features/kitchen/logic/kitchen_provider.dart';
import '../core/api_config.dart';
import '../features/auth/presentation/profile_dialog.dart';
import '../features/admin/presentation/customer_screen.dart';
class TabletLayout extends StatefulWidget {
  const TabletLayout({super.key});

  @override
  State<TabletLayout> createState() => _TabletLayoutState();
}

class _TabletLayoutState extends State<TabletLayout> {
  String _selectedMenu = 'Bán Hàng';
  late KitchenProvider _kitchenProvider;

  @override
  void initState() {
    super.initState();
    _kitchenProvider = KitchenProvider();
  }

  @override
  void dispose() {
    _kitchenProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final role = auth.currentUser?['Role'] ?? 'staff';

    List<String> menuItems = [];
    List<IconData> menuIcons = [];

    if (role == 'admin') {
      menuItems = ['Tổng Quan', 'Đơn Hàng', 'Thực Đơn', 'Kho', 'Khuyến Mãi', 'Khách hàng', 'Nhân Sự', 'Cổng Thanh Toán', 'Báo Cáo'];
      menuIcons = [Icons.dashboard, Icons.receipt_long, Icons.inventory_2, Icons.warehouse, Icons.local_offer, Icons.stars, Icons.people, Icons.account_balance_wallet, Icons.analytics];
    } else {
      menuItems = ['Bán Hàng', 'Khu Pha Chế', 'Kho', 'Khuyến Mãi', 'Báo Cáo'];
      menuIcons = [Icons.point_of_sale, Icons.kitchen, Icons.warehouse, Icons.local_offer, Icons.analytics];
    }

    if (!menuItems.contains(_selectedMenu)) {
      _selectedMenu = menuItems.first;
    }

    return ChangeNotifierProvider.value(
      value: _kitchenProvider,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: Row(
        children: [
          // Sidebar
          Container(
            width: 250,
            color: AppTheme.sidebarBackground,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset('assets/images/logo.png', width: 42, height: 42, fit: BoxFit.cover),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Matcha Pearl',
                          style: TextStyle(
                            color: AppTheme.greenHighlight,
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            fontStyle: FontStyle.italic,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                // User Info
                InkWell(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => const ProfileDialog(),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Row(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.greenHighlight, width: 2),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, spreadRadius: 1)],
                          ),
                          child: CircleAvatar(
                            backgroundColor: Colors.orange[200],
                            radius: 24,
                            backgroundImage: auth.currentUser?['Avatar'] != null 
                              ? NetworkImage('${ApiConfig.baseUrl}${auth.currentUser!['Avatar']}') 
                              : null as ImageProvider?,
                            child: auth.currentUser?['Avatar'] == null 
                              ? const Icon(Icons.person, color: AppTheme.darkBrown, size: 28) 
                              : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                auth.currentUser?['FullName'] ?? auth.currentUser?['Username'] ?? 'Nhân viên',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkBrown,
                                  fontSize: 14,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              Text(
                                role == 'admin' ? 'Quản lý' : 'Nhân viên',
                                style: const TextStyle(
                                  color: AppTheme.lightBrown,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                // Menu Items
                Expanded(
                  child: ListView.builder(
                    itemCount: menuItems.length,
                    itemBuilder: (context, index) {
                      bool isSelected = _selectedMenu == menuItems[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _selectedMenu = menuItems[index];
                            });
                          },
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            decoration: BoxDecoration(
                              color: isSelected ? AppTheme.darkBrown : Colors.transparent,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  menuIcons[index],
                                  color: isSelected ? AppTheme.white : AppTheme.darkBrown,
                                  size: 20,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    menuItems[index],
                                    style: TextStyle(
                                      color: isSelected ? AppTheme.white : AppTheme.darkBrown,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                if (menuItems[index] == 'Khu Pha Chế')
                                  Consumer<KitchenProvider>(
                                    builder: (context, kitchen, child) {
                                      if (kitchen.pendingOrders.isNotEmpty) {
                                        return Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: const BoxDecoration(
                                            color: Colors.red,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            '${kitchen.pendingOrders.length}',
                                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                          ),
                                        );
                                      }
                                      return const SizedBox.shrink();
                                    },
                                  )
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: InkWell(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Xác nhận đăng xuất'),
                          content: const Text('Bạn có chắc chắn muốn đăng xuất khỏi hệ thống không?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Không', style: TextStyle(color: Colors.grey)),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                              onPressed: () {
                                Navigator.pop(context); // Close confirmation
                                context.read<AuthProvider>().logout();
                              },
                              child: const Text('Có', style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.red.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.logout, color: Colors.red, size: 20),
                          SizedBox(width: 8),
                          Text('Đăng xuất', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Main Content
          Expanded(
            child: Container(
              color: AppTheme.creamBackground,
              child: _buildContent(role),
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildContent(String role) {
    if (role == 'admin') {
      switch (_selectedMenu) {
        case 'Tổng Quan':
          return const OverviewScreen();
        case 'Bán Hàng':
          return const PosScreen();
        case 'Đơn Hàng':
          return const OrdersScreen();
        case 'Khu Pha Chế':
          return const KitchenScreen();
        case 'Thực Đơn':
          return const InventoryScreen();
        case 'Kho':
          return const WarehouseScreen();
        case 'Khuyến Mãi':
          return const VouchersScreen();
        case 'Khách hàng':
          return const CustomerScreen();
        case 'Nhân Sự':
          return const StaffScreen();
        case 'Cổng Thanh Toán':
          return const PaymentConfigScreen();
        case 'Báo Cáo':
          return const DashboardScreen();
        default:
          return const Center(child: Text('Không tìm thấy trang'));
      }
    } else {
      switch (_selectedMenu) {
        case 'Bán Hàng':
          return const PosScreen();
        case 'Khu Pha Chế':
          return const KitchenScreen();
        case 'Kho':
          return const WarehouseScreen(isStaff: true);
        case 'Khuyến Mãi':
          return const VouchersScreen(isStaff: true);
        case 'Báo Cáo':
          return const DashboardScreen();
        default:
          return const Center(child: Text('Không tìm thấy trang'));
      }
    }
  }
}
