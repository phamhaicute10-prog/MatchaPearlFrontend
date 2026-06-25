import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/app_theme.dart';
import '../../auth/logic/auth_provider.dart';
import '../logic/voucher_provider.dart';
import '../data/voucher_model.dart';
import 'voucher_form_dialog.dart';
import '../../../shared/widgets/pagination_widget.dart';

class VouchersScreen extends StatefulWidget {
  final bool isStaff;
  const VouchersScreen({super.key, this.isStaff = false});

  @override
  State<VouchersScreen> createState() => _VouchersScreenState();
}

class _VouchersScreenState extends State<VouchersScreen> {
  String _searchQuery = '';
  int _currentPage = 1;
  final int _itemsPerPage = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VoucherProvider>().fetchVouchers();
    });
  }

  void _showVoucherForm([Voucher? voucher]) {
    showDialog(
      context: context,
      builder: (context) => VoucherFormDialog(voucher: voucher),
    );
  }

  String _formatDiscountType(Voucher voucher) {
    switch (voucher.discountType) {
      case 'PERCENTAGE':
        return 'Giảm ${voucher.discountValue?.toInt() ?? 0}%';
      case 'BUY_X_GET_Y':
        return 'Mua ${voucher.buyQuantity ?? 'X'} Tặng ${voucher.getQuantity ?? 'Y'}';
      case 'FREE_TOPPING':
        return 'Miễn phí Topping';
      case 'FIXED_PRICE':
        return 'Đồng giá ${voucher.discountValue?.toInt() ?? 0}đ';
      default:
        return voucher.discountType;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('Quản lý Mã giảm giá', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppTheme.darkBrown)),
                  SizedBox(height: 8),
                  Text('Quản lý các chương trình khuyến mãi.', style: TextStyle(fontSize: 14, color: AppTheme.lightBrown)),
                ],
              ),
              Row(
                children: [
                  Container(
                    width: 250, height: 48, padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Colors.grey),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val;
                                _currentPage = 1;
                              });
                            },
                            decoration: const InputDecoration(hintText: 'Tìm kiếm...', border: InputBorder.none),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!widget.isStaff) ...[
                    const SizedBox(width: 16),
                    GestureDetector(
                      onTap: () => _showVoucherForm(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(color: AppTheme.greenHighlight, borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          children: const [
                            Icon(Icons.add_circle_outline, size: 18, color: Colors.white), 
                            SizedBox(width: 8), 
                            Text('THÊM MỚI', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white))
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 40),
          Expanded(
            child: Consumer2<VoucherProvider, AuthProvider>(
              builder: (context, provider, auth, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.error.isNotEmpty) {
                  return Center(child: Text('Lỗi: ${provider.error}', style: const TextStyle(color: Colors.red)));
                }

                final filteredVouchers = provider.vouchers.where((v) {
                  return v.code.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                         v.description.toLowerCase().contains(_searchQuery.toLowerCase());
                }).toList();

                int totalPages = (filteredVouchers.length / _itemsPerPage).ceil();
                if (totalPages == 0) totalPages = 1;
                
                int startIndex = (_currentPage - 1) * _itemsPerPage;
                int endIndex = startIndex + _itemsPerPage;
                if (endIndex > filteredVouchers.length) {
                  endIndex = filteredVouchers.length;
                }
                
                List<Voucher> paginatedList = filteredVouchers.isEmpty ? [] : filteredVouchers.sublist(startIndex, endIndex);

                return Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: _buildTable(paginatedList, provider, auth),
                      ),
                    ),
                    const SizedBox(height: 16),
                    PaginationWidget(
                      currentPage: _currentPage,
                      totalPages: totalPages,
                      onPageChanged: (page) {
                        setState(() => _currentPage = page);
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(List<Voucher> items, VoucherProvider provider, AuthProvider auth) {
    if (items.isEmpty) return const Center(child: Padding(padding: EdgeInsets.all(40), child: Text('Không tìm thấy dữ liệu.', style: TextStyle(color: AppTheme.lightBrown))));
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(children: [
            const Expanded(flex: 3, child: Text('MÃ GIẢM GIÁ & MÔ TẢ', style: TextStyle(color: AppTheme.lightBrown, fontSize: 12, fontWeight: FontWeight.bold))),
            const Expanded(flex: 2, child: Text('LOẠI GIẢM GIÁ', style: TextStyle(color: AppTheme.lightBrown, fontSize: 12, fontWeight: FontWeight.bold))),
            const Expanded(flex: 2, child: Text('TRẠNG THÁI', style: TextStyle(color: AppTheme.lightBrown, fontSize: 12, fontWeight: FontWeight.bold))),
            if (!widget.isStaff) SizedBox(width: 180, child: Text('THAO TÁC', style: TextStyle(color: AppTheme.lightBrown, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
          ]),
        ),
        Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
        ...items.map((voucher) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(voucher.code, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.darkBrown)),
                      const SizedBox(height: 4),
                      Text(voucher.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.lightBrown, fontSize: 12)),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.orangeAccent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _formatDiscountType(voucher),
                        style: const TextStyle(color: AppTheme.orangeAccent, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Row(
                    children: [
                      CircleAvatar(radius: 4, backgroundColor: voucher.status == 1 ? AppTheme.greenHighlight : Colors.red),
                      const SizedBox(width: 8),
                      Text(
                        voucher.status == 1 ? 'Hoạt động' : 'Tạm ngưng', 
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: voucher.status == 1 ? AppTheme.greenHighlight : Colors.red)
                      ),
                    ],
                  ),
                ),
                if (!widget.isStaff)
                  SizedBox(
                    width: 180,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Switch(
                          value: voucher.status == 1,
                          activeThumbColor: AppTheme.greenHighlight,
                          onChanged: (value) {
                            final updated = Voucher(
                              id: voucher.id,
                              code: voucher.code,
                              description: voucher.description,
                              discountType: voucher.discountType,
                              discountValue: voucher.discountValue,
                              buyQuantity: voucher.buyQuantity,
                              getQuantity: voucher.getQuantity,
                              targetCategoryId: voucher.targetCategoryId,
                              status: value ? 1 : 0,
                            );
                            provider.updateVoucher(updated);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
                          onPressed: () => _showVoucherForm(voucher),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Xác nhận xóa'),
                                content: Text('Bạn có chắc muốn xóa mã ${voucher.code}?'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      provider.deleteVoucher(voucher.id);
                                    },
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                    child: const Text('Xóa', style: TextStyle(color: Colors.white)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
              ]),
            ),
            Divider(height: 1, color: Colors.grey.withOpacity(0.1)),
          ],
        )),
      ]),
    );
  }
}
