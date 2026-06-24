import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/income_model.dart';
import '../providers/income_provider.dart';

/// Screen for creating a new income record or editing an existing one.
///
/// If [incomeToEdit] is null, the form starts empty and submitting
/// creates a new Hive record. If it is provided, the form is pre-filled
/// and submitting updates that same record in place.
class AddIncomeScreen extends StatefulWidget {
  final IncomeModel? incomeToEdit;

  const AddIncomeScreen({super.key, this.incomeToEdit});

  @override
  State<AddIncomeScreen> createState() => _AddIncomeScreenState();
}

class _AddIncomeScreenState extends State<AddIncomeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _sourceController = TextEditingController();

  DateTime _selectedDate = DateTime.now();

  bool get _isEditing => widget.incomeToEdit != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.incomeToEdit;
    if (existing != null) {
      _amountController.text = existing.amount.toString();
      _sourceController.text = existing.source;
      _selectedDate = existing.date;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.parse(_amountController.text.trim());
    final provider = context.read<IncomeProvider>();

    if (_isEditing) {
      final existing = widget.incomeToEdit!;
      existing.amount = amount;
      existing.source = _sourceController.text.trim();
      existing.date = _selectedDate;
      provider.updateIncome(existing);
    } else {
      final newIncome = IncomeModel(
        id: const Uuid().v4(),
        amount: amount,
        source: _sourceController.text.trim(),
        date: _selectedDate,
      );
      provider.addIncome(newIncome);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Income' : 'Add Income')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Amount field
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixIcon: Icon(Icons.currency_rupee_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Amount cannot be empty';
                  }
                  final parsed = double.tryParse(value.trim());
                  if (parsed == null) {
                    return 'Enter a valid number';
                  }
                  if (parsed <= 0) {
                    return 'Amount must be greater than zero';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Source field
              TextFormField(
                controller: _sourceController,
                decoration: const InputDecoration(
                  labelText: 'Source',
                  hintText: 'e.g. Salary, Freelance, Gift',
                  prefixIcon: Icon(Icons.account_balance_wallet_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Source cannot be empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Date picker tile
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(Icons.calendar_today_rounded),
                  ),
                  child: Text(dateFormat.format(_selectedDate)),
                ),
              ),
              const SizedBox(height: 28),

              ElevatedButton(
                onPressed: _submit,
                child: Text(_isEditing ? 'Update Income' : 'Save Income'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
