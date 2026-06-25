import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/app_theme.dart';
import '../../../core/api_config.dart';
import '../../../core/utils/responsive.dart';
import '../logic/auth_provider.dart';

import 'forgot_password_dialog.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  void _handleLogin() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên đăng nhập và mật khẩu')),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final success = await auth.login(username, password);
    
    if (!success && auth.errorMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage!), backgroundColor: Colors.red),
      );
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Widget _buildLeftPanel(bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF104A26),
        borderRadius: isMobile 
            ? const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24))
            : const BorderRadius.only(topLeft: Radius.circular(24), bottomLeft: Radius.circular(24)),
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: -50,
            right: -50,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(isMobile ? 24 : 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: isMobile ? MainAxisAlignment.center : MainAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset('assets/images/logo.png', width: 36, height: 36, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 12),
                    const Text('Matcha Pearl POS', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
                  ],
                ),
                SizedBox(height: isMobile ? 16 : 40),
                Text(
                  'Kiến tạo trải nghiệm\nvận hành tối ưu.',
                  style: TextStyle(color: Colors.white, fontSize: isMobile ? 24 : 32, fontWeight: FontWeight.w900, height: 1.2),
                ),
                if (!isMobile) const Spacer(),
                if (!isMobile) Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC7D3C1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '"Hệ thống POS thông minh giúp chúng tôi giảm 30% thời gian chờ đợi của khách hàng tại quầy."',
                        style: TextStyle(fontStyle: FontStyle.italic, color: Color(0xFF104A26)),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.white,
                            child: Text('CH', style: TextStyle(color: Colors.brown[300], fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Cửa hàng Pearl Quận 1', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF104A26))),
                              Text('Quản lý ca sáng', style: TextStyle(fontSize: 10, color: Color(0xFF104A26))),
                            ],
                          )
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildRightPanel(bool isMobile) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 24 : 32),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Đăng nhập hệ thống POS', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.w900, color: Colors.black87)),
          const SizedBox(height: 8),
          const Text('Chào mừng bạn quay trở lại. Vui lòng nhập thông tin để tiếp tục làm việc.', style: TextStyle(color: Colors.black54)),
          SizedBox(height: isMobile ? 24 : 32),
          
          const Text('Tên đăng nhập', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 8),
          TextField(
            controller: _usernameController,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.person_outline, color: Colors.black54),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Mật khẩu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => const ForgotPasswordDialog(),
                  );
                },
                child: const Text('Quên mật khẩu?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.greenHighlight)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.lock_outline, color: Colors.black54),
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: Colors.black54),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
          ),
          const SizedBox(height: 32),
          
          SizedBox(
            width: double.infinity,
            height: 50,
            child: Consumer<AuthProvider>(
              builder: (context, auth, child) {
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2A8B3C),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: auth.isLoading ? null : _handleLogin,
                  child: auth.isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Đăng nhập', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                        ],
                      ),
                );
              }
            ),
          ),
          SizedBox(height: isMobile ? 16 : 48),
          
          if (!isMobile) const Divider(),
          if (!isMobile) const SizedBox(height: 16),
          Center(
            child: Column(
              children: [
                if (!isMobile) Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.support_agent, size: 16, color: Colors.brown[300]),
                    const SizedBox(width: 4),
                    Text('Hỗ trợ kỹ thuật', style: TextStyle(color: Colors.brown[300], fontWeight: FontWeight.bold)),
                  ],
                ),
                if (!isMobile) const SizedBox(height: 8),
                const Text(
                  '© 2026 Matcha Pearl POS.\nTối ưu cho Tablet',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: Colors.black38),
                ),
              ],
            ),
          )
        ],
      ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F0E4), // Light beige background
      body: Stack(
        children: [
          Center(
            child: Responsive(
              mobile: SingleChildScrollView(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))
                    ]
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 200,
                        width: double.infinity,
                        child: _buildLeftPanel(true),
                      ),
                      _buildRightPanel(true),
                    ],
                  ),
                ),
              ),
              tablet: Container(
                margin: const EdgeInsets.all(24),
                constraints: const BoxConstraints(maxWidth: 1000, maxHeight: 720),
                width: MediaQuery.of(context).size.width * 0.85,
                height: MediaQuery.of(context).size.height * 0.85,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 10))
                  ]
                ),
                child: Row(
                  children: [
                    Expanded(flex: 1, child: _buildLeftPanel(false)),
                    Expanded(flex: 1, child: _buildRightPanel(false)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
