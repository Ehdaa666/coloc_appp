import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/expense_model.dart';

class ExpenseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<ExpenseModel>> getColocationExpenses(String colocationId) {
    return _firestore
        .collection('colocations')
        .doc(colocationId)
        .collection('expenses')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => ExpenseModel.fromFirestore(d)).toList());
  }

  Future<void> addExpense(String colocationId, ExpenseModel expense) async {
    await _firestore
        .collection('colocations')
        .doc(colocationId)
        .collection('expenses')
        .add(expense.toMap());
  }
}
