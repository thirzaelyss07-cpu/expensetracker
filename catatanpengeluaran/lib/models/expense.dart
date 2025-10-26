import 'package:hive/hive.dart'; //Import library Hive untuk penyimpanan lokal berbasis key-value

part 'expense.g.dart'; // agar class `Expense` bisa disimpan di database Hive

/// Class model data `Expense` yang akan disimpan di Hive.

@HiveType(typeId: 0) // Set ID unik untuk tipe ini di Hive (tidak boleh sama dengan model lain)
class Expense extends HiveObject {
  /// Judul atau nama pengeluaran
  @HiveField(0)
  String title;

  /// Kategori pengeluaran
  @HiveField(1)
  String category;

  /// Jumlah nominal pengeluaran
  @HiveField(2)
  double amount;

  /// Tanggal pengeluaran
  @HiveField(3)
  DateTime date;

  /// Catatan tambahan yang bersifat opsional
  @HiveField(4)
  String? note;

  /// Menyimpan struk atau foto barang yang dibeli.
  @HiveField(5)
  String? imagePath;

  /// Konstruktor utama untuk objek `Expense`
  Expense({
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.note,
    this.imagePath,
  });
}
