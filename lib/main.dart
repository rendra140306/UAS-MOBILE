import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final savedUsername = prefs.getString('username');
  runApp(WarungApp(savedUsername: savedUsername));
}

class WarungApp extends StatelessWidget {
  final String? savedUsername;
  const WarungApp({super.key, this.savedUsername});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RINFO',
      theme: ThemeData(
        primaryColor: Colors.brown,
        scaffoldBackgroundColor: const Color(0xFFFFF3E0),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.brown,
          foregroundColor: Colors.white,
        ),
      ),
      home: savedUsername != null ? const HomePage() : LoginPage(),
    );
  }
}
