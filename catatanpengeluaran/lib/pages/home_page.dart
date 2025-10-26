import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';
import '../hive_boxes.dart';
import 'add_expense_page.dart';
import 'expense_list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  String? selectedCategory;
  String? selectedPeriod;

  bool _snackShown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_snackShown) return;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args == 'added' || args == 'updated') {
      _snackShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              args == 'added'
                  ? 'Expense added successfully'
                  : 'Expense updated successfully',
            ),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.only(bottom: 70, left: 16, right: 16),
            duration: const Duration(seconds: 2),
          ),
        );
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    if (index == 1) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ExpenseListPage()),
      );
    }
  }

  String formatRupiah(double number) {
    String numStr = number.toStringAsFixed(0);
    String result = '';
    int count = 0;

    for (int i = numStr.length - 1; i >= 0; i--) {
      result = numStr[i] + result;
      count++;
      if (count == 3 && i != 0) {
        result = '.$result';
        count = 0;
      }
    }
    return "Rp $result";
  }

  @override
  Widget build(BuildContext context) {
    final box = HiveBoxes.getExpenses(); //Mengambil box Hive untuk Expense

    return Scaffold(
      backgroundColor: Colors.white,
      extendBody: true,
      resizeToAvoidBottomInset: false,

      appBar: AppBar(
        backgroundColor: const Color(0xFF345B63),
        title: const Text(
          'Expense Tracker',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: box.listenable(),
          builder: (context, Box<Expense> expensesBox, _) {
            final allExpenses = expensesBox.values.toList();

            // Filter berdasarkan kategori & periode
            List<Expense> filteredExpenses = allExpenses;
            if (selectedCategory != null && selectedCategory != 'All') {
              filteredExpenses = filteredExpenses
                  .where((e) => e.category == selectedCategory)
                  .toList();
            }

            if (selectedPeriod != null && selectedPeriod != 'All') {
              final now = DateTime.now();
              filteredExpenses = filteredExpenses.where((e) {
                final date = e.date;
                if (selectedPeriod == 'Today') {
                  return date.year == now.year &&
                      date.month == now.month &&
                      date.day == now.day;
                } else if (selectedPeriod == 'Weekly') {
                  final startOfWeek =
                  now.subtract(Duration(days: now.weekday - 1));
                  final endOfWeek =
                  startOfWeek.add(const Duration(days: 6, hours: 23, minutes: 59));
                  return date.isAfter(startOfWeek) && date.isBefore(endOfWeek);
                } else if (selectedPeriod == 'Monthly') {
                  return date.year == now.year && date.month == now.month;
                }
                return true;
              }).toList();
            }

            //Urutkan dari tanggal terbaru ke terlama
            filteredExpenses.sort((a, b) {
              final da = a.date;
              final db = b.date;
              return db.compareTo(da);
            });

            //Hitung total pengeluaran yang difilter
            double total =
            filteredExpenses.fold(0, (sum, item) => sum + (item.amount));

            //Kelompokkan data berdasarkan tanggal transaksi
            Map<String, List<Expense>> groupedExpenses = {};
            final now = DateTime.now();
            for (var exp in filteredExpenses) {
              final date = exp.date;
              String label;
              if (date.year == now.year &&
                  date.month == now.month &&
                  date.day == now.day) {
                label = "Today";
              } else {
                const months = [
                  "Jan", "Feb", "Mar", "Apr", "May", "Jun",
                  "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
                ];
                label = "${date.day}${months[date.month - 1]}";
              }
              groupedExpenses.putIfAbsent(label, () => []).add(exp);
            }

            //Tampilkan total dan daftar transaksi
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Balance',
                      style:
                      TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 5),
                  Text(
                    formatRupiah(total),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF345B63),
                    ),
                  ),
                  const SizedBox(height: 15),

                  //Filter dropdown
                  Row(
                    children: [
                      Expanded(child: _buildCategoryDropdown()),
                      const SizedBox(width: 10),
                      Expanded(child: _buildPeriodDropdown()),
                    ],
                  ),
                  const SizedBox(height: 20),

                  //Daftar transaksi
                  Expanded(
                    child: groupedExpenses.isEmpty
                        ? const Center(
                      child: Text(
                        'No expenses found for this filter.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                        : ListView.builder(
                      itemCount: groupedExpenses.keys.length,
                      itemBuilder: (context, index) {
                        final dateKey =
                        groupedExpenses.keys.elementAt(index);
                        final expenses = groupedExpenses[dateKey]!;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dateKey,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            ...expenses.map((exp) => Column(
                              children: [
                                ListTile(
                                  contentPadding:
                                  const EdgeInsets.symmetric(
                                      vertical: 8, horizontal: 0),
                                  leading: CircleAvatar(
                                    radius: 22,
                                    backgroundColor:
                                    Colors.grey.shade200,
                                    child: Icon(
                                      _getIconForCategory(
                                          exp.category ?? 'Other'),
                                      color: Colors.black87,
                                    ),
                                  ),
                                  title: Text(
                                    exp.category ?? 'Other',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Text(exp.title ?? ''),
                                  trailing: Text(
                                    formatRupiah(exp.amount ?? 0),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                                const Divider(height: 1),
                              ],
                            )),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),

      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: Colors.grey.shade200,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _bottomNavItem(Icons.home, 'Home', 0),
              const SizedBox(width: 40),
              _bottomNavItem(Icons.list, 'Expense List', 1),
            ],
          ),
        ),
      ),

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

  Widget _bottomNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => _onItemTapped(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isSelected ? Colors.black : Colors.grey.shade700),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isSelected ? Colors.black : Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  ///Dropdown filter kategori
  Widget _buildCategoryDropdown() {
    final categories = [
      'All',
      'Food & Drink',
      'Transportation',
      'Shopping',
      'Health',
      'Bill & Utility',
      'Entertainment',
      'Other',
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      height: 36,
      decoration: BoxDecoration(
        color: const Color(0xFF345B63),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedCategory,
          hint: const Text('Category', style: TextStyle(color: Colors.white)),
          dropdownColor: const Color(0xFF345B63),
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
          items: categories
              .map((c) => DropdownMenuItem(
            value: c,
            child: Text(c, style: const TextStyle(color: Colors.white)),
          ))
              .toList(),
          onChanged: (value) => setState(() => selectedCategory = value!),
        ),
      ),
    );
  }

  ///Dropdown filter periode waktu
  Widget _buildPeriodDropdown() {
    final periods = ['All', 'Today', 'Weekly', 'Monthly'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      height: 36,
      decoration: BoxDecoration(
        color: const Color(0xFF345B63),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedPeriod,
          hint: const Text('Period', style: TextStyle(color: Colors.white)),
          dropdownColor: const Color(0xFF345B63),
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
          items: periods
              .map((p) => DropdownMenuItem(
            value: p,
            child: Text(p, style: const TextStyle(color: Colors.white)),
          ))
              .toList(),
          onChanged: (value) => setState(() => selectedPeriod = value!),
        ),
      ),
    );
  }

  IconData _getIconForCategory(String category) {
    switch (category) {
      case 'Food & Drink':
        return Icons.restaurant_menu;
      case 'Transportation':
        return Icons.directions_car;
      case 'Shopping':
        return Icons.shopping_bag;
      case 'Health':
        return Icons.health_and_safety;
      case 'Bill & Utility':
        return Icons.receipt_long;
      case 'Entertainment':
        return Icons.movie;
      default:
        return Icons.category;
    }
  }
}