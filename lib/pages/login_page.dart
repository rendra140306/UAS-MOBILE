import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  static bool isAdmin = false; // penanda admin

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ensureAdminAccount();
  }

  // =========================
  // PASTIKAN AKUN ADMIN ADA
  // =========================
  Future<void> _ensureAdminAccount() async {
    final prefs = await SharedPreferences.getInstance();
    final storedUsers = prefs.getStringList('users') ?? [];

    if (!storedUsers.any((u) => u.split(':')[0] == 'admin')) {
      storedUsers.add('admin:admin123'); // password admin >= 8 karakter
      await prefs.setStringList('users', storedUsers);
    }
  }

  // =========================
  // LOGIN
  // =========================
  Future<void> _login() async {
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    // ===== VALIDASI =====
    if (username.isEmpty) {
      _showMessage('Username wajib diisi');
      return;
    }

    if (password.isEmpty) {
      _showMessage('Password wajib diisi');
      return;
    }

    if (password.length < 8) {
      _showMessage('Password minimal 8 karakter');
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final storedUsers = prefs.getStringList('users') ?? [];

    final match = storedUsers.firstWhere(
      (u) => u.split(':')[0] == username && u.split(':')[1] == password,
      orElse: () => '',
    );

    if (match.isNotEmpty) {
      // set admin flag
      LoginPage.isAdmin = username == 'admin';

      await prefs.setString('username', username);
      await prefs.setBool('isAdmin', LoginPage.isAdmin);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } else {
      _showMessage('Username atau Password salah');
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.brown,
      ),
    );
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFE0B2), Color(0xFFFFF3E0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.brown.shade100,
                  ),
                  child: const Icon(
                    Icons.local_cafe,
                    size: 70,
                    color: Colors.brown,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  "RINFO CAFE",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
                const SizedBox(height: 30),
                Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextField(
                          controller: usernameController,
                          decoration: const InputDecoration(
                            labelText: 'Username',
                            prefixIcon: Icon(Icons.person),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 15),
                        TextField(
                          controller: passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            helperText:
                                'Minimal 8 karakter (huruf / angka)',
                            prefixIcon: Icon(Icons.lock),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 25),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.brown,
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: _login,
                            child: const Text('Masuk'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side:
                                  const BorderSide(color: Colors.brown),
                              padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const RegisterPage(),
                                ),
                              );
                            },
                            child: const Text(
                              'Buat Akun',
                              style:
                                  TextStyle(color: Colors.brown),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "☕ Silakan login atau buat akun jika belum punya",
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: Colors.brown,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
