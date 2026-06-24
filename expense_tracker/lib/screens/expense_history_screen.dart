import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../widgets/expense_tile.dart';
import 'add_expense_screen.dart';

/// Displays every expense in a searchable, filterable, editable list.
///
/// Search and category filter state live in [ExpenseProvider], so the
/// list updates instantly as the user types or changes the filter,
/// without any local setState for business logic.
class ExpenseHistoryScreen extends StatelessWidget {
  const ExpenseHistoryScreen({super.key});

  Future<bool> _confirmDelete(
    BuildContext context,
    ExpenseModel expense,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text('Delete "${expense.description}" permanently?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _openEditScreen(BuildContext context, ExpenseModel expense) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddExpenseScreen(expenseToEdit: expense),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // No AppBar here — HomeScreen's shared AppBar already shows the
      // title for the currently selected tab.
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              onChanged: (value) =>
                  context.read<ExpenseProvider>().setSearchQuery(value),
              decoration: const InputDecoration(
                hintText: 'Search by description...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Category filter chips
          Consumer<ExpenseProvider>(
            builder: (context, provider, _) {
              final filterOptions = ['All', ...ExpenseProvider.categories];
              return SizedBox(
                height: 40,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: filterOptions.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final option = filterOptions[index];
                    final isSelected = provider.categoryFilter == option;
                    return ChoiceChip(
                      label: Text(option),
                      selected: isSelected,
                      onSelected: (_) => provider.setCategoryFilter(option),
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 8),

          // Filtered expense list
          Expanded(
            child: Consumer<ExpenseProvider>(
              builder: (context, provider, _) {
                final expenses = provider.filteredExpenses;

                if (expenses.isEmpty) {
                  return Center(
                    child: Text(
                      'No expenses found',
                      style: TextStyle(color: Theme.of(context).hintColor),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: expenses.length,
                  itemBuilder: (context, index) {
                    final expense = expenses[index];
                    return Dismissible(
                      key: ValueKey(expense.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.delete_rounded,
                          color: Colors.white,
                        ),
                      ),
                      confirmDismiss: (_) => _confirmDelete(context, expense),
                      onDismissed: (_) => context
                          .read<ExpenseProvider>()
                          .deleteExpense(expense.id),
                      child: ExpenseTile(
                        expense: expense,
                        onTap: () => _openEditScreen(context, expense),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const AddExpenseScreen())),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
