import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'features/auth/logic/auth_provider.dart';
import 'features/menu/logic/menu_provider.dart';
import 'features/cart/logic/cart_provider.dart';
import 'features/rewards/logic/reward_provider.dart';
import 'features/history/logic/history_provider.dart';
import 'features/auth/presentation/login_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MenuProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => RewardProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ],
      child: const AppSale(),
    ),
  );
}

class AppSale extends StatelessWidget {
  const AppSale({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Matcha Pearl - AppSale',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}
