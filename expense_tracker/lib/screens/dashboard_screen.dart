import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../providers/income_provider.dart';
import '../widgets/summary_card.dart';
import '../widgets/pie_chart_widget.dart';
import '../widgets/bar_chart_widget.dart';

/// The main Dashboard screen: shows top-level totals, the current
/// month's summary, and the two charts (category pie chart and
/// income-vs-expense bar chart).
///
/// Wrapped in a [Consumer2] so it rebuilds whenever either
/// [ExpenseProvider] or [IncomeProvider] notify listeners — covering
/// every add/edit/delete action across the app.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final monthLabel = DateFormat('MMMM yyyy').format(DateTime.now());

    return Consumer2<ExpenseProvider, IncomeProvider>(
      builder: (context, expenseProvider, incomeProvider, _) {
        final totalIncome = incomeProvider.totalIncome;
        final totalExpense = expenseProvider.totalExpense;
        final balance = totalIncome - totalExpense;

        final monthlyIncome = incomeProvider.monthlyIncome;
        final monthlyExpense = expenseProvider.monthlyExpense;
        final monthlySavings = monthlyIncome - monthlyExpense;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Summary cards: Income / Expense / Balance ---
              Row(
                children: [
                  SummaryCard(
                    title: 'Total Income',
                    amount: totalIncome,
                    icon: Icons.arrow_downward_rounded,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 12),
                  SummaryCard(
                    title: 'Total Expenses',
                    amount: totalExpense,
                    icon: Icons.arrow_upward_rounded,
                    color: Colors.red,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SummaryCard(
                      title: 'Remaining Balance',
                      amount: balance,
                      icon: Icons.account_balance_wallet_rounded,
                      color: balance >= 0 ? Colors.blue : Colors.orange,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // --- Monthly Summary ---
              Text(
                'Monthly Summary — $monthLabel',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _MonthlyRow(
                        label: 'Income',
                        amount: monthlyIncome,
                        color: Colors.green,
                      ),
                      const Divider(height: 20),
                      _MonthlyRow(
                        label: 'Expense',
                        amount: monthlyExpense,
                        color: Colors.red,
                      ),
                      const Divider(height: 20),
                      _MonthlyRow(
                        label: 'Savings',
                        amount: monthlySavings,
                        color: monthlySavings >= 0
                            ? Colors.blue
                            : Colors.orange,
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // --- Category-wise Expense Pie Chart ---
              Text(
                'Expenses by Category',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: PieChartWidget(
                    dataMap: expenseProvider.categoryTotals,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // --- Income vs Expense Bar Chart ---
              Text(
                'Income vs Expense',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: BarChartWidget(
                    totalIncome: totalIncome,
                    totalExpense: totalExpense,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A single label/amount row used inside the Monthly Summary card.
class _MonthlyRow extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final bool bold;

  const _MonthlyRow({
    required this.label,
    required this.amount,
    required this.color,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            fontSize: bold ? 16 : 14,
          ),
        ),
        Text(
          currencyFormat.format(amount),
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: bold ? 16 : 14,
          ),
        ),
      ],
    );
  }
}
