import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/bidi_text.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/expense.dart';
import '../cubit/expenses_cubit.dart';
import '../expense_strings.dart';

Future<void> showExpenseFormDialog(BuildContext context, ExpensesCubit cubit) {
  return showDialog<void>(
    context: context,
    builder: (_) => _ExpenseFormDialog(cubit: cubit),
  );
}

class _ExpenseFormDialog extends StatefulWidget {
  final ExpensesCubit cubit;

  const _ExpenseFormDialog({required this.cubit});

  @override
  State<_ExpenseFormDialog> createState() => _ExpenseFormDialogState();
}

class _ExpenseFormDialogState extends State<_ExpenseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _notes = TextEditingController();

  DateTime _date = DateTime.now();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked == null || !mounted) return;

    final now = DateTime.now();
    setState(() {
      _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        now.hour,
        now.minute,
      );
    });
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final notes = BidiText.clean(_notes.text).trim();
    final error = await widget.cubit.add(
      Expense(
        title: BidiText.clean(_title.text).trim(),
        amount: double.parse(_amount.text.trim()),
        date: _date,
        notes: notes.isEmpty ? null : notes,
      ),
    );

    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
      return;
    }

    setState(() {
      _saving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(ExpenseStrings.add),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _title,
                inputFormatters: [BidiText()],
                autofocus: true,
                decoration:
                    const InputDecoration(labelText: ExpenseStrings.name),
                validator: (v) => BidiText.clean(v ?? '').trim().isEmpty
                    ? ExpenseStrings.nameRequired
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amount,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: ExpenseStrings.amount,
                  suffixText: AppStrings.currency,
                ),
                validator: (v) {
                  final value = double.tryParse((v ?? '').trim());
                  return value == null || !value.isFinite || value <= 0
                      ? ExpenseStrings.amountInvalid
                      : null;
                },
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                inputFormatters: [BidiText()],
                decoration:
                    const InputDecoration(labelText: ExpenseStrings.notes),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(Formatters.date(_date)),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: AppColors.danger)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text(AppStrings.save),
        ),
      ],
    );
  }
}
