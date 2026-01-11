import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'menu_page.dart';
import 'order_page.dart';
import 'login_page.dart';
import '../models/menu_model.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Helper untuk menemukan menu
  Menu? findMenu(String nama) {
    try {
      return MenuPage.gridMenu.firstWhere((m) => m.nama == nama);
    } catch (_) {
      try {
        return MenuPage.dropdownMenu.firstWhere((m) => m.nama == nama);
      } catch (_) {
        return null;
      }
    }
  }

  /* =======================
     HUBUNGI CAFE
  ======================= */

  Future<void> openWhatsApp() async {
    final uri = Uri.parse(
      "https://wa.me/6281290249319?text=Halo%20RINFO%20Cafe,%20saya%20ingin%20bertanya",
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> callCafe() async {
    final uri = Uri.parse("tel:+6281290249319");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> sendEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'carendraaldi@gmail.com',
      query:
          'subject=Pertanyaan RINFO Cafe&body=Halo RINFO Cafe, saya ingin bertanya.',
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> openMaps() async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=-7.003932697186731,110.26564424325214',
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = LoginPage.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text("RINFO CAFE"),
        backgroundColor: Colors.brown,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Yakin ingin logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown,
                      ),
                      onPressed: () {
                        LoginPage.isAdmin = false;
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                          (route) => false,
                        );
                      },
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFE0B2), Color(0xFFFFF3E0)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ===== HEADER ICON =====
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.brown.shade100,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.brown.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.local_cafe,
                  size: 70,
                  color: Colors.brown,
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                "RINFO CAFE",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown,
                ),
              ),
              const Text(
                "RENDRA INFO CAFE",
                style: TextStyle(color: Colors.brown),
              ),

              const SizedBox(height: 20),

              // ===== INFO =====
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.brown.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.brown.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.brown),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Pesan makanan & minuman favoritmu dengan mudah dan cepat.",
                        style: TextStyle(color: Colors.brown),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ===== HUBUNGI CAFE =====
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: openWhatsApp,
                      icon: const Icon(Icons.chat),
                      label: const Text("WhatsApp"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: callCafe,
                      icon: const Icon(Icons.call),
                      label: const Text("Telepon"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.brown,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: sendEmail,
                      icon: const Icon(Icons.email),
                      label: const Text("Email"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueGrey,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: openMaps,
                      icon: const Icon(Icons.location_on),
                      label: const Text("Lokasi"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // ===== MENU =====
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.brown,
                    child: Icon(Icons.menu_book, color: Colors.white),
                  ),
                  title: const Text("Menu Makanan & Minuman"),
                  subtitle: const Text("Lihat semua menu"),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MenuPage()),
                    ).then((_) => setState(() {}));
                  },
                ),
              ),

              const SizedBox(height: 12),

              // ===== ORDER =====
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Colors.brown,
                    child: Icon(Icons.shopping_cart, color: Colors.white),
                  ),
                  title: const Text("Pesanan Saya"),
                  subtitle: const Text("Lihat dan selesaikan pesanan"),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const OrderPage()),
                    ).then((_) => setState(() {}));
                  },
                ),
              ),

              const Spacer(),

              const Text(
                "☕ Terima kasih telah berkunjung",
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.brown,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
