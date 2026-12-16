class BudgetModel {
  const BudgetModel({
    this.id,
    required this.userId,
    required this.month,
    this.limitAmount,
  });

  final int? id;
  final int userId;
  final String month;
  final double? limitAmount;

  bool get isSet => limitAmount != null && limitAmount! > 0;

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: (json['id'] as num?)?.toInt(),
      userId: (json['user_id'] as num).toInt(),
      month: json['month'] as String,
      limitAmount: (json['limit_amount'] as num?)?.toDouble(),
    );
  }
}
