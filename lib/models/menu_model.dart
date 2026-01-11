import 'package:hive/hive.dart';

part 'menu_model.g.dart';

@HiveType(typeId: 0)
class Menu {
  @HiveField(0)
  String nama;

  @HiveField(1)
  int harga;

  @HiveField(2)
  int stok;

  @HiveField(3)
  int qty;

  @HiveField(4)
  String? gambar; // nullable (AMAN)

  Menu({
    required this.nama,
    required this.harga,
    this.stok = 0,
    this.qty = 0,
    this.gambar,
  });
}
