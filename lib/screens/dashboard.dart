import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/database.dart';
import '../widgets/expense_chart.dart';
import '../widgets/expense_table.dart';
import '../services/doc_sorter.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int? sortColumnIndex;
  bool isAscending = true;

  Map<String, double> calculateTotals(List<QueryDocumentSnapshot> docs) {
    Map<String, double> totals = {};
    for (var doc in docs) {
      var data = doc.data() as Map<String, dynamic>;
      String category = data['category'] ?? 'Other';
      double amount = ((data['amount'] ?? 0) / 100).toDouble();
      totals[category] = (totals[category] ?? 0) + amount;
    }
    return totals;
  }

  void _onSort(int columnIndex, bool ascending) {
    setState(() {
      sortColumnIndex = columnIndex;
      isAscending = ascending;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: Database().getExpensesForMonth(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        final columns = [SortColumn.date, SortColumn.title, SortColumn.category, SortColumn.amount];
        final selectedColumn = columns[sortColumnIndex ?? 0];
        final displayDocs = DocumentSorter.getSortedList(
          originalDocs: docs,
          column: selectedColumn,
          ascending: isAscending,
        );
        return Column(
          children: [
            ExpenseChart(categoryTotals: calculateTotals(docs)),
            Expanded(
              child: ExpenseTable(
                docs: displayDocs,
                onSort: _onSort,
                sortIndex: sortColumnIndex,
                isAscending: isAscending,
              ),
            ),
          ],
        );
      },
    );
  }
}