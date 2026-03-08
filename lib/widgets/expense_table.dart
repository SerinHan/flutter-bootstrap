import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ExpenseTable extends StatelessWidget {
  final List<QueryDocumentSnapshot> docs;
  final Function(int, bool) onSort;
  final int? sortIndex;
  final bool isAscending;

  const ExpenseTable({
    super.key,
    required this.docs,
    required this.onSort,
    this.sortIndex,
    required this.isAscending,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.grey[200],
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          child: Row(
            children: [
              _buildHeader(0, 'Date', 2),
              _buildHeader(1, 'Title', 3),
              _buildHeader(2, 'Category', 2),
              _buildHeader(3, 'Amount', 2, textAlign: TextAlign.right),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                child: Row(
                  children: [
                    Expanded(flex: 2, child: Text(DateFormat('yyyy-MM-dd').format((data['date'] as Timestamp).toDate()))),
                    Expanded(flex: 3, child: Text(data['title'] ?? '')),
                    Expanded(flex: 2, child: Text(data['category'] ?? 'Other')),
                    Expanded(flex: 2, child: Text('\$${((data['amount'] ?? 0) / 100).toStringAsFixed(2)}', textAlign: TextAlign.right)),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(int index, String label, int flex, {TextAlign textAlign = TextAlign.start}) {
    final isSorted = sortIndex == index;
    return Expanded(
      flex: flex,
      child: InkWell(
        onTap: () => onSort(index, isSorted ? !isAscending : true),
        child: Text(
          label,
          textAlign: textAlign,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isSorted ? Colors.blue : Colors.black,
          ),
        ),
      ),
    );
  }
}