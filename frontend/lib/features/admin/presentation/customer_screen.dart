import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../logic/customer_provider.dart';
import '../../../core/app_theme.dart';
import '../../../core/models.dart';
import '../../../core/utils/validators.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  final TextEditingController _searchController = TextEditingController();
  final NumberFormat _currencyFormat = NumberFormat('#,##0', 'vi_VN');
  List<Customer> _filteredCustomers = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    await context.read<CustomerProvider>().fetchCustomers();
    _filterCustomers(_searchController.text);
  }

  void _filterCustomers(String query) {
    final provider = context.read<CustomerProvider>();
    setState(() {
      if (query.isEmpty) {
        _filteredCustomers = provider.customers;
      } else {
        final q = query.toLowerCase();
        _filteredCustomers = provider.customers.where((c) {
          return c.fullName.toLowerCase().contains(q) || 
                 c.phone.contains(q) ||
                 (c.email != null && c.email!.toLowerCase().contains(q));
        }).toList();
      }
    });
  }

  void _showCustomerDialog({Customer? customer}) {
    final nameController = TextEditingController(text: customer?.fullName ?? '');
    final phoneController = TextEditingController(text: customer?.phone ?? '');
    final emailController = TextEditingController(text: customer?.email ?? '');
    final passwordController = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Container(
                width: 450,
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(customer == null ? 'Thêm Khách Hàng Mới' : 'Cập Nhật Khách Hàng', 
                         style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                    const SizedBox(height: 24),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Họ và tên (*)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Số điện thoại (*)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.phone),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.email),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: customer == null ? 'Mật khẩu đăng nhập (*)' : 'Mật khẩu mới (bỏ trống nếu không đổi)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        prefixIcon: const Icon(Icons.lock),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.greenHighlight,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: isSaving ? null : () async {
                            if (nameController.text.isEmpty || phoneController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Vui lòng nhập họ tên và số điện thoại'), backgroundColor: Colors.red),
                              );
                              return;
                            }

                            if (customer == null || passwordController.text.isNotEmpty) {
                              final passwordError = AppValidators.validatePassword(passwordController.text);
                              if (passwordError != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(passwordError), backgroundColor: Colors.red),
                                );
                                return;
                              }
                            }

                            setStateDialog(() => isSaving = true);
                            final provider = context.read<CustomerProvider>();
                            bool success;
                            
                            if (customer == null) {
                              success = await provider.createCustomer(
                                nameController.text, 
                                phoneController.text,
                                email: emailController.text,
                                password: passwordController.text,
                              );
                            } else {
                              success = await provider.updateCustomer(
                                customer.id,
                                nameController.text,
                                phoneController.text,
                                email: emailController.text,
                                password: passwordController.text,
                              );
                            }

                            setStateDialog(() => isSaving = false);
                            if (success && mounted) {
                              Navigator.pop(context);
                              _filterCustomers(_searchController.text);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(customer == null ? 'Thêm thành công!' : 'Cập nhật thành công!'), backgroundColor: AppTheme.greenHighlight),
                              );
                            } else if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(provider.errorMessage ?? 'Có lỗi xảy ra'), backgroundColor: Colors.red),
                              );
                            }
                          },
                          child: isSaving 
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Lưu', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }

  void _deleteCustomer(Customer customer) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xác nhận xóa', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
        content: Text('Bạn có chắc chắn muốn xóa khách hàng ${customer.fullName} không?\n\nLưu ý: Hành động này sẽ xóa toàn bộ điểm tích lũy và voucher của khách hàng, nhưng báo cáo doanh thu sẽ không bị ảnh hưởng.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await context.read<CustomerProvider>().deleteCustomer(customer.id);
              if (success && mounted) {
                _filterCustomers(_searchController.text);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Xóa thành công!'), backgroundColor: Colors.green));
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.read<CustomerProvider>().errorMessage ?? 'Lỗi'), backgroundColor: Colors.red));
              }
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppTheme.lightBrown, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getRankColor(String? rank) {
    switch (rank?.toLowerCase()) {
      case 'bạc': return Colors.blue;
      case 'vàng': return Colors.orange;
      case 'kim cương': return Colors.purple;
      case 'đồng':
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerProvider>();
    
    // Tính toán số liệu tổng quan
    final totalCustomers = provider.customers.length;
    final totalSpent = provider.customers.fold(0.0, (sum, item) => sum + item.totalSpent);
    final avgSpent = totalCustomers > 0 ? totalSpent / totalCustomers : 0.0;
    final vipCustomers = provider.customers.where((c) => (c.membershipLevel ?? 'Đồng') != 'Đồng').length;

    return Container(
      color: AppTheme.creamBackground,
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.people, color: AppTheme.greenHighlight, size: 32),
                  const SizedBox(width: 12),
                  const Text('Danh sách khách hàng', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.darkBrown,
                  elevation: 0,
                  side: BorderSide(color: Colors.grey.shade300),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _loadData,
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Làm mới'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Dashboard Cards
          Row(
            children: [
              _buildSummaryCard('Tổng khách hàng', totalCustomers.toString(), Icons.people_outline, Colors.blue),
              const SizedBox(width: 16),
              _buildSummaryCard('Tổng chi tiêu', '${_currencyFormat.format(totalSpent)} đ', Icons.payments_outlined, AppTheme.greenHighlight),
              const SizedBox(width: 16),
              _buildSummaryCard('Trung bình chi tiêu', '${_currencyFormat.format(avgSpent)} đ', Icons.trending_up, Colors.purple),
              const SizedBox(width: 16),
              _buildSummaryCard('Khách VIP', vipCustomers.toString(), Icons.workspace_premium, Colors.orange),
            ],
          ),
          const SizedBox(height: 24),

          // Main Table Area
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(
                children: [
                  // Toolbar
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _searchController,
                            onChanged: _filterCustomers,
                            decoration: InputDecoration(
                              hintText: 'Tìm theo tên, SĐT, email...',
                              prefixIcon: const Icon(Icons.search, color: Colors.grey),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(vertical: 0),
                            ),
                          ),
                        ),
                        const Spacer(),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.greenHighlight,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () => _showCustomerDialog(),
                          icon: const Icon(Icons.add, color: Colors.white),
                          label: const Text('Thêm khách hàng', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: Colors.black12),
                  
                  // Table Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    color: Colors.grey.shade50,
                    child: Row(
                      children: const [
                        SizedBox(width: 40, child: Text('#', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey))),
                        Expanded(flex: 2, child: Text('KHÁCH HÀNG', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12))),
                        Expanded(flex: 2, child: Text('ĐIỆN THOẠI', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12))),
                        Expanded(flex: 2, child: Text('EMAIL', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12))),
                        Expanded(flex: 1, child: Text('SỐ ĐƠN', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12), textAlign: TextAlign.center)),
                        Expanded(flex: 2, child: Text('CHI TIÊU (Đ)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12))),
                        Expanded(flex: 1, child: Text('ĐIỂM', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12))),
                        Expanded(flex: 2, child: Text('MEMBERSHIP', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12))),
                        Expanded(flex: 2, child: Text('ĐƠN CUỐI', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12))),
                        SizedBox(width: 80, child: Text('THAO TÁC', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12), textAlign: TextAlign.center)),
                      ],
                    ),
                  ),
                  
                  // Table Body
                  Expanded(
                    child: provider.isLoading
                      ? const Center(child: CircularProgressIndicator(color: AppTheme.greenHighlight))
                      : _filteredCustomers.isEmpty
                          ? const Center(child: Text('Không tìm thấy khách hàng nào', style: TextStyle(color: Colors.grey)))
                          : ListView.separated(
                              itemCount: _filteredCustomers.length,
                              separatorBuilder: (_, _) => const Divider(height: 1, color: Colors.black12),
                              itemBuilder: (context, index) {
                                final customer = _filteredCustomers[index];
                                final rankColor = _getRankColor(customer.membershipLevel);
                                
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                  child: Row(
                                    children: [
                                      SizedBox(width: 40, child: Text('${index + 1}', style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold))),
                                      Expanded(flex: 2, child: Text(customer.fullName, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown))),
                                      Expanded(flex: 2, child: Text(customer.phone, style: const TextStyle(color: AppTheme.lightBrown))),
                                      Expanded(flex: 2, child: Text(customer.email ?? '-', style: const TextStyle(color: AppTheme.lightBrown))),
                                      Expanded(flex: 1, child: Text('${customer.orderCount}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue), textAlign: TextAlign.center)),
                                      Expanded(flex: 2, child: Text(_currencyFormat.format(customer.totalSpent), style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.greenHighlight))),
                                      Expanded(flex: 1, child: Text('${customer.totalPoints.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange))),
                                      Expanded(
                                        flex: 2,
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: rankColor.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              customer.membershipLevel ?? 'Đồng',
                                              style: TextStyle(color: rankColor, fontWeight: FontWeight.bold, fontSize: 12),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(flex: 2, child: Text(customer.lastOrderDate != null ? DateFormat('dd/MM/yyyy').format(DateTime.parse(customer.lastOrderDate!)) : '-', style: const TextStyle(color: AppTheme.lightBrown))),
                                      SizedBox(
                                        width: 80,
                                        child: PopupMenuButton<String>(
                                          icon: const Icon(Icons.more_vert, color: Colors.grey),
                                          onSelected: (value) {
                                            if (value == 'edit') {
                                              _showCustomerDialog(customer: customer);
                                            } else if (value == 'delete') {
                                              _deleteCustomer(customer);
                                            }
                                          },
                                          itemBuilder: (context) => [
                                            const PopupMenuItem(value: 'edit', child: Text('Sửa')),
                                            const PopupMenuItem(value: 'delete', child: Text('Xóa', style: TextStyle(color: Colors.red))),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
