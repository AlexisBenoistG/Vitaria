import 'package:flutter/material.dart';

/// Mirrors the CATEGORIES / BUDGETS constants from the prototype's
/// support script — category colors are the sRGB equivalents of the
/// prototype's `oklch(70% 0.19 H)` values.
class CategoryStyle {
  final String id;
  final String label;
  final Color color;

  const CategoryStyle(this.id, this.label, this.color);
}

const List<CategoryStyle> kCategories = [
  CategoryStyle('sport', 'Sport', Color(0xFFFD6844)),
  CategoryStyle('culture', 'Culture', Color(0xFFB27DFF)),
  CategoryStyle('nature', 'Nature', Color(0xFF0FBD59)),
  CategoryStyle('evenements', 'Événements', Color(0xFFCC9500)),
];

CategoryStyle categoryStyleFor(String id) {
  return kCategories.firstWhere(
    (c) => c.id == id,
    orElse: () => kCategories.first,
  );
}

class BudgetStyle {
  final String id;
  final String label;
  final String sub;

  const BudgetStyle(this.id, this.label, this.sub);
}

const List<BudgetStyle> kBudgets = [
  BudgetStyle('gratuit', 'Gratuit', '0€'),
  BudgetStyle('petit', 'Petit budget', '< 15€'),
  BudgetStyle('confort', 'Confort', '15–30€'),
  BudgetStyle('illimite', 'Peu importe', 'Sans limite'),
];

BudgetStyle? budgetStyleFor(String? id) {
  if (id == null) return null;
  for (final b in kBudgets) {
    if (b.id == id) return b;
  }
  return null;
}

const List<int> kRadii = [2, 5, 10, 20];

String priceLabel(num price) => price == 0 ? 'Gratuit' : '${price.toStringAsFixed(price % 1 == 0 ? 0 : 2)}€';
