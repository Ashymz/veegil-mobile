import 'package:flutter/foundation.dart';

import '../core/error/api_exception.dart';
import '../core/models/bank_transaction.dart';
import '../core/models/bank_user.dart';
import '../core/models/transaction_mapper.dart';
import '../core/network/api_client.dart';
import '../core/services/bank_api.dart';
import '../core/utils/idempotency.dart';
import '../data/mock_data.dart';
import '../models/payment_card_model.dart';
import '../models/transaction_model.dart';

export '../core/models/bank_transaction.dart' show MoneyMutationResult;
export '../core/models/bank_user.dart' show DirectoryUser;

class WalletProvider extends ChangeNotifier {
  WalletProvider();

  AccountApi? _accounts;
  TransactionApi? _transactionsApi;
  final IdempotencyKeyStore _idempotency = IdempotencyKeyStore();

  double _balance = 0;
  List<TransactionModel> _transactions = const [];
  List<DirectoryUser> _directory = const [];
  List<PaymentCardModel> _cards = mockCards();
  CardKind _activeCardKind = CardKind.physical;

  bool _loading = false;
  bool _mutating = false;
  String? _error;
  bool _bound = false;
  Future<void>? _refreshInFlight;

  double get balance => _balance;
  bool get isLoading => _loading;
  bool get isMutating => _mutating;
  String? get error => _error;
  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  List<DirectoryUser> get directory => List.unmodifiable(_directory);
  List<PaymentCardModel> get cards => List.unmodifiable(_cards);
  CardKind get activeCardKind => _activeCardKind;

  List<TransactionModel> get transactionsSorted {
    final list = List<TransactionModel>.from(_transactions);
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  double get totalSpending {
    return _transactions.where((t) => t.amount < 0).fold<double>(0, (s, t) => s + t.amount.abs());
  }

  List<TransactionModel> transactionsForHomeFilter(int tab) {
    final now = DateTime.now();
    final list = transactionsSorted;
    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;
    switch (tab) {
      case 0:
        final todayStart = DateTime(now.year, now.month, now.day);
        final start = todayStart.subtract(const Duration(days: 7));
        return list.where((t) => !t.timestamp.isBefore(start)).toList();
      case 1:
        return list.where((t) => t.timestamp.year == now.year && t.timestamp.month == now.month).toList();
      case 2:
        return list.where((t) => sameDay(t.timestamp, now)).toList();
      default:
        return list;
    }
  }

  List<PaymentCardModel> cardsForKind(CardKind kind) =>
      _cards.where((c) => c.kind == kind).toList();

  PaymentCardModel? primaryCardForActiveKind() {
    final list = cardsForKind(_activeCardKind);
    return list.isEmpty ? null : list.first;
  }

  void bindClient(ApiClient client) {
    if (_bound && identical(_accounts?.runtimeType, AccountApi)) {
      // Re-bind APIs to the shared authenticated client.
    }
    _accounts = AccountApi(client);
    _transactionsApi = TransactionApi(client);
    _bound = true;
  }

  void setActiveCardKind(CardKind kind) {
    if (_activeCardKind == kind) return;
    _activeCardKind = kind;
    notifyListeners();
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  void reset() {
    _balance = 0;
    _transactions = const [];
    _directory = const [];
    _error = null;
    _loading = false;
    _mutating = false;
    _refreshInFlight = null;
    notifyListeners();
  }

  /// Seed cached balance so the home shell is usable while a refresh is in flight.
  void seedBalance(double balance) {
    if (_balance == balance) return;
    _balance = balance;
    notifyListeners();
  }

  Future<void> refresh({bool silent = false}) {
    final existing = _refreshInFlight;
    if (existing != null) return existing;

    late final Future<void> future;
    future = _refresh(silent: silent).whenComplete(() {
      if (identical(_refreshInFlight, future)) {
        _refreshInFlight = null;
      }
    });
    _refreshInFlight = future;
    return future;
  }

  Future<void> _refresh({required bool silent}) async {
    if (_accounts == null || _transactionsApi == null) {
      _error = 'Wallet is not connected. Please sign in again.';
      _loading = false;
      notifyListeners();
      return;
    }
    if (!silent) {
      _loading = true;
      _error = null;
      notifyListeners();
    }

    try {
      // Isolate failures so one timed-out endpoint does not discard the others.
      final settled = await Future.wait([
        _capture(() => _accounts!.me()),
        _capture(() => _transactionsApi!.list(limit: 100, offset: 0)),
        _capture(() => _accounts!.listAccounts(limit: 100, offset: 0)),
      ]);

      final meResult = settled[0] as _Captured<BankUser>;
      final txResult =
          settled[1] as _Captured<({List<BankTransaction> items, bool hasMore, int total})>;
      final dirResult = settled[2] as _Captured<List<DirectoryUser>>;

      ApiException? unauthorized;
      for (final err in [meResult.error, txResult.error, dirResult.error]) {
        if (err is ApiException && err.isUnauthorized) {
          unauthorized = err;
          break;
        }
      }
      if (unauthorized != null) {
        _error = unauthorized.message;
        return;
      }

      if (meResult.value != null) {
        _balance = meResult.value!.balance;
      }
      if (txResult.value != null) {
        _transactions = txResult.value!.items.map((t) => t.toUiModel()).toList();
      }
      if (dirResult.value != null) {
        _directory = dirResult.value!;
      }

      final firstError = meResult.error ?? txResult.error ?? dirResult.error;
      if (firstError != null) {
        _error = firstError is ApiException
            ? firstError.message
            : 'Could not load wallet data. Pull to refresh or try again.';
      } else {
        _error = null;
      }
    } catch (_) {
      _error = 'Could not load wallet data. Pull to refresh or try again.';
    } finally {
      _loading = false;
      _mutating = false;
      notifyListeners();
    }
  }

  Future<_Captured<T>> _capture<T>(Future<T> Function() call) async {
    try {
      return _Captured.value(await call());
    } catch (e) {
      return _Captured.error(e);
    }
  }

  Future<MoneyMutationResult?> deposit({
    required double amount,
    required String attemptId,
  }) {
    return _mutate(
      attemptId: attemptId,
      call: (key) => _accounts!.deposit(amount: amount, idempotencyKey: key),
    );
  }

  Future<MoneyMutationResult?> withdraw({
    required double amount,
    required String attemptId,
  }) {
    return _mutate(
      attemptId: attemptId,
      call: (key) => _accounts!.withdraw(amount: amount, idempotencyKey: key),
    );
  }

  Future<MoneyMutationResult?> transfer({
    required String phoneNumber,
    required double amount,
    required String attemptId,
  }) {
    return _mutate(
      attemptId: attemptId,
      call: (key) => _accounts!.transfer(
        phoneNumber: phoneNumber,
        amount: amount,
        idempotencyKey: key,
      ),
    );
  }

  Future<MoneyMutationResult?> _mutate({
    required String attemptId,
    required Future<MoneyMutationResult> Function(String key) call,
  }) async {
    if (_accounts == null) {
      _error = 'Wallet is not connected. Please sign in again.';
      notifyListeners();
      return null;
    }
    _mutating = true;
    _error = null;
    notifyListeners();

    final key = _idempotency.keyFor(attemptId);
    try {
      final result = await call(key);
      _balance = result.balance;
      if (result.transaction != null) {
        final ui = result.transaction!.toUiModel();
        _transactions = [ui, ..._transactions.where((t) => t.id != ui.id)];
      } else {
        // Fallback refresh if mutation response omitted transaction body.
        await refresh(silent: true);
      }
      _idempotency.clear(attemptId);
      return result;
    } on ApiException catch (e) {
      // Keep idempotency key so a user retry of the same attempt is stable.
      _error = e.message;
      return null;
    } catch (_) {
      _error = 'Transaction failed. Please try again.';
      return null;
    } finally {
      _mutating = false;
      notifyListeners();
    }
  }

  // --- Legacy helpers kept for non-API demo screens (bills/donations). ---

  String newReferenceId() => 'FP${DateTime.now().millisecondsSinceEpoch}';

  void addTransaction(TransactionModel t) {
    _transactions = [t, ..._transactions];
    notifyListeners();
  }

  void adjustBalance(double delta) {
    _balance += delta;
    notifyListeners();
  }

  String recordSpend({
    required double amount,
    required String title,
    required TransactionCategory category,
    String merchant = '',
    String notes = '',
    String channel = 'Veegil Wallet',
  }) {
    if (amount <= 0) return '';
    final ref = newReferenceId();
    _balance -= amount;
    _transactions = [
      TransactionModel(
        id: ref,
        title: title,
        amount: -amount,
        timestamp: DateTime.now(),
        category: category,
        merchant: merchant,
        referenceId: ref,
        channel: channel,
        notes: notes,
      ),
      ..._transactions,
    ];
    notifyListeners();
    return ref;
  }

  String recordReceive({
    required double amount,
    required String title,
    required TransactionCategory category,
    String merchant = '',
    String notes = '',
    String channel = 'Veegil Wallet',
  }) {
    if (amount <= 0) return '';
    final ref = newReferenceId();
    _balance += amount;
    _transactions = [
      TransactionModel(
        id: ref,
        title: title,
        amount: amount,
        timestamp: DateTime.now(),
        category: category,
        merchant: merchant,
        referenceId: ref,
        channel: channel,
        notes: notes,
      ),
      ..._transactions,
    ];
    notifyListeners();
    return ref;
  }
}

class _Captured<T> {
  const _Captured._({this.value, this.error});

  factory _Captured.value(T value) => _Captured._(value: value);
  factory _Captured.error(Object error) => _Captured._(error: error);

  final T? value;
  final Object? error;
}
