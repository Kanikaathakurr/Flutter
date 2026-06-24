import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/income_model.dart';
import '../providers/income_provider.dart';
import '../widgets/income_tile.dart';
import 'add_income_screen.dart';

/// Displays every income record in an editable, swipe-to-delete list.
class IncomeHistoryScreen extends StatelessWidget {
  const IncomeHistoryScreen({super.key});

  Future<bool> _confirmDelete(BuildContext context, IncomeModel income) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete income?'),
        content: Text('Delete "${income.source}" permanently?'),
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

  void _openEditScreen(BuildContext context, IncomeModel income) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddIncomeScreen(incomeToEdit: income)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // No AppBar here — HomeScreen's shared AppBar already shows the
      // title for the currently selected tab.
      body: Consumer<IncomeProvider>(
        builder: (context, provider, _) {
          final incomes = provider.incomes;

          if (incomes.isEmpty) {
            return Center(
              child: Text(
                'No income records yet',
                style: TextStyle(color: Theme.of(context).hintColor),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            itemCount: incomes.length,
            itemBuilder: (context, index) {
              final income = incomes[index];
              return Dismissible(
                key: ValueKey(income.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.delete_rounded, color: Colors.white),
                ),
                confirmDismiss: (_) => _confirmDelete(context, income),
                onDismissed: (_) =>
                    context.read<IncomeProvider>().deleteIncome(income.id),
                child: IncomeTile(
                  income: income,
                  onTap: () => _openEditScreen(context, income),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const AddIncomeScreen())),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
