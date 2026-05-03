import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot> incomeStream(String userId, String month) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('income')
        .where('month', isEqualTo: month)
        .snapshots();
  }

  Stream<QuerySnapshot> expenseStream(String userId, String month) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('expenses')
        .where('month', isEqualTo: month)
        .snapshots();
  }
}
