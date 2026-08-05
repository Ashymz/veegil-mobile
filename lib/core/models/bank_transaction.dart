class BankTransaction {
  const BankTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.phoneNumber,
    required this.balance,
    required this.created,
    this.counterparty,
    this.note,
  });

  final String id;
  final String type; // credit | debit
  final double amount;
  final String phoneNumber;
  final String? counterparty;
  final double balance;
  final String? note;
  final DateTime created;

  bool get isCredit => type.toLowerCase() == 'credit';

  factory BankTransaction.fromJson(Map<String, dynamic> json) {
    return BankTransaction(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? 'debit',
      amount: _asDouble(json['amount']),
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      counterparty: json['counterparty']?.toString(),
      balance: _asDouble(json['balance']),
      note: json['note']?.toString(),
      created: DateTime.tryParse(json['created']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class MoneyMutationResult {
  const MoneyMutationResult({
    required this.balance,
    required this.amount,
    this.transaction,
    this.to,
  });

  final double balance;
  final double amount;
  final BankTransaction? transaction;
  final String? to;

  factory MoneyMutationResult.deposit(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    return MoneyMutationResult(
      amount: _asDouble(data['deposited']),
      balance: _asDouble(data['balance']),
      transaction: _txn(data['transaction']),
    );
  }

  factory MoneyMutationResult.withdraw(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    return MoneyMutationResult(
      amount: _asDouble(data['withdrawal']),
      balance: _asDouble(data['balance']),
      transaction: _txn(data['transaction']),
    );
  }

  factory MoneyMutationResult.transfer(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    return MoneyMutationResult(
      amount: _asDouble(data['sent']),
      balance: _asDouble(data['balance']),
      to: data['to']?.toString(),
      transaction: _txn(data['transaction']),
    );
  }
}

BankTransaction? _txn(dynamic raw) {
  if (raw is Map<String, dynamic>) return BankTransaction.fromJson(raw);
  return null;
}

double _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}
