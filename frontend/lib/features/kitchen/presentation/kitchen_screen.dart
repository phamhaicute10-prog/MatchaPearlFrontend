import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../logic/kitchen_provider.dart';
import '../../../core/app_theme.dart';
import '../../../shared/widgets/invoice_dialog.dart';

class KitchenScreen extends StatelessWidget {
  const KitchenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _KitchenScreenContent();
  }
}

class _KitchenScreenContent extends StatefulWidget {
  const _KitchenScreenContent();

  @override
  State<_KitchenScreenContent> createState() => _KitchenScreenContentState();
}

class _KitchenScreenContentState extends State<_KitchenScreenContent> {
  final NumberFormat _currencyFormat = NumberFormat.decimalPattern('vi_VN');

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KitchenProvider>();

    return Scaffold(
      backgroundColor: AppTheme.creamBackground,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Khu Pha Chế (KDS)',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.greenHighlight,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => provider.fetchOrders(),
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  label: const Text('Làm mới', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.greenHighlight,
                  ),
                )
              ],
            ),
            const SizedBox(height: 24),

            if (provider.isLoading && provider.pendingOrders.isEmpty && provider.inProgressOrders.isEmpty)
              const Expanded(child: Center(child: CircularProgressIndicator(color: AppTheme.greenHighlight)))
            else if (provider.errorMessage != null)
              Expanded(child: Center(child: Text(provider.errorMessage!, style: const TextStyle(color: Colors.red))))
            else
              // Kanban Board
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildKanbanColumn(
                      context,
                      title: 'CHỜ XÁC NHẬN (App)',
                      orders: provider.pendingOrders,
                      color: Colors.orange,
                      icon: Icons.pending_actions,
                      actionLabel: 'Nhận Đơn & Bắt Đầu',
                      onAction: (orderId) => provider.updateOrderStatus(orderId, 'IN_PROGRESS'),
                      secondaryActionLabel: 'Hủy Đơn',
                      onSecondaryAction: (orderId) {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Xác nhận Hủy Đơn'),
                            content: const Text('Bạn có chắc chắn muốn hủy đơn hàng này không? Khách hàng sẽ nhận được thông báo hủy.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Không', style: TextStyle(color: Colors.grey))),
                              ElevatedButton(
                                onPressed: () {
                                  provider.updateOrderStatus(orderId, 'CANCELLED');
                                  Navigator.pop(ctx);
                                },
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                child: const Text('Hủy Đơn', style: TextStyle(color: Colors.white)),
                              ),
                            ],
                          )
                        );
                      },
                    ),
                    const SizedBox(width: 16),
                    _buildKanbanColumn(
                      context,
                      title: 'ĐANG LÀM',
                      orders: provider.inProgressOrders,
                      color: Colors.blue,
                      icon: Icons.coffee_maker,
                      actionLabel: 'Xong, Chờ Giao',
                      onAction: (orderId) => provider.updateOrderStatus(orderId, 'DELIVERING'),
                    ),
                    const SizedBox(width: 16),
                    _buildKanbanColumn(
                      context,
                      title: 'ĐANG GIAO / CHỜ NHẬN',
                      orders: provider.deliveringOrders,
                      color: AppTheme.greenHighlight,
                      icon: Icons.delivery_dining,
                      actionLabel: 'Hoàn Thành',
                      onAction: (orderId) => provider.updateOrderStatus(orderId, 'COMPLETED'),
                    ),
                  ],
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget _buildKanbanColumn(
    BuildContext context, {
    required String title,
    required List<dynamic> orders,
    required Color color,
    required IconData icon,
    required String actionLabel,
    required Function(int) onAction,
    String? secondaryActionLabel,
    Function(int)? onSecondaryAction,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  '$title (${orders.length})',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final order = orders[index];
                  return _buildOrderCard(context, order, color, actionLabel, onAction, secondaryActionLabel, onSecondaryAction);
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, dynamic order, Color color, String actionLabel, Function(int) onAction, String? secondaryActionLabel, Function(int)? onSecondaryAction) {
    final int orderId = order['OrderID'];
    final String time = DateFormat('HH:mm - dd/MM').format(DateTime.parse(order['CreatedAt']));
    final double total = double.tryParse(order['FinalAmount']?.toString() ?? '0') ?? 0;
    
    // Nguồn đơn hàng
    final bool isOnline = order['CreatedBy'] == null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#ORD-$orderId',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isOnline ? Colors.purple[50] : Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isOnline ? 'ONLINE' : 'TẠI QUẦY',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isOnline ? Colors.purple[800] : Colors.blue[800],
                    ),
                  ),
                )
              ],
            ),
            const SizedBox(height: 4),
            Text(time, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 12),
            Text(
              '${_currencyFormat.format(total)}đ',
              style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                InkWell(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => InvoiceDialog(orderId: orderId),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Text('Xem chi tiết', style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline, fontSize: 13)),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  children: [
                    if (secondaryActionLabel != null && onSecondaryAction != null)
                      ElevatedButton(
                        onPressed: () => onSecondaryAction(orderId),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red[50],
                          foregroundColor: Colors.red,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        child: Text(secondaryActionLabel, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ElevatedButton(
                      onPressed: () => onAction(orderId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      child: Text(actionLabel, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
