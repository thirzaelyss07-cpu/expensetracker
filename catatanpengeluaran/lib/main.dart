import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/expense.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  //Inisialisasi Hive agar bisa digunakan di Flutter
  await Hive.initFlutter();

  //Registrasi adapter untuk model Expense
  Hive.registerAdapter(ExpenseAdapter());

  //Membuka atau membuat box bernama 'expensesBox' untuk menyimpan data Expense
  await Hive.openBox<Expense>('expensesBox');

  //Menjalankan aplikasi utama
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',

      debugShowCheckedModeBanner: false,

      theme: ThemeData(primarySwatch: Colors.indigo),

      home: const HomePage(),
    );
  }
}