import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/app_theme.dart';
import 'screen/auth/login.dart';
import 'screen/users/user_main_screen.dart';
import 'screen/admin/admin_main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');
  final role = prefs.getString('role');

  Widget startScreen = const LoginScreen();
  if (token != null && token.isNotEmpty) {
    startScreen = role == 'admin'
        ? const AdminMainScreen()
        : const UserMainScreen();
  }

  runApp(MyApp(startScreen: startScreen));
}

class MyApp extends StatelessWidget {
  final Widget startScreen;
  const MyApp({super.key, required this.startScreen});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GitarMart',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: startScreen,
    );
  }
}
