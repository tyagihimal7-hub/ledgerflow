import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerflow/models/budget.dart';
import 'package:ledgerflow/models/summary.dart';
import 'package:ledgerflow/models/transaction.dart';
import 'package:ledgerflow/widgets/currency_format.dart';

void main() {
  group('LedgerFlow models', () {
    test('TransactionModel parses JSON and builds payload', () {
      final tx = TransactionModel.fromJson({
        'id': 1,
        'user_id': 7,
        'title': 'Groceries',
        'amount': 45.75,
        'type': 'expense',
        'category': 'Food',
        'occurred_at': '2026-12-10',
        'notes': 'Market run',
        'created_at': '2026-12-10T12:00:00Z',
      });

      expect(tx.id, 1);
      expect(tx.isExpense, true);
      expect(tx.amount, 45.75);
      expect(tx.toPayload()['occurred_at'], '2026-12-10');
      expect(tx.toPayload()['notes'], 'Market run');
    });

    test('SummaryModel parses totals and category breakdown', () {
      final summary = SummaryModel.fromJson({
        'month': '2026-12',
        'total_income': 3000,
        'total_expense': 1200.5,
        'balance': 1799.5,
        'by_category': [
          {
            'category': 'Food',
            'type': 'expense',
            'total': 400.5,
            'count': 5,
          },
          {
            'category': 'Salary',
            'type': 'income',
            'total': 3000,
            'count': 1,
          },
        ],
      });

      expect(summary.balance, 1799.5);
      expect(summary.expenseCategories.length, 1);
      expect(summary.incomeCategories.length, 1);
    });

    test('BudgetModel handles unset and configured limits', () {
      final unset = BudgetModel.fromJson({
        'id': null,
        'user_id': 1,
        'month': '2026-12',
        'limit_amount': null,
      });
      expect(unset.isSet, false);

      final configured = BudgetModel.fromJson({
        'id': 3,
        'user_id': 1,
        'month': '2026-12',
        'limit_amount': 1500,
      });
      expect(configured.isSet, true);
      expect(configured.limitAmount, 1500.0);
    });

    test('CurrencyFormatter formats amounts in Rupees', () {
      expect(CurrencyFormatter.format(125000.5), '₹1,25,000.50');
      expect(CurrencyFormatter.formatSigned(450, 'expense'), '-₹450.00');
      expect(CurrencyFormatter.formatSigned(1000, 'income'), '+₹1,000.00');
    });
  });
}
