import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';
import '../hive_boxes.dart';
import 'add_expense_page.dart';
import 'home_page.dart';
import 'expense_detail_page.dart';

/// Halaman daftar semua pengeluaran
class ExpenseListPage extends StatefulWidget {
  const ExpenseListPage({super.key});

  @override
  State<ExpenseListPage> createState() => _ExpenseListPageState();
}

class _ExpenseListPageState extends State<ExpenseListPage> {
  String searchQuery = '';

  // Format angka menjadi Rupiah manual (tanpa intl)
  String formatCurrency(double amount) {
    String s = amount.toStringAsFixed(0);
    String result = '';
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      result = s[i] + result;
      count++;
      if (count == 3 && i != 0) {
        result = '.$result';
        count = 0;
      }
    }
    return 'Rp $result';
  }

  @override
  Widget build(BuildContext context) {
    final box = HiveBoxes.getExpenses();

    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      resizeToAvoidBottomInset: false,

      appBar: AppBar(
        backgroundColor: const Color(0xFF345B63),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Expense List',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // 🔍 Kolom pencarian
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: TextField(
                  onChanged: (value) => setState(() => searchQuery = value),
                  decoration: const InputDecoration(
                    hintText: 'Search by category, amount, or description...',
                    prefixIcon: Icon(Icons.search, color: Colors.grey),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 🔁 Daftar transaksi
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: box.listenable(),
                  builder: (context, Box<Expense> expenses, _) {
                    // Filter hasil pencarian
                    final filtered = expenses.values.where((expense) {
                      final query = searchQuery.toLowerCase();
                      if (query.isEmpty) return true;

                      return expense.title.toLowerCase().contains(query) ||
                          expense.category.toLowerCase().contains(query) ||
                          expense.amount.toStringAsFixed(0).contains(query);
                    }).toList();

                    // Urutkan data terbaru dulu
                    filtered.sort((a, b) => b.date.compareTo(a.date));

                    // Jika tidak ada hasil pencarian
                    if (filtered.isEmpty) {
                      return const Center(
                        child: Text(
                          'No expenses found',
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }

                    // 🧾 Daftar semua pengeluaran
                    return ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const Divider(
                        height: 16,
                        thickness: 0.5,
                      ),
                      itemBuilder: (context, index) {
                        final expense = filtered[index];

                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ExpenseDetailPage(expense: expense),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Kolom kiri: kategori, tanggal, deskripsi
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        expense.category,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      Text(
                                        "${expense.date.day.toString().padLeft(2, '0')}/"
                                            "${expense.date.month.toString().padLeft(2, '0')}/"
                                            "${expense.date.year}",
                                        style: const TextStyle(
                                          color: Colors.black87,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        expense.title.isNotEmpty
                                            ? expense.title
                                            : 'No description',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Kolom kanan: nominal + tombol aksi
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      formatCurrency(expense.amount),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // Tombol Edit
                                        IconButton(
                                          icon: const Icon(Icons.edit,
                                              color: Colors.blueAccent,
                                              size: 20),
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => AddExpensePage(
                                                    expense: expense),
                                              ),
                                            );
                                          },
                                        ),

                                        // Tombol Delete
                                        IconButton(
                                          icon: const Icon(Icons.delete,
                                              color: Colors.redAccent,
                                              size: 20),
                                          onPressed: () async {
                                            final confirm = await showDialog(
                                              context: context,
                                              builder: (context) =>
                                                  AlertDialog(
                                                    title: const Text(
                                                        'Delete Expense'),
                                                    content: const Text(
                                                        'Are you sure you want to delete this expense?'),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                context, false),
                                                        child:
                                                        const Text('Cancel'),
                                                      ),
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                                context, true),
                                                        child: const Text(
                                                          'Delete',
                                                          style: TextStyle(
                                                              color: Colors.red),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                            );

                                            if (confirm == true) {
                                              expense.delete();
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                      'Expense deleted successfully'),
                                                  duration:
                                                  Duration(seconds: 1),
                                                  behavior: SnackBarBehavior
                                                      .floating,
                                                  margin: EdgeInsets.only(
                                                    bottom: 70,
                                                    left: 16,
                                                    right: 16,
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),

      // 🔽 Navigasi bawah (tidak fokus saat form aktif)
      bottomNavigationBar: MediaQuery.of(context).viewInsets.bottom > 0
          ? null
          : BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: Colors.grey.shade200,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _bottomNavItem(
                  Icons.home, 'Home', const HomePage(), context),
              const SizedBox(width: 40),
              _bottomNavItem(Icons.list, 'Expense List',
                  const ExpenseListPage(), context),
            ],
          ),
        ),
      ),

      // Tombol tambah pengeluaran
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFF8A65),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddExpensePage()),
          );
        },
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 28, color: Colors.black),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  /// Item navigasi bawah
  Widget _bottomNavItem(
      IconData icon, String label, Widget page, BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.black87),
          Text(label,
              style:
              const TextStyle(fontSize: 12, color: Colors.black87)),
        ],
      ),
    );
  }
}
