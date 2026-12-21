import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/expense_provider.dart';
import '../widgets/add_edit_transaction_sheet.dart';
import '../widgets/delete_confirm_dialog.dart';
import '../widgets/transaction_tile.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<String> categories = [
    'All',
    'Food',
    'Shopping',
    'Transport',
    'Salary',
    'Business',
    'Education',
    'Entertainment',
    'Health',
    'Utilities',
    'Other',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEditTransactionSheet(
      BuildContext context,
      Transaction tx,
      ) async {
    final result = await showModalBottomSheet<Transaction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEditTransactionSheet(transaction: tx),
    );

    if (result == null || !context.mounted) return;

    final provider = context.read<ExpenseProvider>();
    final success = await provider.updateTransaction(result);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Transaction updated successfully!'
              : 'Failed to update transaction.',
        ),
      ),
    );
  }

  Future<void> _deleteTransaction(
      BuildContext context,
      Transaction tx,
      ) async {
    if (tx.id == null) return;
    final confirmed = await DeleteConfirmDialog.show(context);
    if (!confirmed || !context.mounted) return;

    final provider = context.read<ExpenseProvider>();
    final success = await provider.deleteTransaction(tx.id!);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Transaction deleted.' : 'Could not delete transaction.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        final filteredList = provider.filteredTransactions;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Transactions',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            backgroundColor: const Color(0xFFF7F8FA),
            elevation: 0,
          ),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (value) => provider.setSearchQuery(value),
                  decoration: InputDecoration(
                    hintText: 'Search transactions...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        provider.setSearchQuery('');
                      },
                    )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Type Filter (All / Expense / Income)
                Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'All',
                            label: Text('All'),
                          ),
                          ButtonSegment(
                            value: 'Expense',
                            label: Text('Expenses'),
                          ),
                          ButtonSegment(
                            value: 'Income',
                            label: Text('Income'),
                          ),
                        ],
                        selected: {provider.selectedType},
                        onSelectionChanged: (selection) {
                          provider.setTypeFilter(selection.first);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Category Chips Filter
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (context, index) =>
                    const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected =
                          provider.selectedCategory == category;
                      return ChoiceChip(
                        label: Text(category),
                        selected: isSelected,
                        selectedColor: const Color(0xFF4776E6),
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 13,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            provider.setCategoryFilter(category);
                          }
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // Transactions List
                Expanded(
                  child: filteredList.isEmpty
                      ? Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 60,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No transactions found',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try adjusting your search or category filters.',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                      : ListView.builder(
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final tx = filteredList[index];
                      return Dismissible(
                        key: ValueKey(tx.id ?? index),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (direction) async {
                          return await DeleteConfirmDialog.show(context);
                        },
                        onDismissed: (direction) async {
                          if (tx.id != null) {
                            await provider.deleteTransaction(tx.id!);
                          }
                        },
                        background: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.only(right: 20),
                          alignment: Alignment.centerRight,
                          decoration: BoxDecoration(
                            color: Colors.red.shade600,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.delete_forever_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        child: TransactionTile(
                          transaction: tx,
                          onEdit: () =>
                              _openEditTransactionSheet(context, tx),
                          onDelete: () =>
                              _deleteTransaction(context, tx),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
