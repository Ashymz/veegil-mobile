import '../models/bank_transaction.dart';
import '../models/bank_user.dart';
import '../network/api_client.dart';

class AuthApi {
  AuthApi(this._client);

  final ApiClient _client;

  Future<AuthSession> signup({
    required String phoneNumber,
    required String password,
  }) async {
    final json = await _client.post(
      '/auth/signup',
      auth: false,
      body: {
        'phoneNumber': phoneNumber,
        'password': password,
      },
    );
    return AuthSession.fromJson(json);
  }

  Future<AuthSession> login({
    required String phoneNumber,
    required String password,
  }) async {
    final json = await _client.post(
      '/auth/login',
      auth: false,
      body: {
        'phoneNumber': phoneNumber,
        'password': password,
      },
    );
    return AuthSession.fromJson(json);
  }

  Future<BankUser> me() async {
    final json = await _client.get('/auth/me');
    final data = json['data'] as Map<String, dynamic>? ?? {};
    return BankUser.fromJson(data);
  }
}

class AccountApi {
  AccountApi(this._client);

  final ApiClient _client;

  Future<BankUser> me() async {
    final json = await _client.get('/accounts/me');
    final data = json['data'] as Map<String, dynamic>? ?? {};
    return BankUser.fromJson(data);
  }

  Future<List<DirectoryUser>> listAccounts({int limit = 50, int offset = 0}) async {
    final json = await _client.get(
      '/accounts/list',
      query: {
        'limit': '$limit',
        'offset': '$offset',
      },
    );
    final data = json['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(DirectoryUser.fromJson)
        .toList();
  }

  Future<MoneyMutationResult> deposit({
    required double amount,
    required String idempotencyKey,
  }) async {
    final json = await _client.post(
      '/accounts/deposit',
      body: {'amount': amount},
      idempotencyKey: idempotencyKey,
    );
    return MoneyMutationResult.deposit(json);
  }

  Future<MoneyMutationResult> withdraw({
    required double amount,
    required String idempotencyKey,
  }) async {
    final json = await _client.post(
      '/accounts/withdraw',
      body: {'amount': amount},
      idempotencyKey: idempotencyKey,
    );
    return MoneyMutationResult.withdraw(json);
  }

  Future<MoneyMutationResult> transfer({
    required String phoneNumber,
    required double amount,
    required String idempotencyKey,
  }) async {
    final json = await _client.post(
      '/accounts/transfer',
      body: {
        'phoneNumber': phoneNumber,
        'amount': amount,
      },
      idempotencyKey: idempotencyKey,
    );
    return MoneyMutationResult.transfer(json);
  }
}

class TransactionApi {
  TransactionApi(this._client);

  final ApiClient _client;

  Future<({List<BankTransaction> items, bool hasMore, int total})> list({
    int limit = 50,
    int offset = 0,
  }) async {
    final json = await _client.get(
      '/transactions',
      query: {
        'limit': '$limit',
        'offset': '$offset',
      },
    );
    final data = json['data'];
    final meta = json['meta'] as Map<String, dynamic>? ?? {};
    final items = data is List
        ? data
            .whereType<Map<String, dynamic>>()
            .map(BankTransaction.fromJson)
            .toList()
        : <BankTransaction>[];
    return (
      items: items,
      hasMore: meta['hasMore'] == true,
      total: (meta['total'] as num?)?.toInt() ?? items.length,
    );
  }
}
