import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/transaction.dart';

class ExpenseProvider with ChangeNotifier {
  final List<Transaction> _transactions = [];
  bool _isLoading = true;
  String _currentUserEmail = '';
  String _searchQuery = '';
  String _selectedCategory = 'All';
  String _selectedType = 'All'; // 'All', 'Expense', 'Income'

  List<Transaction> get transactions => List.unmodifiable(_transactions);
  bool get isLoading => _isLoading;
  String get currentUserEmail => _currentUserEmail;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  String get selectedType => _selectedType;

  double get totalIncome => _transactions
      .where((tx) => tx.isIncome)
      .fold(0.0, (sum, tx) => sum + tx.amount);

  double get totalExpense => _transactions
      .where((tx) => !tx.isIncome)
      .fold(0.0, (sum, tx) => sum + tx.amount);

  double get totalBalance => totalIncome - totalExpense;

  List<Transaction> get recentTransactions => _transactions.take(5).toList();

  List<Transaction> get filteredTransactions {
    return _transactions.where((tx) {
      // Filter by type
      if (_selectedType == 'Expense' && tx.isIncome) return false;
      if (_selectedType == 'Income' && !tx.isIncome) return false;

      // Filter by category
      if (_selectedCategory != 'All' && tx.category != _selectedCategory) {
        return false;
      }

      // Filter by search query
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesTitle = tx.title.toLowerCase().contains(query);
        final matchesCategory = tx.category.toLowerCase().contains(query);
        final matchesDesc = tx.description.toLowerCase().contains(query);
        return matchesTitle || matchesCategory || matchesDesc;
      }

      return true;
    }).toList();
  }

  /// Calculates total expense amount grouped by category
  Map<String, double> get categoryExpenseBreakdown {
    final Map<String, double> breakdown = {};
    for (final tx in _transactions.where((tx) => !tx.isIncome)) {
      breakdown[tx.category] = (breakdown[tx.category] ?? 0.0) + tx.amount;
    }
    return breakdown;
  }

  Future<void> setCurrentUser(String email) async {
    final formattedEmail = email.trim().toLowerCase();
    if (_currentUserEmail != formattedEmail) {
      _currentUserEmail = formattedEmail;
      await loadTransactions();
    }
  }

  Future<void> loadTransactions([String? userEmail]) async {
    _isLoading = true;
    notifyListeners();

    final targetUser = (userEmail ?? _currentUserEmail).trim().toLowerCase();

    try {
      final data = await DatabaseHelper.instance.getTransactions(targetUser);
      _transactions
        ..clear()
        ..addAll(data.map((map) => Transaction.fromMap(map)));
    } catch (e) {
      debugPrint('Error loading transactions for $targetUser: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTransaction(Transaction transaction) async {
    try {
      final txWithUser = transaction.userEmail.isEmpty
          ? transaction.copyWith(userEmail: _currentUserEmail)
          : transaction;

      await DatabaseHelper.instance.insertTransaction(txWithUser.toMap());
      await loadTransactions();
      return true;
    } catch (e) {
      debugPrint('Error adding transaction: $e');
      return false;
    }
  }

  Future<bool> updateTransaction(Transaction transaction) async {
    if (transaction.id == null) return false;
    try {
      final txWithUser = transaction.userEmail.isEmpty
          ? transaction.copyWith(userEmail: _currentUserEmail)
          : transaction;

      await DatabaseHelper.instance.updateTransaction(
        txWithUser.id!,
        txWithUser.toMap(),
      );
      await loadTransactions();
      return true;
    } catch (e) {
      debugPrint('Error updating transaction: $e');
      return false;
    }
  }

  Future<bool> deleteTransaction(int id) async {
    try {
      await DatabaseHelper.instance.deleteTransaction(id);
      await loadTransactions();
      return true;
    } catch (e) {
      debugPrint('Error deleting transaction: $e');
      return false;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setTypeFilter(String type) {
    _selectedType = type;
    notifyListeners();
  }
}
