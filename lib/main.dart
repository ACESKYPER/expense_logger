import 'package:flutter/material.dart';
import 'pages/home_page.dart';

void main() {
  runApp(const SimpleExpenseLogger());
}

class SimpleExpenseLogger extends StatelessWidget {
  const SimpleExpenseLogger({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Simple Expense Logger',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const HomePage(),
    );
  }
}
