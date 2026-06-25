import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/staff_provider.dart';
import '../../../core/app_theme.dart';
import '../../../core/utils/validators.dart';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<dynamic> _filteredStaffs = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StaffProvider>().fetchStaffs().then((_) {
        _filterStaffs('');
      });
    });
  }

  void _filterStaffs(String query) {
    final provider = context.read<StaffProvider>();
    setState(() {
      if (query.isEmpty) {
        _filteredStaffs = provider.staffs;
      } else {
        _filteredStaffs = provider.staffs.where((s) {
          final name = (s['FullName'] ?? s['Username'] ?? '').toString().toLowerCase();
          final phone = (s['Phone'] ?? '').toString();
          final email = (s['Email'] ?? '').toString().toLowerCase();
          return name.contains(query.toLowerCase()) || 
                 phone.contains(query) ||
                 email.contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddStaffDialog() {
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    String role = 'staff';
    String status = 'active';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Container(
                width: 600,
                padding: const EdgeInsets.all(32),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: AppTheme.greenHighlight.withOpacity(0.1), shape: BoxShape.circle),
                            child: const Icon(Icons.person_add, color: AppTheme.greenHighlight, size: 28),
                          ),
                          const SizedBox(width: 16),
                          const Text('Thêm Nhân Sự Mới', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Tài khoản đăng nhập', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                                const SizedBox(height: 16),
                                TextField(
                                  controller: usernameController,
                                  autofocus: true,
                                  decoration: InputDecoration(
                                    labelText: 'Tên đăng nhập (*)',
                                    prefixIcon: const Icon(Icons.account_circle, color: Colors.grey),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextField(
                                  controller: passwordController,
                                  decoration: InputDecoration(
                                    labelText: 'Mật khẩu (*)',
                                    prefixIcon: const Icon(Icons.lock, color: Colors.grey),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 8, left: 4),
                                  child: Text('Tối thiểu 6 ký tự, gồm chữ HOA, chữ thường, số và ký tự đặc biệt.', style: TextStyle(fontSize: 11, color: Colors.grey[600], fontStyle: FontStyle.italic)),
                                ),
                                const SizedBox(height: 24),
                                const Text('Phân quyền & Trạng thái', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  initialValue: role,
                                  decoration: InputDecoration(
                                    labelText: 'Chức vụ',
                                    prefixIcon: const Icon(Icons.badge, color: Colors.grey),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                  items: const [
                                    DropdownMenuItem(value: 'staff', child: Text('Nhân viên')),
                                  ],
                                  onChanged: (v) => setStateDialog(() => role = v!),
                                ),
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  initialValue: status,
                                  decoration: InputDecoration(
                                    labelText: 'Trạng thái',
                                    prefixIcon: const Icon(Icons.toggle_on, color: Colors.grey),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                  items: const [
                                    DropdownMenuItem(value: 'active', child: Text('Hoạt động')),
                                    DropdownMenuItem(value: 'inactive', child: Text('Tạm nghỉ')),
                                  ],
                                  onChanged: (v) => setStateDialog(() => status = v!),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 32),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Thông tin cá nhân', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                                const SizedBox(height: 16),
                                TextField(
                                  controller: nameController,
                                  decoration: InputDecoration(
                                    labelText: 'Họ tên',
                                    prefixIcon: const Icon(Icons.person, color: Colors.grey),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextField(
                                  controller: phoneController,
                                  keyboardType: TextInputType.phone,
                                  decoration: InputDecoration(
                                    labelText: 'Số điện thoại',
                                    prefixIcon: const Icon(Icons.phone, color: Colors.grey),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextField(
                                  controller: emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: const Icon(Icons.email, color: Colors.grey),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Hủy bỏ', style: TextStyle(color: AppTheme.lightBrown, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 16),
                          ElevatedButton(
                            onPressed: () async {
                              final user = usernameController.text;
                              final pass = passwordController.text;
                              if (user.isEmpty || pass.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng nhập tên đăng nhập và mật khẩu!')));
                                return;
                              }
                              final passError = AppValidators.validatePassword(pass);
                              if (passError != null) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(passError), backgroundColor: Colors.red));
                                return;
                              }
                              Navigator.pop(context);
                              final ok = await context.read<StaffProvider>().addStaff(user, pass, nameController.text, phoneController.text, emailController.text, role, status);
                              if (ok) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã thêm nhân viên thành công!')));
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.read<StaffProvider>().errorMessage ?? 'Lỗi thêm nhân viên')));
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.greenHighlight,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Tạo mới', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEditStaffDialog(Map<String, dynamic> item) {
    final passwordController = TextEditingController(text: item['Password']);
    final nameController = TextEditingController(text: item['FullName']);
    final phoneController = TextEditingController(text: item['Phone']);
    final emailController = TextEditingController(text: item['Email']);
    String role = item['Role'] ?? 'staff';
    String status = item['Status'] ?? 'active';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Container(
                width: 600,
                padding: const EdgeInsets.all(32),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), shape: BoxShape.circle),
                            child: const Icon(Icons.edit, color: Colors.blue, size: 28),
                          ),
                          const SizedBox(width: 16),
                          Text('Sửa Thông Tin: @${item['Username']}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                        ],
                      ),
                      const SizedBox(height: 32),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Tài khoản đăng nhập', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                                const SizedBox(height: 16),
                                TextField(
                                  controller: passwordController,
                                  decoration: InputDecoration(
                                    labelText: 'Mật khẩu mới (bỏ trống nếu giữ nguyên)',
                                    prefixIcon: const Icon(Icons.lock, color: Colors.grey),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 8, left: 4),
                                  child: Text('Tối thiểu 6 ký tự, gồm chữ HOA, chữ thường, số và ký tự đặc biệt.', style: TextStyle(fontSize: 11, color: Colors.grey[600], fontStyle: FontStyle.italic)),
                                ),
                                const SizedBox(height: 24),
                                const Text('Phân quyền & Trạng thái', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  initialValue: role,
                                  decoration: InputDecoration(
                                    labelText: 'Chức vụ',
                                    prefixIcon: const Icon(Icons.badge, color: Colors.grey),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                  items: const [
                                    DropdownMenuItem(value: 'staff', child: Text('Nhân viên')),
                                    DropdownMenuItem(value: 'admin', child: Text('Quản lý')),
                                  ],
                                  onChanged: (v) => setStateDialog(() => role = v!),
                                ),
                                const SizedBox(height: 16),
                                DropdownButtonFormField<String>(
                                  initialValue: status,
                                  decoration: InputDecoration(
                                    labelText: 'Trạng thái',
                                    prefixIcon: const Icon(Icons.toggle_on, color: Colors.grey),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                  items: const [
                                    DropdownMenuItem(value: 'active', child: Text('Hoạt động')),
                                    DropdownMenuItem(value: 'inactive', child: Text('Tạm nghỉ')),
                                  ],
                                  onChanged: (v) => setStateDialog(() => status = v!),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 32),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Thông tin cá nhân', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                                const SizedBox(height: 16),
                                TextField(
                                  controller: nameController,
                                  decoration: InputDecoration(
                                    labelText: 'Họ tên',
                                    prefixIcon: const Icon(Icons.person, color: Colors.grey),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextField(
                                  controller: phoneController,
                                  keyboardType: TextInputType.phone,
                                  decoration: InputDecoration(
                                    labelText: 'Số điện thoại',
                                    prefixIcon: const Icon(Icons.phone, color: Colors.grey),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextField(
                                  controller: emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: const Icon(Icons.email, color: Colors.grey),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Hủy bỏ', style: TextStyle(color: AppTheme.lightBrown, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 16),
                          ElevatedButton(
                            onPressed: () async {
                              final pass = passwordController.text;
                              if (pass.isNotEmpty && pass != item['Password']) {
                                final passError = AppValidators.validatePassword(pass);
                                if (passError != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(passError), backgroundColor: Colors.red));
                                  return;
                                }
                              }
                              Navigator.pop(context);
                              final ok = await context.read<StaffProvider>().updateStaff(item['UserID'], pass, nameController.text, phoneController.text, emailController.text, role, status);
                              if (ok) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã cập nhật nhân viên thành công!')));
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.read<StaffProvider>().errorMessage ?? 'Lỗi cập nhật nhân viên')));
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Lưu thay đổi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StaffProvider>();
    if (_searchController.text.isEmpty) {
      _filteredStaffs = provider.staffs;
    }

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Quản lý Nhân Sự',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
              ),
              Text(
                'Quản lý thông tin và tài khoản đăng nhập của nhân viên',
                style: TextStyle(fontSize: 14, color: AppTheme.lightBrown),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          Consumer<StaffProvider>(
            builder: (context, provider, child) {
              final totalStaff = provider.staffs.length;
              return Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: _buildStatCard('Tổng Nhân Viên', totalStaff.toString(), 'Tổng số nhân sự', Icons.people, Colors.blue),
                  ),
                  const Spacer(flex: 2), // Giữ lại card đầu tiên và chừa khoảng trống
                ],
              );
            }
          ),
          
          const SizedBox(height: 24),
          const Text('Hồ Sơ Nhân Viên', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
          const SizedBox(height: 8),
          Container(height: 2, width: 100, color: AppTheme.greenHighlight),
          const SizedBox(height: 16),
          
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: _filterStaffs,
                            decoration: InputDecoration(
                              hintText: 'Tìm kiếm theo tên hoặc số điện thoại...',
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        ElevatedButton.icon(
                          onPressed: _showAddStaffDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('Thêm'),
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.greenHighlight, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14)),
                        )
                      ],
                    ),
                  ),
                  Container(color: Colors.white, child: _buildTableHeader()),
                  Expanded(
                    child: provider.isLoading && _filteredStaffs.isEmpty
                        ? const Center(child: CircularProgressIndicator())
                        : ListView.separated(
                            itemCount: _filteredStaffs.length,
                            separatorBuilder: (c, i) => Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
                            itemBuilder: (context, index) {
                              return _buildTableRow(_filteredStaffs[index]);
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

  Widget _buildStatCard(String title, String count, String subtitle, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: AppTheme.lightBrown, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(count, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: AppTheme.lightBrown)),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: const [
          Expanded(flex: 3, child: Text('Nhân Viên', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown))),
          Expanded(flex: 2, child: Text('Chức vụ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown))),
          Expanded(flex: 2, child: Text('Điện thoại', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown))),
          Expanded(flex: 3, child: Text('Email', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown))),
          Expanded(flex: 1, child: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown), textAlign: TextAlign.center)),
          Expanded(flex: 2, child: Text('Hành Động', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.lightBrown), textAlign: TextAlign.right)),
        ],
      ),
    );
  }

  Widget _buildTableRow(Map<String, dynamic> item) {
    String name = item['FullName'] ?? item['Username'];
    String shortName = name.isNotEmpty ? name.substring(0, 2).toUpperCase() : 'NV';
    String role = item['Role'] == 'admin' ? 'Quản lý' : 'Nhân viên';
    String status = item['Status'] ?? 'active';
    bool isActive = status == 'active';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.greenHighlight.withOpacity(0.8),
                  child: Text(shortName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                    Text(item['Username'], style: const TextStyle(fontSize: 12, color: AppTheme.lightBrown)),
                  ],
                ),
              ],
            ),
          ),
          Expanded(flex: 2, child: Text(role, style: const TextStyle(color: AppTheme.darkBrown, fontWeight: FontWeight.bold))),
          Expanded(flex: 2, child: Text(item['Phone'] ?? 'N/A', style: const TextStyle(color: AppTheme.darkBrown, fontWeight: FontWeight.bold))),
          Expanded(flex: 3, child: Text(item['Email'] != null && item['Email'].toString().isNotEmpty ? item['Email'] : 'N/A', style: const TextStyle(color: AppTheme.darkBrown, fontWeight: FontWeight.bold))),
          Expanded(
            flex: 1, 
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: isActive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Text(isActive ? 'Hoạt động' : 'Tạm nghỉ', style: TextStyle(color: isActive ? Colors.green : Colors.red, fontSize: 11, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            ),
          ),
          Expanded(
            flex: 2,
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                IconButton(icon: const Icon(Icons.edit, size: 18, color: Colors.blue), padding: EdgeInsets.zero, constraints: const BoxConstraints(), onPressed: () => _showEditStaffDialog(item)),
                IconButton(
                  icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                  padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Xác nhận xóa'),
                        content: const Text('Bạn có chắc chắn muốn xóa nhân viên này?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Không')),
                          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Có', style: TextStyle(color: Colors.red))),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await context.read<StaffProvider>().deleteStaff(item['UserID']);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
