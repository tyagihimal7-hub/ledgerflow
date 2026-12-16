import 'package:flutter/material.dart';

class CategoryMeta {
  const CategoryMeta({
    required this.name,
    required this.icon,
    required this.color,
  });

  final String name;
  final IconData icon;
  final Color color;
}

class LedgerCategories {
  static const List<CategoryMeta> expenseCategories = [
    CategoryMeta(name: 'Food', icon: Icons.restaurant_rounded, color: Color(0xFFE07A5F)),
    CategoryMeta(name: 'Housing', icon: Icons.home_rounded, color: Color(0xFF3D5A80)),
    CategoryMeta(name: 'Transport', icon: Icons.directions_car_rounded, color: Color(0xFF457B9D)),
    CategoryMeta(name: 'Shopping', icon: Icons.shopping_bag_rounded, color: Color(0xFF9B5DE5)),
    CategoryMeta(name: 'Utilities', icon: Icons.bolt_rounded, color: Color(0xFFF4A261)),
    CategoryMeta(name: 'Health', icon: Icons.favorite_rounded, color: Color(0xFFE63946)),
    CategoryMeta(name: 'Entertainment', icon: Icons.movie_rounded, color: Color(0xFF00BBF9)),
    CategoryMeta(name: 'Other', icon: Icons.category_rounded, color: Color(0xFF6C757D)),
  ];

  static const List<CategoryMeta> incomeCategories = [
    CategoryMeta(name: 'Salary', icon: Icons.work_rounded, color: Color(0xFF2A9D8F)),
    CategoryMeta(name: 'Freelance', icon: Icons.laptop_mac_rounded, color: Color(0xFF1D9A6C)),
    CategoryMeta(name: 'Investments', icon: Icons.trending_up_rounded, color: Color(0xFF0A9396)),
    CategoryMeta(name: 'Gift', icon: Icons.card_giftcard_rounded, color: Color(0xFF52B788)),
    CategoryMeta(name: 'Other', icon: Icons.attach_money_rounded, color: Color(0xFF40916C)),
  ];

  static List<CategoryMeta> forType(String type) {
    return type == 'income' ? incomeCategories : expenseCategories;
  }

  static List<String> allCategoryNames() {
    final seen = <String>{};
    final result = <String>[];
    for (final c in [...expenseCategories, ...incomeCategories]) {
      if (seen.add(c.name)) {
        result.add(c.name);
      }
    }
    return result;
  }

  static CategoryMeta resolve(String category, String type) {
    final list = forType(type);
    for (final item in list) {
      if (item.name.toLowerCase() == category.toLowerCase()) {
        return item;
      }
    }
    for (final item in [...expenseCategories, ...incomeCategories]) {
      if (item.name.toLowerCase() == category.toLowerCase()) {
        return item;
      }
    }
    return CategoryMeta(
      name: category,
      icon: type == 'income' ? Icons.arrow_downward_rounded : Icons.receipt_long_rounded,
      color: type == 'income' ? const Color(0xFF2A9D8F) : const Color(0xFF6C757D),
    );
  }
}
