class CategoryTotalModel {
  const CategoryTotalModel({
    required this.category,
    required this.type,
    required this.total,
    required this.count,
  });

  final String category;
  final String type;
  final double total;
  final int count;

  factory CategoryTotalModel.fromJson(Map<String, dynamic> json) {
    return CategoryTotalModel(
      category: json['category'] as String,
      type: json['type'] as String,
      total: (json['total'] as num).toDouble(),
      count: (json['count'] as num).toInt(),
    );
  }
}

class SummaryModel {
  const SummaryModel({
    required this.month,
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
    required this.byCategory,
  });

  final String month;
  final double totalIncome;
  final double totalExpense;
  final double balance;
  final List<CategoryTotalModel> byCategory;

  List<CategoryTotalModel> get expenseCategories =>
      byCategory.where((c) => c.type == 'expense').toList();

  List<CategoryTotalModel> get incomeCategories =>
      byCategory.where((c) => c.type == 'income').toList();

  factory SummaryModel.empty(String month) {
    return SummaryModel(
      month: month,
      totalIncome: 0.0,
      totalExpense: 0.0,
      balance: 0.0,
      byCategory: const [],
    );
  }

  factory SummaryModel.fromJson(Map<String, dynamic> json) {
    final rawCategories = (json['by_category'] as List<dynamic>?) ?? const [];
    return SummaryModel(
      month: json['month'] as String,
      totalIncome: (json['total_income'] as num).toDouble(),
      totalExpense: (json['total_expense'] as num).toDouble(),
      balance: (json['balance'] as num).toDouble(),
      byCategory: rawCategories
          .map((item) => CategoryTotalModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
