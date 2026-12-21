import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/auth_provider.dart';
import '../providers/expense_provider.dart';
import '../widgets/add_edit_transaction_sheet.dart';
import '../widgets/delete_confirm_dialog.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onSeeAllPressed;

  const HomeScreen({
    super.key,
    required this.onSeeAllPressed,
  });

  Future<void> _openAddTransactionSheet(BuildContext context) async {
    final result = await showModalBottomSheet<Transaction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddEditTransactionSheet(),
    );

    if (result == null || !context.mounted) return;

    final provider = context.read<ExpenseProvider>();
    final success = await provider.addTransaction(result);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Transaction saved successfully!'
              : 'Failed to save transaction. Please try again.',
        ),
        backgroundColor: success ? Colors.green.shade700 : Colors.red.shade700,
      ),
    );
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
    final authProvider = context.watch<AuthProvider>();
    final userName = authProvider.userName.isNotEmpty
        ? authProvider.userName
        : 'User';

    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final recentList = provider.recentTransactions;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello $userName, 👋',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'ExpenseEase',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'logout') {
                        context.read<AuthProvider>().logout();
                      }
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        enabled: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            Text(
                              authProvider.userEmail,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(),
                      const PopupMenuItem(
                        value: 'logout',
                        child: Row(
                          children: [
                            Icon(Icons.logout, color: Colors.redAccent, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Sign Out',
                              style: TextStyle(color: Colors.redAccent),
                            ),
                          ],
                        ),
                      ),
                    ],
                    child: const CircleAvatar(
                      radius: 23,
                      backgroundColor: Color(0xFFE5ECFF),
                      child: Icon(
                        Icons.person_outline_rounded,
                        color: Color(0xFF4776E6),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SummaryCard(
                totalBalance: provider.totalBalance,
                totalIncome: provider.totalIncome,
                totalExpense: provider.totalExpense,
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Transactions',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  TextButton(
                    onPressed: onSeeAllPressed,
                    child: const Text('See all'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (recentList.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 50,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No transactions yet',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tap the + button below to add your first expense or income.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => _openAddTransactionSheet(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Add Transaction'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4776E6),
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recentList.length,
                  itemBuilder: (context, index) {
                    final tx = recentList[index];
                    return TransactionTile(
                      transaction: tx,
                      onEdit: () => _openEditTransactionSheet(context, tx),
                      onDelete: () => _deleteTransaction(context, tx),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
