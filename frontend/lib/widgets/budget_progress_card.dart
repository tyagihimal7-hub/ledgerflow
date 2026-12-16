import 'package:flutter/material.dart';

import '../models/budget.dart';
import 'currency_format.dart';

class BudgetProgressCard extends StatelessWidget {
  const BudgetProgressCard({
    super.key,
    required this.spentAmount,
    required this.budget,
    required this.onManageBudget,
  });

  final double spentAmount;
  final BudgetModel? budget;
  final VoidCallback onManageBudget;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasBudget = budget != null && budget!.isSet;
    final limit = budget?.limitAmount ?? 0.0;

    final ratio = hasBudget && limit > 0 ? (spentAmount / limit) : 0.0;
    final clampedRatio = ratio.clamp(0.0, 1.0);
    final isOverBudget = hasBudget && spentAmount > limit;
    final isNearLimit = hasBudget && !isOverBudget && ratio >= 0.8;

    Color progressColor = theme.colorScheme.primary;
    if (isOverBudget) {
      progressColor = theme.colorScheme.error;
    } else if (isNearLimit) {
      progressColor = Colors.orange.shade700;
    }

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.colorScheme.outlineVariant.withOpacity(0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.track_changes_rounded,
                      size: 20,
                      color: progressColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Monthly Budget',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: onManageBudget,
                  child: Text(hasBudget ? 'Adjust' : 'Set Budget'),
                ),
              ],
            ),
            if (!hasBudget) ...[
              const SizedBox(height: 6),
              Text(
                'No spending limit set for this month yet. Set a target to track your progress.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ] else ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: clampedRatio,
                  minHeight: 10,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${CurrencyFormatter.format(spentAmount)} spent of ${CurrencyFormatter.format(limit)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '${(ratio * 100).toStringAsFixed(0)}%',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: progressColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                isOverBudget
                    ? 'Over budget by ${CurrencyFormatter.format(spentAmount - limit)}'
                    : '${CurrencyFormatter.format(limit - spentAmount)} remaining',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isOverBudget
                      ? theme.colorScheme.error
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: isOverBudget ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
