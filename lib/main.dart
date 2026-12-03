
import 'package:flutter/material.dart';

import 'theme/app_theme.dart';

import 'screens/splash_screen.dart';
import 'screens/login_page.dart';
import 'screens/register_page.dart';

import 'screens/customer/customer_dashboard_screen.dart';
import 'screens/customer/cart_screen.dart';
import 'screens/customer/order_screen.dart';

import 'screens/admin/admin_home_screen.dart';

void main() {
  runApp(const OldrollApp());
}

class OldrollApp extends StatelessWidget {
  const OldrollApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Oldroll',
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const CustomerDashboardScreen(),
        '/admin': (context) => const AdminHomeScreen(),
        '/cart': (context) => const CartScreen(),
        '/orders': (context) => const OrderScreen(),
      },
    );
  }
}
