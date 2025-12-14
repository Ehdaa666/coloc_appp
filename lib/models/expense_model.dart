import 'package:cloud_firestore/cloud_firestore.dart';

enum ExpenseCategory {
  groceries,
  electricity,
  water,
  internet,
  rent,
  cleaning,
  other
}

class ExpenseModel {
  final String id;
  final String colocationId;
  final String title;
  final double amount;
  final String paidBy;
  final DateTime date;
  final ExpenseCategory category;
  final int? participants;

  ExpenseModel({
    required this.id,
    required this.colocationId,
    required this.title,
    required this.amount,
    required this.paidBy,
    required this.date,
    this.category = ExpenseCategory.other,
    this.participants,
  });

  factory ExpenseModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ExpenseModel(
      id: doc.id,
      colocationId: data['colocationId'] ?? '',
      title: data['title'] ?? '',
      amount: (data['amount'] as num).toDouble(),
      paidBy: data['paidBy'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      category: ExpenseCategory.values.firstWhere(
          (e) => e.toString() == 'ExpenseCategory.${data['category']}',
          orElse: () => ExpenseCategory.other),
      participants: data['participants'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'colocationId': colocationId,
      'title': title,
      'amount': amount,
      'paidBy': paidBy,
      'date': Timestamp.fromDate(date),
      'category': category.toString().split('.').last,
      'participants': participants,
    };
  }

  // Return a human readable category name
  static String getCategoryName(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.groceries:
        return 'Courses';
      case ExpenseCategory.electricity:
        return 'Électricité';
      case ExpenseCategory.water:
        return 'Eau';
      case ExpenseCategory.internet:
        return 'Internet';
      case ExpenseCategory.rent:
        return 'Loyer';
      case ExpenseCategory.cleaning:
        return 'Ménage';
      case ExpenseCategory.other:
        return 'Autre';
    }
  }

  // Simple helper: amount per person (falls back to 1 if participants not set)
  double get amountPerPerson {
    final count =
        (participants != null && participants! > 0) ? participants! : 1;
    return amount / count;
  }
}
