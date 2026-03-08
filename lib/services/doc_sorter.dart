import 'package:cloud_firestore/cloud_firestore.dart';

enum SortColumn { date, title, category, amount}

class DocumentSorter {
  static List<QueryDocumentSnapshot> getSortedList({
    required List<QueryDocumentSnapshot> originalDocs,
    required SortColumn column,
    required bool ascending
  }) {
    List<QueryDocumentSnapshot> workingList = List.from(originalDocs);

    if (column == SortColumn.date) {
      return ascending ? workingList : workingList.reversed.toList();
    }

    workingList.sort((a,b) {
      final aData = a.data() as Map<String, dynamic>;
      final bData = b.data() as Map<String, dynamic>;
      int result;

      switch (column) {
        case SortColumn.category:
          result = (aData['category'] ?? '').toString().toLowerCase()
              .compareTo((bData['category'] ?? '').toString().toLowerCase());
          if (result == 0) {
            result = (aData['amount'] ?? 0).compareTo(bData['amount'] ?? 0);
          }
          break;
        case SortColumn.amount:
          result = (aData['amount'] ?? 0).compareTo(bData['amount'] ?? 0);
          break;
      case SortColumn.title:
      default:
        result = (aData['title'] ?? '').toString().toLowerCase()
            .compareTo((bData['title'] ?? '').toString().toLowerCase());
        break;
      }
      return ascending ? result : -result;
    });

    return workingList;
  }
}