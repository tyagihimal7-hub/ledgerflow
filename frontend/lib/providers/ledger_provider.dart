import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/budget.dart';
import '../models/summary.dart';
import '../models/transaction.dart';
import '../services/api_client.dart';
import '../services/ledger_service.dart';

class LedgerProvider extends ChangeNotifier {
  LedgerProvider({
    required LedgerService ledgerService,
    required VoidCallback onUnauthorized,
  })  : _ledgerService = ledgerService,
        _onUnauthorized = onUnauthorized {
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
  }

  final LedgerService _ledgerService;
  final VoidCallback _onUnauthorized;

  late DateTime _selectedMonth;
  List<TransactionModel> _transactions = [];
  SummaryModel? _summary;
  BudgetModel? _budget;

  String? _typeFilter;
  String? _categoryFilter;

  bool _isLoading = false;
  bool _isTransactionsLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  bool _isNetworkError = false;

  DateTime get selectedMonth => _selectedMonth;
  String get selectedMonthKey => DateFormat('yyyy-MM').format(_selectedMonth);
  String get selectedMonthLabel => DateFormat('MMMM yyyy').format(_selectedMonth);

  List<TransactionModel> get transactions => _transactions;
  SummaryModel get summary => _summary ?? SummaryModel.empty(selectedMonthKey);
  BudgetModel? get budget => _budget;

  String? get typeFilter => _typeFilter;
  String? get categoryFilter => _categoryFilter;

  bool get isLoading => _isLoading;
  bool get isTransactionsLoading => _isTransactionsLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  bool get isNetworkError => _isNetworkError;

  void resetState() {
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month, 1);
    _transactions = [];
    _summary = null;
    _budget = null;
    _typeFilter = null;
    _categoryFilter = null;
    _isLoading = false;
    _isTransactionsLoading = false;
    _isSaving = false;
    _errorMessage = null;
    _isNetworkError = false;
    notifyListeners();
  }

  Future<void> loadAll() async {
    _isLoading = true;
    _errorMessage = null;
    _isNetworkError = false;
    notifyListeners();

    try {
      final month = selectedMonthKey;
      final results = await Future.wait([
        _ledgerService.fetchSummary(month),
        _ledgerService.fetchBudget(month),
        _ledgerService.fetchTransactions(
          month: month,
          category: _categoryFilter,
          type: _typeFilter,
        ),
      ]);
      _summary = results[0] as SummaryModel;
      _budget = results[1] as BudgetModel;
      _transactions = results[2] as List<TransactionModel>;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        _onUnauthorized();
        return;
      }
      _errorMessage = e.message;
      _isNetworkError = e.isNetworkError;
    } catch (_) {
      _errorMessage = 'Failed to load your ledger data.';
      _isNetworkError = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTransactionsOnly() async {
    _isTransactionsLoading = true;
    _errorMessage = null;
    _isNetworkError = false;
    notifyListeners();

    try {
      _transactions = await _ledgerService.fetchTransactions(
        month: selectedMonthKey,
        category: _categoryFilter,
        type: _typeFilter,
      );
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        _onUnauthorized();
        return;
      }
      _errorMessage = e.message;
      _isNetworkError = e.isNetworkError;
    } catch (_) {
      _errorMessage = 'Failed to load transactions.';
    } finally {
      _isTransactionsLoading = false;
      notifyListeners();
    }
  }

  Future<void> setMonth(DateTime month) async {
    final normalized = DateTime(month.year, month.month, 1);
    if (normalized == _selectedMonth) return;
    _selectedMonth = normalized;
    await loadAll();
  }

  Future<void> previousMonth() async {
    await setMonth(DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1));
  }

  Future<void> nextMonth() async {
    await setMonth(DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1));
  }

  Future<void> setTypeFilter(String? type) async {
    final next = (_typeFilter == type) ? null : type;
    _typeFilter = next;
    await loadTransactionsOnly();
  }

  Future<void> setCategoryFilter(String? category) async {
    final next = (_categoryFilter == category) ? null : category;
    _categoryFilter = next;
    await loadTransactionsOnly();
  }

  Future<void> clearFilters() async {
    if (_typeFilter == null && _categoryFilter == null) return;
    _typeFilter = null;
    _categoryFilter = null;
    await loadTransactionsOnly();
  }

  Future<String?> saveTransaction({
    int? existingId,
    required String title,
    required double amount,
    required String type,
    required String category,
    required DateTime occurredAt,
    String? notes,
  }) async {
    _isSaving = true;
    notifyListeners();

    final payload = {
      'title': title.trim(),
      'amount': amount,
      'type': type,
      'category': category.trim(),
      'occurred_at': DateFormat('yyyy-MM-dd').format(occurredAt),
      'notes': (notes != null && notes.trim().isNotEmpty) ? notes.trim() : null,
    };

    try {
      if (existingId == null) {
        await _ledgerService.createTransaction(payload);
      } else {
        await _ledgerService.updateTransaction(existingId, payload);
      }
      // Switch selected month if the transaction belongs to another month? Keep user's month or refresh current.
      await loadAll();
      return null;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        _onUnauthorized();
      }
      return e.message;
    } catch (_) {
      return 'Unable to save transaction.';
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<String?> deleteTransaction(int id) async {
    try {
      await _ledgerService.deleteTransaction(id);
      await loadAll();
      return null;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        _onUnauthorized();
      }
      return e.message;
    } catch (_) {
      return 'Unable to delete transaction.';
    }
  }

  Future<String?> saveBudget(double limitAmount) async {
    _isSaving = true;
    notifyListeners();

    try {
      _budget = await _ledgerService.upsertBudget(
        month: selectedMonthKey,
        limitAmount: limitAmount,
      );
      return null;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        _onUnauthorized();
      }
      return e.message;
    } catch (_) {
      return 'Unable to save monthly budget.';
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
