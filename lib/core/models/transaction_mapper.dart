import '../../models/transaction_model.dart';
import 'bank_transaction.dart';

extension BankTransactionMapper on BankTransaction {
  TransactionModel toUiModel() {
    final note = (this.note ?? '').toLowerCase();
    final peer = counterparty?.trim();
    final title = _titleFor(note, peer);
    final signedAmount = isCredit ? amount : -amount;

    return TransactionModel(
      id: id,
      title: title,
      amount: signedAmount,
      timestamp: created.toLocal(),
      category: _categoryFor(note),
      merchant: peer?.isNotEmpty == true ? peer! : _merchantFor(note),
      referenceId: id,
      status: 'Completed',
      channel: 'Veegil Bank',
      notes: this.note ?? '',
    );
  }

  String _titleFor(String note, String? peer) {
    if (note.contains('transfer') && peer != null && peer.isNotEmpty) {
      return isCredit ? 'Transfer from $peer' : 'Transfer to $peer';
    }
    if (note.contains('deposit')) return 'Deposit';
    if (note.contains('withdraw')) return 'Withdrawal';
    if (note.contains('transfer')) return isCredit ? 'Incoming transfer' : 'Outgoing transfer';
    return isCredit ? 'Credit' : 'Debit';
  }

  String _merchantFor(String note) {
    if (note.contains('deposit')) return 'Wallet top-up';
    if (note.contains('withdraw')) return 'Cash out';
    return 'Veegil Bank';
  }

  TransactionCategory _categoryFor(String note) {
    if (note.contains('deposit') || note.contains('withdraw')) {
      return TransactionCategory.wallet;
    }
    if (note.contains('transfer')) return TransactionCategory.banking;
    return TransactionCategory.other;
  }
}
