import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/categories.dart';
import '../models/summary.dart';
import '../providers/ledger_provider.dart';
import '../widgets/budget_progress_card.dart';
import '../widgets/currency_format.dart';
import '../widgets/month_selector.dart';
import '../widgets/state_views.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.onOpenBudgetTab,
    required this.onAddTransaction,
  });

  final VoidCallback onOpenBudgetTab;
  final VoidCallback onAddTransaction;

  @override
  Widget build(BuildContext context) {
    final ledger = context.watch<LedgerProvider>();
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: MonthSelector(
            selectedMonth: ledger.selectedMonth,
            onPrevious: ledger.previousMonth,
            onNext: ledger.nextMonth,
            onSelectMonth: ledger.setMonth,
          ),
        ),
        Expanded(
          child: _buildBody(context, ledger, theme),
        ),
      ],
    );
  }

  Widget _buildBody(
    BuildContext context,
    LedgerProvider ledger,
    ThemeData theme,
  ) {
    if (ledger.isLoading && ledger.transactions.isEmpty) {
      return const LoadingStateView(message: 'Loading monthly summary...');
    }

    if (ledger.errorMessage != null && ledger.transactions.isEmpty) {
      return ErrorStateView(
        message: ledger.errorMessage!,
        isNetworkError: ledger.isNetworkError,
        onRetry: ledger.loadAll,
      );
    }

    final summary = ledger.summary;

    return RefreshIndicator(
      onRefresh: ledger.loadAll,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          _BalanceCard(summary: summary),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Income',
                  amount: summary.totalIncome,
                  icon: Icons.arrow_downward_rounded,
                  accentColor: const Color(0xFF1B8A5A),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  label: 'Expense',
                  amount: summary.totalExpense,
                  icon: Icons.arrow_upward_rounded,
                  accentColor: theme.colorScheme.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          BudgetProgressCard(
            spentAmount: summary.totalExpense,
            budget: ledger.budget,
            onManageBudget: onOpenBudgetTab,
          ),
          const SizedBox(height: 18),
          Text(
            'Category Totals',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          if (summary.byCategory.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: EmptyStateView(
                icon: Icons.pie_chart_outline_rounded,
                title: 'No activity in ${ledger.selectedMonthLabel}',
                subtitle:
                    'Add your first income or expense to see category totals here.',
                actionLabel: 'Add Transaction',
                onAction: onAddTransaction,
              ),
            )
          else
            ...summary.byCategory.map((item) {
              final totalBase = item.type == 'income'
                  ? summary.totalIncome
                  : summary.totalExpense;
              final share =
                  totalBase > 0 ? (item.total / totalBase).clamp(0.0, 1.0) : 0.0;
              return _CategoryTotalRow(item: item, share: share);
            }),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.summary});

  final SummaryModel summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNegative = summary.balance < 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.primary.withOpacity(0.82),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Remaining Balance',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onPrimary.withOpacity(0.85),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            CurrencyFormatter.format(summary.balance),
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isNegative
                ? 'Expenses exceed income this month'
                : 'Net cashflow for ${summary.month}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onPrimary.withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.amount,
    required this.icon,
    required this.accentColor,
  });

  final String label;
  final double amount;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withOpacity(0.6),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: accentColor.withOpacity(0.14),
                  child: Icon(icon, size: 16, color: accentColor),
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              CurrencyFormatter.format(amount),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTotalRow extends StatelessWidget {
  const _CategoryTotalRow({
    required this.item,
    required this.share,
  });

  final CategoryTotalModel item;
  final double share;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = LedgerCategories.resolve(item.category, item.type);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withOpacity(0.45),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: meta.color.withOpacity(0.15),
                  child: Icon(meta.icon, size: 18, color: meta.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.category,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${item.type == 'income' ? 'Income' : 'Expense'} • ${item.count} ${item.count == 1 ? 'item' : 'items'}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      CurrencyFormatter.format(item.total),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${(share * 100).toStringAsFixed(0)}%',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: share,
                minHeight: 6,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(meta.color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
