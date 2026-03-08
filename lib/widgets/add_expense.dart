import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/database.dart';

class AddExpense extends StatefulWidget {
  final DocumentSnapshot? expenseDoc;
  const AddExpense({super.key, this.expenseDoc});

  @override
  State<AddExpense> createState() => _AddExpenseState();
}

class _AddExpenseState extends State<AddExpense> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final List<String> _categories = ['Food', 'Transport', 'Rent', 'Entertainment', 'Other'];
  String _selectedCategory = 'Other';
  bool _isNewExpense = true;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.expenseDoc != null) {
      var data = widget.expenseDoc!.data() as Map<String, dynamic>;
      _titleController.text = data['title'];
      _amountController.text = (data['amount']/100).toString();
      _isNewExpense = false;
    }
  }

  void _submitData() async {
    final title = _titleController.text;
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final int amountInCents = (amount * 100).round();

    if (widget.expenseDoc == null) {
      await Database().addExpense(title, amountInCents, _selectedCategory);
    } else {
      await Database().updateExpense(widget.expenseDoc!.id, title, amountInCents, _selectedCategory);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
         children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Title'),
            validator: (val) => (val == null || val.isEmpty) ? 'Enter a title' : null,
          ),
          TextFormField(
            controller: _amountController,
            decoration: const InputDecoration(labelText: 'Amount'),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            validator: (val) => (double.tryParse(val ?? '') ?? 0) <= 0 ? 'Enter amount > 0' : null,
          ),
          DropdownButtonFormField<String>(
            initialValue: _selectedCategory,
            items: _categories.map((category) => DropdownMenuItem(value: category, child: Text(category))).toList(),
            onChanged: (val) => setState(() => _selectedCategory = val!),
            decoration: const InputDecoration(labelText: 'Category'),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _submitData();
                }
              },
              child: _isNewExpense ? Text('Add Expense') : Text('Update Expense')),
        ],
        )
      )
    );
  }
}