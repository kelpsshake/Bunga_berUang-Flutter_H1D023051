import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';

class TransactionProvider extends ChangeNotifier {
  List<TransactionModel> _transactions = [];
  List<CategoryModel> _incomeCategories = [];
  List<CategoryModel> _expenseCategories = [];

  int _selectedMonth = DateTime.now().month;

  List<TransactionModel> get transactions => _transactions;
  List<CategoryModel> get incomeCategories => _incomeCategories;
  List<CategoryModel> get expenseCategories => _expenseCategories;

  int get selectedMonth => _selectedMonth;

  Future<void> loadTransactions({int? month}) async {
    _selectedMonth = month ?? _selectedMonth;

    _transactions = await DBService.instance.getTransactions(
      month: _selectedMonth,
    );

    _incomeCategories = await DBService.instance.getCategories(isIncome: true);
    _expenseCategories = await DBService.instance.getCategories(isIncome: false);

    notifyListeners();
  }

  Future<void> addTransaction(TransactionModel t) async {
    await DBService.instance.addTransaction(t);
    await loadTransactions();
  }

  Future<void> removeTransaction(int id) async {
    await DBService.instance.deleteTransaction(id);
    await loadTransactions();
  }

  Future<void> addCategory(CategoryModel c) async {
    await DBService.instance.insertCategory(c);
    await loadTransactions();
  }

  Future<void> removeCategory(String id) async {
    await DBService.instance.deleteCategory(id);
    await loadTransactions();
  }

  double totalIncome({required int month}) {
    return _transactions
        .where((t) => t.isIncome)
        .fold(0, (sum, t) => sum + t.amount);
  }

  double totalExpense({required int month}) {
    return _transactions
        .where((t) => !t.isIncome)
        .fold(0, (sum, t) => sum + t.amount);
  }

  bool isSameMonth(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month;
  }
}
