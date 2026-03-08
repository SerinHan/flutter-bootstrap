import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Database {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String uid = FirebaseAuth.instance.currentUser!.uid;

  Future<void> addExpense(String title, int amount, String category) async {
    await _db.collection('expenses').add({
      'uid': uid,
      'title': title,
      'amount': amount,
      'category': category,
      'date': Timestamp.now(),
    });
  }

  Future<void> deleteExpense(String docId) async {
    await _db.collection('expenses').doc(docId).delete();
  }

  Future<void> updateExpense(String docId, String title, int amount, String category) async {
    await _db.collection('expenses').doc(docId).update({
      'title': title,
      'amount': amount,
      'category': category,
    });
  }

  Stream<QuerySnapshot> getExpenses() {
    return _db.collection('expenses')
        .where('uid', isEqualTo: uid)
        .orderBy('date', descending: true)
        .snapshots();
  }

  Stream<QuerySnapshot> getExpensesForMonth() {
    DateTime now = DateTime.now();
    DateTime startOfMonth = DateTime(now.year, now.month, 1);
    return _db.collection('expenses')
        .where('uid', isEqualTo: uid)
        .where('date', isGreaterThanOrEqualTo: startOfMonth)
        .orderBy('date', descending: true)
        .snapshots();
  }
}