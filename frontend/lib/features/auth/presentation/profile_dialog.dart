import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../core/app_theme.dart';
import '../../../core/api_config.dart';
import '../logic/auth_provider.dart';
import 'change_password_dialog.dart';

class ProfileDialog extends StatefulWidget {
  const ProfileDialog({super.key});

  @override
  State<ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<ProfileDialog> {
  final _fullNameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  bool _isEditing = false;
  bool _obscurePassword = true;
  XFile? _avatarFile;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      _fullNameCtrl.text = user['FullName'] ?? '';
      _phoneCtrl.text = user['Phone'] ?? '';
      _emailCtrl.text = user['Email'] ?? '';
    }
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _avatarFile = pickedFile;
      });
    }
  }

  void _handleSave() async {
    final auth = context.read<AuthProvider>();
    if (auth.currentUser == null) return;

    final userId = auth.currentUser!['UserID'];
    final success = await auth.updateProfile(
      userId,
      _fullNameCtrl.text,
      _phoneCtrl.text,
      _emailCtrl.text,
      auth.currentUser!['PayosClientId'] ?? '',
      auth.currentUser!['PayosApiKey'] ?? '',
      auth.currentUser!['PayosChecksumKey'] ?? '',
      _avatarFile,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cập nhật thông tin thành công!')));
      setState(() {
        _isEditing = false;
      });
    }
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller, {bool isPassword = false, bool readOnly = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: readOnly ? Colors.grey[100] : AppTheme.creamBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.withOpacity(0.3)),
          ),
          child: TextField(
            controller: controller,
            obscureText: isPassword && _obscurePassword,
            readOnly: readOnly,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: AppTheme.lightBrown),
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

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(40),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ),
              GestureDetector(
                onTap: _isEditing ? _pickImage : null,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: AppTheme.sidebarBackground,
                      backgroundImage: _avatarFile != null 
                        ? (kIsWeb ? NetworkImage(_avatarFile!.path) : FileImage(File(_avatarFile!.path))) as ImageProvider
                        : (user['Avatar'] != null ? NetworkImage('${ApiConfig.baseUrl}${user['Avatar']}') : null) as ImageProvider?,
                      child: (_avatarFile == null && user['Avatar'] == null) ? Icon(Icons.person, size: 48, color: AppTheme.greenHighlight) : null,
                    ),
                    if (_isEditing)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppTheme.greenHighlight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                user['FullName']?.isNotEmpty == true ? user['FullName'] : user['Username'],
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
              ),
              Text('Thông tin tài khoản', style: TextStyle(color: AppTheme.lightBrown)),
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

              // Username is read-only
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('TÊN TÀI KHOẢN', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(user['Username'], style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildTextField('HỌ VÀ TÊN', 'Nhập họ tên', _fullNameCtrl, readOnly: !_isEditing),
              const SizedBox(height: 16),
              _buildTextField('SỐ ĐIỆN THOẠI', 'Nhập số điện thoại', _phoneCtrl, readOnly: !_isEditing),
              const SizedBox(height: 16),
              _buildTextField('EMAIL', 'Nhập email', _emailCtrl, readOnly: !_isEditing),
              
              const SizedBox(height: 32),
              
              if (_isEditing)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(color: AppTheme.lightBrown),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          setState(() {
                            _isEditing = false;
                            _avatarFile = null;
                            // Reset values
                            _fullNameCtrl.text = user['FullName'] ?? '';
                            _phoneCtrl.text = user['Phone'] ?? '';
                            _emailCtrl.text = user['Email'] ?? '';
                          });
                        },
                        child: Text('HỦY', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.lightBrown)),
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
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => ChangePasswordDialog(userId: user['UserID']),
                          );
                        },
                        icon: const Icon(Icons.key, color: Colors.white, size: 18),
                        label: const Text('ĐỔI MẬT KHẨU', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.darkBrown,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => setState(() => _isEditing = true),
                        icon: const Icon(Icons.edit, color: Colors.white, size: 18),
                        label: const Text('CHỈNH SỬA THÔNG TIN', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
