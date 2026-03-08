import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/expense_table.dart';
import '../services/doc_sorter.dart';
import '../services/database.dart';

class History extends StatefulWidget {
  const History({super.key});

  @override
  State<History> createState() => _HistoryState();
}

class _HistoryState extends State<History> {
  int? sortColumnIndex;
  bool isAscending = true;

  void _onSort(int columnIndex, bool ascending) {
    setState(() {
      sortColumnIndex = columnIndex;
      isAscending = ascending;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Expense History")),
      body: StreamBuilder<QuerySnapshot>(
        stream: Database().getExpenses(),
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

          return ExpenseTable(
            docs: displayDocs,
            onSort: _onSort,
            sortIndex: sortColumnIndex,
            isAscending: isAscending,
          );
        },
      ),
    );
  }
}