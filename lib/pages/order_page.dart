import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/menu_model.dart';
import 'menu_page.dart';
import 'login_page.dart';
import 'dart:convert';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  static List<Menu> pesanan = [];
  static List<Map<String, dynamic>> history = [];

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  int selectedMeja = 1;
  final TextEditingController catatanController = TextEditingController();
  final TextEditingController namaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  /* =======================
     SERIALIZE MENU
  ======================= */
  Map<String, dynamic> menuToMap(Menu m) => {
        'nama': m.nama,
        'harga': m.harga,
        'qty': m.qty,
      };

  Menu mapToMenu(Map<String, dynamic> map) => Menu(
        nama: map['nama'],
        harga: map['harga'],
        qty: map['qty'],
      );

  /* =======================
     SAVE & LOAD HISTORY
  ======================= */
  Future<void> saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final data = OrderPage.history.map((h) {
      return {
        'meja': h['meja'],
        'nama': h['nama'],
        'catatan': h['catatan'],
        'pesanan':
            (h['pesanan'] as List<Menu>).map(menuToMap).toList(),
      };
    }).toList();

    await prefs.setString('history', jsonEncode(data));
  }

  Future<void> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('history');
    if (jsonString == null) return;

    final List decoded = jsonDecode(jsonString);
    setState(() {
      OrderPage.history = decoded.map((h) {
        return {
          'meja': h['meja'],
          'nama': h['nama'],
          'catatan': h['catatan'],
          'pesanan':
              (h['pesanan'] as List).map((m) => mapToMenu(m)).toList(),
        };
      }).toList();
    });
  }

  /* =======================
     TOTAL PESANAN AKTIF
  ======================= */
  int get totalPesananAktif => OrderPage.pesanan.fold(
        0,
        (sum, item) => sum + item.harga * item.qty,
      );

  /* =======================
     CHECKOUT
  ======================= */
  Future<void> checkout() async {
    if (OrderPage.pesanan.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Belum ada pesanan")));
      return;
    }

    if (namaController.text.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Nama wajib diisi")));
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Konfirmasi Checkout"),
        content: const Text("Yakin ingin checkout?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Ya")),
        ],
      ),
    );

    if (confirm != true) return;

    for (var item in OrderPage.pesanan) {
      final menu = MenuPage.gridMenu.firstWhere(
        (m) => m.nama == item.nama,
        orElse: () => MenuPage.dropdownMenu.firstWhere((m) => m.nama == item.nama),
      );
      if (item.qty > menu.stok) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Stok ${menu.nama} tidak cukup")));
        return;
      }
    }

    for (var item in OrderPage.pesanan) {
      final menu = MenuPage.gridMenu.firstWhere(
        (m) => m.nama == item.nama,
        orElse: () => MenuPage.dropdownMenu.firstWhere((m) => m.nama == item.nama),
      );
      menu.stok -= item.qty;
    }

    OrderPage.history.add({
      'meja': selectedMeja,
      'nama': namaController.text,
      'catatan': catatanController.text,
      'pesanan': List<Menu>.from(OrderPage.pesanan),
    });

    await saveHistory();

    setState(() {
      OrderPage.pesanan.clear();
      namaController.clear();
      catatanController.clear();
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Checkout berhasil")));
  }

  /* =======================
     EDIT PESANAN
  ======================= */
  void editPesanan(Menu item) {
    int qty = item.qty;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Edit ${item.nama}"),
        content: StatefulBuilder(
          builder: (_, setState) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(icon: const Icon(Icons.remove), onPressed: qty > 1 ? () => setState(() => qty--) : null),
              Text("$qty", style: const TextStyle(fontSize: 18)),
              IconButton(icon: const Icon(Icons.add), onPressed: () => setState(() => qty++)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () {
              setState(() => item.qty = qty);
              Navigator.pop(context);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  /* =======================
     UI
  ======================= */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pesanan Saya"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: ListView(
          children: [
            _sectionTitle("Data Pemesan"),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    TextField(
                      controller: namaController,
                      decoration: const InputDecoration(
                        labelText: "Nama",
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.table_restaurant, color: Colors.brown),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButton<int>(
                            value: selectedMeja,
                            isExpanded: true,
                            items: List.generate(
                              20,
                              (i) => DropdownMenuItem(
                                value: i + 1,
                                child: Text("Meja ${i + 1}"),
                              ),
                            ),
                            onChanged: (v) => setState(() => selectedMeja = v!),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: catatanController,
                      decoration: const InputDecoration(
                        labelText: "Catatan",
                        prefixIcon: Icon(Icons.note),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),
            _sectionTitle("🍽️ Pesanan Aktif"),

            if (OrderPage.pesanan.isEmpty)
              const Text("Belum ada pesanan"),

            ...OrderPage.pesanan.map((item) => Card(
                  elevation: 3,
                  child: ListTile(
                    leading: const Icon(Icons.fastfood, color: Colors.brown),
                    title: Text(item.nama, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("Qty: ${item.qty}  •  Rp ${item.harga}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(icon: const Icon(Icons.edit), onPressed: () => editPesanan(item)),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => setState(() => OrderPage.pesanan.remove(item)),
                        ),
                      ],
                    ),
                  ),
                )),

            if (OrderPage.pesanan.isNotEmpty)
              Card(
                color: Colors.brown.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total Bayar", style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        "Rp $totalPesananAktif",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.brown,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.shopping_cart_checkout),
              label: const Text("Checkout"),
              onPressed: checkout,
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            ),

            const SizedBox(height: 20),
            _sectionTitle("📜 History Pesanan"),

            if (OrderPage.history.isEmpty)
              const Text("Belum ada history pesanan"),

            ...OrderPage.history.map((h) {
              final pesananList = h['pesanan'] as List<Menu>;
              final total = pesananList.fold(0, (sum, i) => sum + i.harga * i.qty);

              return Card(
                child: ExpansionTile(
                  title: Text("Meja ${h['meja']} • ${h['nama']}"),
                  children: [
                    if ((h['catatan'] as String).isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text("Catatan: ${h['catatan']}"),
                      ),
                    ...pesananList.map((i) => ListTile(
                          title: Text(i.nama),
                          trailing: Text("x${i.qty} • Rp ${i.harga * i.qty}"),
                        )),
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          "Total: Rp $total",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}
