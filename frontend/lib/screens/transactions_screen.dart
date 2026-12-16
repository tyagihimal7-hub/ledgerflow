import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/categories.dart';
import '../models/transaction.dart';
import '../providers/ledger_provider.dart';
import '../widgets/month_selector.dart';
import '../widgets/state_views.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_form_screen.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({
    super.key,
    required this.onAddTransaction,
  });

  final VoidCallback onAddTransaction;

  Future<void> _editTransaction(
    BuildContext context,
    TransactionModel transaction,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TransactionFormScreen(existingTransaction: transaction),
      ),
    );
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    TransactionModel transaction,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: Text(
          'Are you sure you want to delete "${transaction.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final error = await context
        .read<LedgerProvider>()
        .deleteTransaction(transaction.id);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ledger = context.watch<LedgerProvider>();

    final categoryOptions = <String>{
      ...LedgerCategories.allCategoryNames(),
      ...ledger.summary.byCategory.map((c) => c.category),
    }.toList();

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
        // Type filter chips
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              FilterChip(
                label: const Text('All'),
                selected: ledger.typeFilter == null,
                onSelected: (_) => ledger.setTypeFilter(null),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Expenses'),
                selected: ledger.typeFilter == 'expense',
                onSelected: (_) => ledger.setTypeFilter('expense'),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Income'),
                selected: ledger.typeFilter == 'income',
                onSelected: (_) => ledger.setTypeFilter('income'),
              ),
              if (ledger.typeFilter != null || ledger.categoryFilter != null) ...[
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.clear_rounded, size: 16),
                  label: const Text('Clear Filters'),
                  onPressed: ledger.clearFilters,
                ),
              ],
            ],
          ),
        ),
        // Category filter chips
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categoryOptions.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = categoryOptions[index];
              final selected = ledger.categoryFilter?.toLowerCase() ==
                  cat.toLowerCase();
              return FilterChip(
                label: Text(cat),
                selected: selected,
                onSelected: (_) => ledger.setCategoryFilter(cat),
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: _buildList(context, ledger),
        ),
      ],
    );
  }

  Widget _buildList(BuildContext context, LedgerProvider ledger) {
    if ((ledger.isLoading || ledger.isTransactionsLoading) &&
        ledger.transactions.isEmpty) {
      return const LoadingStateView(message: 'Loading transactions...');
    }

    if (ledger.errorMessage != null && ledger.transactions.isEmpty) {
      return ErrorStateView(
        message: ledger.errorMessage!,
        isNetworkError: ledger.isNetworkError,
        onRetry: ledger.loadAll,
      );
    }

    if (ledger.transactions.isEmpty) {
      final hasFilters =
          ledger.typeFilter != null || ledger.categoryFilter != null;
      return RefreshIndicator(
        onRefresh: ledger.loadAll,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 64),
            EmptyStateView(
              icon: hasFilters
                  ? Icons.filter_list_off_rounded
                  : Icons.receipt_long_rounded,
              title: hasFilters
                  ? 'No matching transactions'
                  : 'No transactions in ${ledger.selectedMonthLabel}',
              subtitle: hasFilters
                  ? 'Try clearing or changing your active filters.'
                  : 'Tap Add Transaction to record an expense or income.',
              actionLabel: hasFilters ? 'Clear Filters' : 'Add Transaction',
              onAction: hasFilters ? ledger.clearFilters : onAddTransaction,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: ledger.loadAll,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        itemCount: ledger.transactions.length,
        itemBuilder: (context, index) {
          final tx = ledger.transactions[index];
          return TransactionTile(
            transaction: tx,
            onEdit: () => _editTransaction(context, tx),
            onDelete: () => _confirmAndDelete(context, tx),
          );
        },
      ),
    );
  }
}
