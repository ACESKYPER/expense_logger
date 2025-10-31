import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/expense.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

// Color palette
final _appColors = {
  'primary': const Color(0xFF1A4B8C),
  'chartPaid': const Color(0xFF00C6AE),
  'chartUnpaid': const Color(0xFFFF8A65),
  'accent': const Color(0xFFFF9F43),
  'error': const Color(0xFFFF3B30),
  'textPrimary': const Color(0xFF2D3436),
  'textSecondary': const Color(0xFF636E72),
};

enum TimeFilter { daily, weekly, monthly, yearly, all }

class _HomePageState extends State<HomePage> {
  List<Expense> _expenses = [];
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  TimeFilter _selectedTimeFilter = TimeFilter.all;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  // Load
  Future<void> _loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('expenses');
    if (data != null) {
      final decoded = jsonDecode(data) as List;
      setState(() {
        _expenses = decoded.map((e) => Expense.fromJson(e)).toList();
      });
    }
  }

  // Auto-save
  Future<void> _autoSaveExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_expenses.map((e) => e.toJson()).toList());
    await prefs.setString('expenses', encoded);
  }

  Future<void> _saveExpenses() async {
    await _autoSaveExpenses();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Row(children: const [
              Icon(Icons.check),
              SizedBox(width: 8),
              Text('Saved')
            ]),
            behavior: SnackBarBehavior.floating),
      );
    }
  }

  // New: add expense with more fields
  void _addExpense(String name, double amount,
      {bool isPaid = false, DateTime? createdAt, String? category}) {
    final expense = Expense(
        name: name,
        amount: amount,
        isPaid: isPaid,
        createdAt: createdAt ?? DateTime.now(),
        category: category);
    setState(() {
      _expenses.add(expense);
    });
    _autoSaveExpenses();
  }

  // Remove by instance to avoid mismatches with filtered indexes
  void _deleteExpense(Expense exp) {
    setState(() {
      _expenses.removeWhere((e) =>
          e.createdAt == exp.createdAt &&
          e.name == exp.name &&
          e.amount == exp.amount);
    });
    _autoSaveExpenses();
  }

  void _togglePaid(Expense exp) {
    final idx = _expenses.indexWhere((e) =>
        e.createdAt == exp.createdAt &&
        e.name == exp.name &&
        e.amount == exp.amount);
    if (idx >= 0) {
      setState(() => _expenses[idx].isPaid = !_expenses[idx].isPaid);
      _autoSaveExpenses();
    }
  }

  List<Expense> get _filteredExpenses {
    final now = DateTime.now();
    return _expenses.where((expense) {
      switch (_selectedTimeFilter) {
        case TimeFilter.daily:
          return expense.createdAt.year == now.year &&
              expense.createdAt.month == now.month &&
              expense.createdAt.day == now.day;
        case TimeFilter.weekly:
          return expense.createdAt
              .isAfter(now.subtract(const Duration(days: 7)));
        case TimeFilter.monthly:
          return expense.createdAt.year == now.year &&
              expense.createdAt.month == now.month;
        case TimeFilter.yearly:
          return expense.createdAt.year == now.year;
        case TimeFilter.all:
          return true;
      }
    }).toList();
  }

  double get totalPaid => _filteredExpenses
      .where((e) => e.isPaid)
      .fold(0.0, (s, e) => s + e.amount);
  double get totalUnpaid => _filteredExpenses
      .where((e) => !e.isPaid)
      .fold(0.0, (s, e) => s + e.amount);
  double get total => totalPaid + totalUnpaid;

  // Compute percentages (0..100)
  double get percentPaid => total <= 0 ? 0 : (totalPaid / total) * 100;
  double get percentUnpaid => total <= 0 ? 0 : (totalUnpaid / total) * 100;

  List<PieChartSectionData> _generateSections() {
    if (total <= 0) {
      return [
        PieChartSectionData(
            value: 1,
            color: Colors.grey.withOpacity(0.2),
            title: 'No Data',
            radius: 50),
      ];
    }

    final paidPercent = percentPaid;
    final unpaidPercent = percentUnpaid;

    return [
      PieChartSectionData(
        color: _appColors['chartPaid'],
        value: totalPaid,
        title: '${paidPercent.toStringAsFixed(0)}%',
        radius: 50,
        titleStyle: const TextStyle(
            fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
      ),
      PieChartSectionData(
        color: _appColors['chartUnpaid'],
        value: totalUnpaid,
        title: '${unpaidPercent.toStringAsFixed(0)}%',
        radius: 50,
        titleStyle: const TextStyle(
            fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
      ),
    ];
  }

  String get _paymentRemark {
    final p = percentPaid.round();
    if (p >= 100) return 'Fully paid — all set ✅';
    if (p >= 75) return 'Great progress — 75% paid 🎯';
    if (p >= 50) return 'Halfway there — 50% paid 👍';
    if (p >= 25) return 'Getting started — 25% paid ✨';
    return 'Keep going — less than 25% paid';
  }

  void _showAddExpenseDialog() {
    final categories = [
      'General',
      'Food',
      'Transport',
      'Bills',
      'Entertainment'
    ];
    String selectedCategory = categories[0];
    DateTime selectedDate = DateTime.now();
    bool initialPaid = false;

    _nameController.clear();
    _amountController.clear();

    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return DraggableScrollableSheet(
            initialChildSize: 0.5,
            minChildSize: 0.3,
            maxChildSize: 0.9,
            expand: false,
            builder: (context, controller) => Container(
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, -4))
                  ]),
              padding: EdgeInsets.only(
                  top: 20,
                  left: 20,
                  right: 20,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20),
              child: ListView(
                controller: controller,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 6,
                      decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(3)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Add Expense',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                        labelText: 'Name',
                        prefixIcon: const Icon(Icons.note),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12))),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                        labelText: 'Amount',
                        prefixIcon: const Icon(Icons.attach_money),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12))),
                  ),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: InputDecorator(
                        decoration: InputDecoration(
                            labelText: 'Category',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12))),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedCategory,
                            items: categories
                                .map((c) => DropdownMenuItem(
                                      value: c,
                                      child: Text(c),
                                    ))
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                setState(() => selectedCategory = v);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now());
                          if (picked != null) {
                            setState(() => selectedDate = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                              labelText: 'Date',
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12))),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                  '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}'),
                              const Icon(Icons.calendar_today, size: 18)
                            ],
                          ),
                        ),
                      ),
                    )
                  ]),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Mark as paid'),
                      StatefulBuilder(builder: (c, sset) {
                        return Switch(
                            value: initialPaid,
                            activeColor: _appColors['chartPaid'],
                            onChanged: (v) => sset(() => initialPaid = v));
                      })
                    ],
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        backgroundColor: _appColors['accent']),
                    onPressed: () {
                      final name = _nameController.text.trim();
                      final amount =
                          double.tryParse(_amountController.text) ?? 0;
                      if (name.isNotEmpty && amount > 0) {
                        _addExpense(name, amount,
                            isPaid: initialPaid,
                            createdAt: selectedDate,
                            category: selectedCategory);
                        Navigator.pop(context);
                      } else {
                        // simple validation feedback
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Please enter a valid name and amount')));
                      }
                    },
                    child: const Text('Add Expense',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      appBar: AppBar(
        backgroundColor: _appColors['primary'],
        title: const Text('Expense Logger'),
        // Labeled save button for better discoverability
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton.icon(
              onPressed: _saveExpenses,
              icon: const Icon(Icons.save, color: Colors.white),
              label: const Text('Save',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          )
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Row(children: [
              for (var f in TimeFilter.values)
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: ChoiceChip(
                        label: Text(f.name.toUpperCase()),
                        selected: _selectedTimeFilter == f,
                        onSelected: (s) {
                          if (s) setState(() => _selectedTimeFilter = f);
                        })),
            ]),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          Row(children: [
            Expanded(
                child: Card(
                    child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Paid',
                                  style: TextStyle(
                                      color: _appColors['chartPaid'],
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              Text('\$${totalPaid.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Text(
                                  '${percentPaid.toStringAsFixed(0)}% of total',
                                  style: TextStyle(
                                      color: _appColors['textSecondary']))
                            ])))),
            const SizedBox(width: 12),
            Expanded(
                child: Card(
                    child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Unpaid',
                                  style: TextStyle(
                                      color: _appColors['chartUnpaid'],
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              Text('\$${totalUnpaid.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 6),
                              Text(
                                  '${percentUnpaid.toStringAsFixed(0)}% of total',
                                  style: TextStyle(
                                      color: _appColors['textSecondary']))
                            ])))),
          ]),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(children: [
                // Constrain chart to avoid overlap
                SizedBox(
                  height: 220,
                  child: PieChart(
                    PieChartData(
                      sections: _generateSections(),
                      centerSpaceRadius: 48,
                      sectionsSpace: 4,
                      pieTouchData: PieTouchData(
                        touchCallback: (event, response) {},
                      ),
                      // make sure no titles overflow
                      borderData: FlBorderData(show: false),
                    ),
                    swapAnimationDuration: const Duration(milliseconds: 500),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      Container(
                          width: 12,
                          height: 12,
                          color: _appColors['chartPaid']),
                      const SizedBox(width: 8),
                      Text('Paid: \$${totalPaid.toStringAsFixed(2)}')
                    ]),
                    Row(children: [
                      Container(
                          width: 12,
                          height: 12,
                          color: _appColors['chartUnpaid']),
                      const SizedBox(width: 8),
                      Text('Unpaid: \$${totalUnpaid.toStringAsFixed(2)}')
                    ])
                  ],
                ),
                const SizedBox(height: 8),
                // Remark for key milestones
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(_paymentRemark,
                      style: TextStyle(
                          color: _appColors['textPrimary'],
                          fontWeight: FontWeight.w600)),
                )
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
              child: _filteredExpenses.isEmpty
                  ? Center(
                      child: Text('No expenses yet',
                          style: TextStyle(color: _appColors['textSecondary'])))
                  : ListView.builder(
                      itemCount: _filteredExpenses.length,
                      itemBuilder: (context, i) {
                        final e = _filteredExpenses[i];
                        return Card(
                            child: ListTile(
                                leading: Icon(
                                    e.isPaid
                                        ? Icons.check_circle
                                        : Icons.pending,
                                    color: e.isPaid
                                        ? _appColors['chartPaid']
                                        : _appColors['chartUnpaid']),
                                title: Text(e.name),
                                subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('\$${e.amount.toStringAsFixed(2)}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 4),
                                      Text(
                                          '${e.category ?? 'General'} • ${e.createdAt.year}-${e.createdAt.month.toString().padLeft(2, '0')}-${e.createdAt.day.toString().padLeft(2, '0')}',
                                          style: TextStyle(
                                              color:
                                                  _appColors['textSecondary'],
                                              fontSize: 12))
                                    ]),
                                trailing: IconButton(
                                    icon: Icon(Icons.delete,
                                        color: _appColors['error']),
                                    onPressed: () => _deleteExpense(e)),
                                onTap: () => _togglePaid(e)));
                      })),
        ]),
      ),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: _showAddExpenseDialog,
          icon: const Icon(Icons.add),
          label: const Text('Add')),
    );
  }
}
