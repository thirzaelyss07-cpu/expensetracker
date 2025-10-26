import 'package:hive/hive.dart';
import 'models/expense.dart';

// Kelas untuk mengelola akses ke box Hive
class HiveBoxes {
  // Fungsi statis untuk membuka yang menyimpan objek bertipe Expense
  static Box<Expense> getExpenses() => Hive.box<Expense>('expensesBox');
}
