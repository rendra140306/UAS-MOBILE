import 'package:flutter/material.dart';
import '../models/menu_model.dart';
import 'order_page.dart';
import 'login_page.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  // ===== Menu yang tampil di GRID (ada gambar) =====
  static List<Menu> gridMenu = [
    Menu(nama: "Nasi Goreng", harga: 15000, gambar: "images/nasgor.jpg", stok: 10),
    Menu(nama: "Kwetiaw Goreng", harga: 12000, gambar: "images/kwetiawgor.jpg", stok: 8),
    Menu(nama: "Kwetiaw Kuah", harga: 18000, gambar: "images/kwetiawku.jpg", stok: 7),
    Menu(nama: "Es Teh", harga: 5000, gambar: "images/esteh.jpg", stok: 15),
    Menu(nama: "Es Jeruk", harga: 7000, gambar: "images/esjeruk.jpg", stok: 12),
    Menu(nama: "Kopi Hitam", harga: 8000, gambar: "images/kopi hitam.jpg", stok: 10),
    Menu(nama: "Capucino", harga: 10000, gambar: "images/capucino.jpg", stok: 9),
  ];

  // ===== Menu tambahan untuk dropdown (tanpa gambar) =====
  static List<Menu> dropdownMenu = [
    // Makanan
    Menu(nama: "Ayam Bakar", harga: 25000, stok: 5, gambar: ""),
    Menu(nama: "Burger", harga: 20000, stok: 6, gambar: ""),
    Menu(nama: "Pizza", harga: 50000, stok: 4, gambar: ""),
    // Minuman
    Menu(nama: "Milkshake Coklat", harga: 15000, stok: 8, gambar: ""),
    Menu(nama: "Jus Jeruk", harga: 12000, stok: 10, gambar: ""),
    // Dessert
    Menu(nama: "Pisang Goreng", harga: 8000, stok: 6, gambar: ""),
    Menu(nama: "Donat", harga: 5000, stok: 10, gambar: ""),
    Menu(nama: "Ice Cream", harga: 12000, stok: 5, gambar: ""),
    Menu(nama: "Cake Coklat", harga: 20000, stok: 4, gambar: ""),
  ];

  // ===== Dialog pilih jumlah / stok =====
  void dialogJumlah(BuildContext context, Menu menu, {bool isAdmin = false}) {
    int qty = 1;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(menu.nama),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Harga: Rp ${menu.harga}"),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove),
                    onPressed: qty > 1 ? () => setState(() => qty--) : null,
                  ),
                  Text(qty.toString(), style: const TextStyle(fontSize: 18)),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: qty < menu.stok ? () => setState(() => qty++) : null,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (isAdmin)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: menu.stok > 0 ? () => setState(() => menu.stok--) : null,
                    ),
                    Text(
                      "Stok: ${menu.stok}",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => setState(() => menu.stok++),
                    ),
                  ],
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Batal"),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            child: Text(isAdmin ? "Pesan / Simpan Stok" : "Tambah"),
            onPressed: menu.stok == 0 && !isAdmin
                ? null
                : () {
                    if (qty > menu.stok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Stok tidak cukup")),
                      );
                      return;
                    }
                    OrderPage.pesanan.add(
                      Menu(
                        nama: menu.nama,
                        harga: menu.harga,
                        gambar: menu.gambar,
                        qty: qty,
                        stok: menu.stok,
                      ),
                    );
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${menu.nama} ($qty) ditambahkan")),
                    );
                  },
          ),
        ],
      ),
    );
  }

  Widget dropdownItem(BuildContext context, Menu menu, {bool isAdmin = false}) {
    return ListTile(
      title: Text(menu.nama),
      subtitle: Text("Rp ${menu.harga} | Stok: ${menu.stok}"),
      trailing: IconButton(
        icon: Icon(isAdmin ? Icons.edit : Icons.add),
        onPressed: () => dialogJumlah(context, menu, isAdmin: isAdmin),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = LoginPage.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Menu Cafe"),
        backgroundColor: Colors.brown,
      ),
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          /// ===== GRID MENU =====
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: gridMenu.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.75,
            ),
            itemBuilder: (context, index) {
              final menu = gridMenu[index];
              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    Expanded(
                      child: Image.asset(
                        "assets/${menu.gambar}",
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          Text(menu.nama,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text("Rp ${menu.harga}"),
                          ElevatedButton(
                            onPressed: menu.stok == 0 && !isAdmin
                                ? null
                                : () => dialogJumlah(context, menu, isAdmin: isAdmin),
                            child: Text(isAdmin ? "Pesan / Edit Stok" : "Pesan"),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          const SizedBox(height: 20),
          const Text("📋 Menu Lainnya",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

          // ===== DROPDOWN TERPISAH =====
          ExpansionTile(
            title: const Text("🍛 Makanan"),
            children: dropdownMenu
                .where((m) => m.nama == "Ayam Bakar" || m.nama == "Burger" || m.nama == "Pizza")
                .map((m) => dropdownItem(context, m, isAdmin: isAdmin))
                .toList(),
          ),
          ExpansionTile(
            title: const Text("🍹 Minuman"),
            children: dropdownMenu
                .where((m) => m.nama == "Milkshake Coklat" || m.nama == "Jus Jeruk")
                .map((m) => dropdownItem(context, m, isAdmin: isAdmin))
                .toList(),
          ),
          ExpansionTile(
            title: const Text("🍰 Dessert"),
            children: dropdownMenu
                .where((m) =>
                    m.nama == "Pisang Goreng" ||
                    m.nama == "Donat" ||
                    m.nama == "Ice Cream" ||
                    m.nama == "Cake Coklat")
                .map((m) => dropdownItem(context, m, isAdmin: isAdmin))
                .toList(),
          ),
        ],
      ),
    );
  }
}
