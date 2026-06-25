import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/app_theme.dart';
import '../../auth/logic/auth_provider.dart';

class PaymentConfigScreen extends StatefulWidget {
  const PaymentConfigScreen({super.key});

  @override
  State<PaymentConfigScreen> createState() => _PaymentConfigScreenState();
}

class _PaymentConfigScreenState extends State<PaymentConfigScreen> {
  final _payosClientIdCtrl = TextEditingController();
  final _payosApiKeyCtrl = TextEditingController();
  final _payosChecksumKeyCtrl = TextEditingController();
  bool _isEditing = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      _payosClientIdCtrl.text = user['PayosClientId'] ?? '';
      _payosApiKeyCtrl.text = user['PayosApiKey'] ?? '';
      _payosChecksumKeyCtrl.text = user['PayosChecksumKey'] ?? '';
    }
  }

  @override
  void dispose() {
    _payosClientIdCtrl.dispose();
    _payosApiKeyCtrl.dispose();
    _payosChecksumKeyCtrl.dispose();
    super.dispose();
  }

  void _handleSave() async {
    final auth = context.read<AuthProvider>();
    if (auth.currentUser == null) return;
    
    final user = auth.currentUser!;
    final success = await auth.updateProfile(
      user['UserID'],
      user['FullName'] ?? '',
      user['Phone'] ?? '',
      user['Email'] ?? '',
      _payosClientIdCtrl.text,
      _payosApiKeyCtrl.text,
      _payosChecksumKeyCtrl.text,
      null, // avatar
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cập nhật Cổng Thanh Toán thành công!')));
      setState(() {
        _isEditing = false;
      });
    }
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller, {bool isPassword = false, bool readOnly = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: readOnly ? Colors.grey[100] : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
          ),
          child: TextField(
            controller: controller,
            obscureText: isPassword && _obscurePassword,
            readOnly: readOnly,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: AppTheme.lightBrown),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              border: InputBorder.none,
              suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: AppTheme.lightBrown),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  )
                : null,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    if (user == null) return const SizedBox();

    return Container(
      color: AppTheme.creamBackground,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Cấu Hình Cổng Thanh Toán', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
          const SizedBox(height: 8),
          const Text('Cập nhật thông tin kết nối ví điện tử PayOS để nhận thanh toán chuyển khoản', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),

          Expanded(
            child: Center(
              child: Container(
                width: 600,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.greenHighlight.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.account_balance_wallet, color: AppTheme.greenHighlight, size: 32),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Tích hợp PayOS', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
                                Text('Thanh toán quét mã QR tự động', style: TextStyle(fontSize: 12, color: AppTheme.lightBrown)),
                              ],
                            ),
                          ),
                          if (!_isEditing)
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.darkBrown,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              onPressed: () => setState(() => _isEditing = true),
                              icon: const Icon(Icons.edit, size: 16),
                              label: const Text('CHỈNH SỬA'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      
                      if (auth.errorMessage != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 24),
                          decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(8)),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, color: Colors.red),
                              const SizedBox(width: 8),
                              Expanded(child: Text(auth.errorMessage!, style: const TextStyle(color: Colors.red))),
                            ],
                          ),
                        ),

                      _buildTextField('PAYOS CLIENT ID', 'Nhập Client ID', _payosClientIdCtrl, readOnly: !_isEditing, isPassword: true),
                      const SizedBox(height: 20),
                      _buildTextField('PAYOS API KEY', 'Nhập API Key', _payosApiKeyCtrl, readOnly: !_isEditing, isPassword: true),
                      const SizedBox(height: 20),
                      _buildTextField('PAYOS CHECKSUM KEY', 'Nhập Checksum Key', _payosChecksumKeyCtrl, readOnly: !_isEditing, isPassword: true),
                      
                      if (_isEditing) ...[
                        const SizedBox(height: 40),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  side: const BorderSide(color: AppTheme.lightBrown),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _isEditing = false;
                                    _payosClientIdCtrl.text = user['PayosClientId'] ?? '';
                                    _payosApiKeyCtrl.text = user['PayosApiKey'] ?? '';
                                    _payosChecksumKeyCtrl.text = user['PayosChecksumKey'] ?? '';
                                  });
                                },
                                child: const Text('HỦY', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.greenHighlight,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                onPressed: auth.isLoading ? null : _handleSave,
                                child: auth.isLoading 
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text('LƯU THAY ĐỔI', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
