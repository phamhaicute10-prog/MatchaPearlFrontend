import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/app_theme.dart';
import '../../../core/utils/responsive.dart';
import '../logic/auth_provider.dart';
import '../../home/presentation/main_screen.dart';
import 'register_screen.dart';
import 'forgot_password_dialog.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  void _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập email và mật khẩu')),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final success = await auth.login(email, password);

    if (success && mounted) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainScreen()));
    } else if (auth.errorMessage != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage!), backgroundColor: AppTheme.errorRed),
      );
    }
  }

  Widget _buildLeftPanel(bool isMobile) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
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
                child: Image.asset('assets/images/logo.png', width: 80, height: 80), // Logo app
              ),
              const SizedBox(height: 16),
              const Text('Matcha Pearl', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
              const SizedBox(height: 8),
              const Text('Hương vị thiên nhiên, Tích điểm liền tay!', style: TextStyle(color: Colors.white70, fontSize: 16), textAlign: TextAlign.center),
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
          Text('Xin chào!', style: TextStyle(fontSize: isMobile ? 28 : 36, fontWeight: FontWeight.w900, color: AppTheme.darkText)),
          const SizedBox(height: 8),
          const Text('Đăng nhập để nhận ưu đãi và mua sắm ngay.', style: TextStyle(color: AppTheme.lightText)),
          SizedBox(height: isMobile ? 32 : 48),
          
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
          const SizedBox(height: 24),
          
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
              hintText: 'Nhập mật khẩu',
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => const ForgotPasswordDialog(),
                );
              },
              child: const Text('Quên mật khẩu?', style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 24),
          
          SizedBox(
            width: double.infinity,
            height: 50,
            child: Consumer<AuthProvider>(
              builder: (context, auth, child) {
                return ElevatedButton(
                  onPressed: auth.isLoading ? null : _handleLogin,
                  child: auth.isLoading 
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Đăng nhập', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                );
              }
            ),
          ),
          const SizedBox(height: 16),
          
          Center(
            child: GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
              },
              child: const Text.rich(
                TextSpan(
                  text: 'Chưa có tài khoản? ',
                  style: TextStyle(color: AppTheme.lightText),
                  children: [
                    TextSpan(
                      text: 'Đăng ký ngay',
                      style: TextStyle(color: AppTheme.primaryGreen, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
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
                  child: _buildLeftPanel(true)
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
              constraints: const BoxConstraints(maxWidth: 900, maxHeight: 600),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 10))],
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
      ),
    );
  }
}
