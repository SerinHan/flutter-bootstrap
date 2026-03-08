import 'package:cm_bootstrap/widgets/add_expense.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/database.dart';

class ExpenseList extends StatelessWidget {
  const ExpenseList({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot> (
    stream: Database().getExpenses(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return Center(child: Text("Error: ${snapshot.error}"));
      }

      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
        return const Center(child: Text("No expenses found."));
      }

      var expenses = snapshot.data!.docs;
      return ListView.builder(
        itemCount: expenses.length,
        itemBuilder: (context, index) {
          var doc = expenses[index];
          var data = expenses[index].data() as Map<String, dynamic>;
          double amountInDollars = (data['amount'] ?? 0) / 100;
          return Dismissible(
            key: Key(doc.id),
            onDismissed: (direction) => Database().deleteExpense(doc.id),
            background: Container(color: Colors.red, child: const Icon(Icons.delete, color: Colors.white)),
            child: ListTile(
              title: Text(data['title']),
              subtitle: Text(data['category'] ?? 'Other'),
              trailing: Text('\$${amountInDollars.toStringAsFixed(2)}'),
              onTap: () {
                showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => AddExpense(expenseDoc: doc));
              }
            )
          );
        },
      );
    });
  }
}

