import 'package:intl/intl.dart';

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.occurredAt,
    this.notes,
    this.createdAt,
  });

  final int id;
  final int userId;
  final String title;
  final double amount;
  final String type; // "expense" | "income"
  final String category;
  final DateTime occurredAt;
  final String? notes;
  final DateTime? createdAt;

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: json['type'] as String,
      category: json['category'] as String,
      occurredAt: DateTime.parse(json['occurred_at'] as String),
      notes: json['notes'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'occurred_at': DateFormat('yyyy-MM-dd').format(occurredAt),
      'notes': (notes != null && notes!.trim().isNotEmpty) ? notes!.trim() : null,
    };
  }
}
