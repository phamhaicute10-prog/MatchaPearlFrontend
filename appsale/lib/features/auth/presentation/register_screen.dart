import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/validators.dart';
import '../logic/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  void _handleRegister() async {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || phone.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng điền đầy đủ thông tin')),
      );
      return;
    }

    final passwordError = AppValidators.validatePassword(password);
    if (passwordError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(passwordError), backgroundColor: AppTheme.errorRed),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final success = await auth.register(name, phone, email, password);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đăng ký thành công! Vui lòng đăng nhập.'), backgroundColor: AppTheme.primaryGreen),
      );
      Navigator.pop(context); // Quay lại trang Login
    } else if (auth.errorMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage!), backgroundColor: AppTheme.errorRed),
      );
    }
  }

  Widget _buildLeftPanel(bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen,
        borderRadius: isMobile 
            ? const BorderRadius.only(bottomLeft: Radius.circular(32), bottomRight: Radius.circular(32))
            : const BorderRadius.only(topLeft: Radius.circular(24), bottomLeft: Radius.circular(24)),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset('assets/images/logo.png', width: 80, height: 80),
              ),
              const SizedBox(height: 16),
              const Text('Tham gia cùng Matcha Pearl', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              const Text('Tích điểm mỗi ngày, đổi hàng ngàn quà tặng hấp dẫn!', style: TextStyle(color: Colors.white70, fontSize: 14), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRightPanel(bool isMobile) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 24 : 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
              ),
              Text('Đăng ký', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.w900, color: AppTheme.darkText)),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Tạo tài khoản thành viên để tận hưởng ưu đãi.', style: TextStyle(color: AppTheme.lightText)),
          SizedBox(height: isMobile ? 24 : 32),
          
          const Text('Họ và Tên', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkText)),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.person_outline, color: AppTheme.lightGreen),
              hintText: 'VD: Nguyễn Văn A',
            ),
          ),
          const SizedBox(height: 16),

          const Text('Số điện thoại', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkText)),
          const SizedBox(height: 8),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.phone_outlined, color: AppTheme.lightGreen),
              hintText: 'Nhập số điện thoại',
            ),
          ),
          const SizedBox(height: 16),
          
          const Text('Email', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkText)),
          const SizedBox(height: 8),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.email_outlined, color: AppTheme.lightGreen),
              hintText: 'Nhập email của bạn',
            ),
          ),
          const SizedBox(height: 16),

          const Text('Mật khẩu', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkText)),
          const SizedBox(height: 8),
          TextField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.lock_outline, color: AppTheme.lightGreen),
              suffixIcon: IconButton(
                icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: Colors.grey),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
              hintText: 'Tạo mật khẩu',
            ),
          ),
          const SizedBox(height: 32),
          
          SizedBox(
            width: double.infinity,
            height: 50,
            child: Consumer<AuthProvider>(
              builder: (context, auth, child) {
                return ElevatedButton(
                  onPressed: auth.isLoading ? null : _handleRegister,
                  child: auth.isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Tạo tài khoản', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                );
              }
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.creamBackground,
      body: Responsive(
        mobile: SingleChildScrollView(
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: SizedBox(
                  width: double.infinity,
                  child: _buildLeftPanel(true),
                )
              ),
              SafeArea(
                top: false,
                child: _buildRightPanel(true),
              ),
            ],
          ),
        ),
        tablet: SafeArea(
          child: Center(
            child: Container(
              margin: const EdgeInsets.all(32),
              constraints: const BoxConstraints(maxWidth: 900, maxHeight: 650),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 10))],
              ),
              child: Row(
                children: [
                  Expanded(flex: 2, child: _buildLeftPanel(false)),
                  Expanded(flex: 3, child: _buildRightPanel(false)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
