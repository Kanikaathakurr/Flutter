import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/income_model.dart';

/// A single row in the Income History list, showing source, date, and
/// amount.
///
/// Wrap this widget in a [Dismissible] from the parent screen to enable
/// swipe-to-delete, and pass [onTap] to enable editing.
class IncomeTile extends StatelessWidget {
  final IncomeModel income;
  final VoidCallback onTap;

  const IncomeTile({super.key, required this.income, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: Colors.green.withValues(alpha: 0.15),
          child: Icon(Icons.attach_money_rounded, color: Colors.green.shade700),
        ),
        title: Text(
          income.source,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(dateFormat.format(income.date)),
        trailing: Text(
          '+${currencyFormat.format(income.amount)}',
          style: TextStyle(
            color: Colors.green.shade700,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
