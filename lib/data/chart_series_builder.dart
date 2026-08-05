import '../core/models/bank_transaction.dart';
import '../models/transaction_model.dart';

/// Builds chart series from real deposit / withdrawal (and transfer) history.
abstract final class ChartSeriesBuilder {
  static List<double> fromTransactions(
    List<TransactionModel> transactions, {
    required int filterIndex,
    required bool forActivity,
  }) {
    final now = DateTime.now();
    final buckets = List<double>.filled(6, 0);

    DateTime rangeStart;
    Duration step;

    if (forActivity) {
      switch (filterIndex) {
        case 0: // Weekly — last 6 days
          rangeStart = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 5));
          step = const Duration(days: 1);
        case 1: // Monthly — last 6 weeks-ish as 5-day buckets
          rangeStart = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 29));
          step = const Duration(days: 5);
        case 2: // Today — 6 hour buckets
          rangeStart = DateTime(now.year, now.month, now.day);
          step = const Duration(hours: 4);
        case 3: // Year — last 6 months
          rangeStart = DateTime(now.year, now.month - 5, 1);
          step = const Duration(days: 30);
        default:
          rangeStart = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 29));
          step = const Duration(days: 5);
      }
    } else {
      // Home: Weekly | Monthly | Today
      switch (filterIndex) {
        case 0:
          rangeStart = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 5));
          step = const Duration(days: 1);
        case 1:
          rangeStart = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 29));
          step = const Duration(days: 5);
        case 2:
          rangeStart = DateTime(now.year, now.month, now.day);
          step = const Duration(hours: 4);
        default:
          rangeStart = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 5));
          step = const Duration(days: 1);
      }
    }

    for (final t in transactions) {
      // Visualization focuses on deposits (credit) and withdrawals (debit volume).
      final value = t.amount.abs();
      if (value <= 0) continue;
      if (t.timestamp.isBefore(rangeStart)) continue;

      final index = ((t.timestamp.difference(rangeStart).inMilliseconds) / step.inMilliseconds)
          .floor()
          .clamp(0, buckets.length - 1);
      buckets[index] += value;
    }

    // Avoid a flat-zero chart when there is no data in range — keep a tiny baseline.
    if (buckets.every((v) => v == 0)) {
      return List<double>.filled(6, 1);
    }
    return buckets;
  }

  static List<double> fromBankTransactions(
    List<BankTransaction> transactions, {
    required int filterIndex,
    required bool forActivity,
  }) {
    final mapped = transactions
        .map(
          (t) => TransactionModel(
            id: t.id,
            title: t.note ?? t.type,
            amount: t.isCredit ? t.amount : -t.amount,
            timestamp: t.created.toLocal(),
            category: TransactionCategory.wallet,
          ),
        )
        .toList();
    return fromTransactions(mapped, filterIndex: filterIndex, forActivity: forActivity);
  }
}
