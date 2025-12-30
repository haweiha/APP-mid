import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '簡單記帳',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('zh', 'TW')],
      home: const ExpenseScreen(),
    );
  }
}

// 1. 定義類型：支出 vs 收益
enum RecordType { expense, income }

// 2. 支出類別
enum ExpenseCategory { breakfast, lunch, dinner, drinks, other }

// 3. 收益類別 (新增)
enum IncomeCategory { salary, bonus, investment, other }

class ExpenseItem {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final RecordType type; // 新增：紀錄類型
  final ExpenseCategory? expenseCategory; // 如果是支出，存這個
  final IncomeCategory? incomeCategory; // 如果是收益，存這個

  ExpenseItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.type,
    this.expenseCategory,
    this.incomeCategory,
  });
}

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final List<ExpenseItem> _expenses = [];

  Map<String, List<ExpenseItem>> get _groupedExpenses {
    _expenses.sort((a, b) => b.date.compareTo(a.date));

    Map<String, List<ExpenseItem>> groups = {};
    for (var expense in _expenses) {
      String monthKey = DateFormat('yyyy 年 MM 月').format(expense.date);
      if (!groups.containsKey(monthKey)) {
        groups[monthKey] = [];
      }
      groups[monthKey]!.add(expense);
    }
    return groups;
  }

  // 取得圖示邏輯 (根據類型判斷)
  IconData _getIcon(ExpenseItem item) {
    if (item.type == RecordType.expense) {
      switch (item.expenseCategory!) {
        case ExpenseCategory.breakfast:
          return Icons.breakfast_dining;
        case ExpenseCategory.lunch:
          return Icons.lunch_dining;
        case ExpenseCategory.dinner:
          return Icons.dinner_dining;
        case ExpenseCategory.drinks:
          return Icons.local_cafe;
        case ExpenseCategory.other:
          return Icons.money_off;
      }
    } else {
      // 收益圖示
      switch (item.incomeCategory!) {
        case IncomeCategory.salary:
          return Icons.work;
        case IncomeCategory.bonus:
          return Icons.star;
        case IncomeCategory.investment:
          return Icons.trending_up;
        case IncomeCategory.other:
          return Icons.attach_money;
      }
    }
  }

  // 取得名稱邏輯
  String _getCategoryName(ExpenseItem item) {
    if (item.type == RecordType.expense) {
      switch (item.expenseCategory!) {
        case ExpenseCategory.breakfast:
          return '早餐';
        case ExpenseCategory.lunch:
          return '午餐';
        case ExpenseCategory.dinner:
          return '晚餐';
        case ExpenseCategory.drinks:
          return '飲料';
        case ExpenseCategory.other:
          return '其他支出';
      }
    } else {
      switch (item.incomeCategory!) {
        case IncomeCategory.salary:
          return '薪水';
        case IncomeCategory.bonus:
          return '獎金';
        case IncomeCategory.investment:
          return '投資';
        case IncomeCategory.other:
          return '其他收益';
      }
    }
  }

  void _openAddExpenseOverlay() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => NewExpense(onAddExpense: _addExpense),
    );
  }

  void _addExpense(ExpenseItem expense) {
    setState(() {
      _expenses.add(expense);
    });
  }

  @override
  Widget build(BuildContext context) {
    final groupedData = _groupedExpenses;
    final months = groupedData.keys.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的記帳本'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: _openAddExpenseOverlay,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: _expenses.isEmpty
          ? const Center(child: Text("目前沒有資料，點擊 + 新增"))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: months.length,
              itemBuilder: (ctx, index) {
                final monthKey = months[index];
                final itemsInMonth = groupedData[monthKey]!;

                // ★ 計算該月結餘 (收益 - 支出)
                double monthlyTotal = 0;
                for (var item in itemsInMonth) {
                  if (item.type == RecordType.income) {
                    monthlyTotal += item.amount;
                  } else {
                    monthlyTotal -= item.amount;
                  }
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 月份標題
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 16,
                      ),
                      color: Colors.grey.shade200,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            monthKey,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '結餘: \$${monthlyTotal.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              // 結餘大於0顯示藍色，小於0顯示紅色
                              color: monthlyTotal >= 0
                                  ? Colors.blue
                                  : Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 列表項目
                    ...itemsInMonth.map((item) {
                      final isIncome = item.type == RecordType.income;
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isIncome
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            child: Icon(
                              _getIcon(item),
                              color: isIncome
                                  ? Colors.green.shade800
                                  : Colors.red.shade800,
                            ),
                          ),
                          title: Text(
                            item.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '${_getCategoryName(item)} • ${DateFormat('MM/dd').format(item.date)}',
                          ),
                          trailing: Text(
                            // 收益前面加 + 號，支出維持原樣
                            '${isIncome ? "+ " : "- "}\$${item.amount.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: isIncome ? Colors.green : Colors.black87,
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                  ],
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddExpenseOverlay,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class NewExpense extends StatefulWidget {
  final void Function(ExpenseItem expense) onAddExpense;

  const NewExpense({super.key, required this.onAddExpense});

  @override
  State<NewExpense> createState() => _NewExpenseState();
}

class _NewExpenseState extends State<NewExpense> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  DateTime? _selectedDate;

  // 新增狀態變數
  RecordType _selectedType = RecordType.expense; // 預設是支出
  ExpenseCategory _selectedExpenseCategory = ExpenseCategory.breakfast;
  IncomeCategory _selectedIncomeCategory = IncomeCategory.salary;

  void _presentDatePicker() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year - 1, now.month, now.day);
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: firstDate,
      lastDate: now,
      locale: const Locale('zh', 'TW'),
    );
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  void _submitData() {
    final enteredAmount = double.tryParse(_amountController.text);
    final amountIsInvalid = enteredAmount == null || enteredAmount <= 0;

    if (_titleController.text.trim().isEmpty ||
        amountIsInvalid ||
        _selectedDate == null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('資料不完整'),
          content: const Text('請確保標題、金額與日期皆已輸入。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('好的'),
            ),
          ],
        ),
      );
      return;
    }

    widget.onAddExpense(
      ExpenseItem(
        id: DateTime.now().toString(),
        title: _titleController.text,
        amount: enteredAmount,
        date: _selectedDate!,
        type: _selectedType, // 傳入選擇的類型
        expenseCategory: _selectedType == RecordType.expense
            ? _selectedExpenseCategory
            : null,
        incomeCategory: _selectedType == RecordType.income
            ? _selectedIncomeCategory
            : null,
      ),
    );
    Navigator.pop(context);
  }

  // 取得支出類別中文名 (輔助方法)
  String _getExpenseName(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.breakfast:
        return '早餐';
      case ExpenseCategory.lunch:
        return '午餐';
      case ExpenseCategory.dinner:
        return '晚餐';
      case ExpenseCategory.drinks:
        return '飲料';
      case ExpenseCategory.other:
        return '其他支出';
    }
  }

  // 取得收益類別中文名 (輔助方法)
  String _getIncomeName(IncomeCategory category) {
    switch (category) {
      case IncomeCategory.salary:
        return '薪水';
      case IncomeCategory.bonus:
        return '獎金';
      case IncomeCategory.investment:
        return '投資';
      case IncomeCategory.other:
        return '其他收益';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ★ 頂部切換按鈕區
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () =>
                      setState(() => _selectedType = RecordType.expense),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedType == RecordType.expense
                        ? Colors.red.shade100
                        : Colors.grey.shade200,
                    foregroundColor: _selectedType == RecordType.expense
                        ? Colors.red.shade900
                        : Colors.black,
                  ),
                  child: const Text('支出'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () =>
                      setState(() => _selectedType = RecordType.income),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _selectedType == RecordType.income
                        ? Colors.green.shade100
                        : Colors.grey.shade200,
                    foregroundColor: _selectedType == RecordType.income
                        ? Colors.green.shade900
                        : Colors.black,
                  ),
                  child: const Text('收益'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          TextField(
            controller: _titleController,
            maxLength: 50,
            decoration: const InputDecoration(label: Text('項目名稱')),
          ),

          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    prefixText: '\$ ',
                    label: Text('金額'),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      _selectedDate == null
                          ? '尚未選擇日期'
                          : DateFormat('yyyy/MM/dd').format(_selectedDate!),
                    ),
                    IconButton(
                      onPressed: _presentDatePicker,
                      icon: const Icon(Icons.calendar_month),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ★ 動態顯示下拉選單
          if (_selectedType == RecordType.expense)
            DropdownButtonFormField<ExpenseCategory>(
              value: _selectedExpenseCategory,
              items: ExpenseCategory.values.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(_getExpenseName(category)),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _selectedExpenseCategory = value;
                });
              },
              decoration: const InputDecoration(label: Text('支出類別')),
            )
          else
            DropdownButtonFormField<IncomeCategory>(
              value: _selectedIncomeCategory,
              items: IncomeCategory.values.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(_getIncomeName(category)),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _selectedIncomeCategory = value;
                });
              },
              decoration: const InputDecoration(label: Text('收益類別')),
            ),

          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('取消'),
              ),
              ElevatedButton(onPressed: _submitData, child: const Text('儲存')),
            ],
          ),
        ],
      ),
    );
  }
}
