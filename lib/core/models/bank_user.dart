class BankUser {
  const BankUser({
    required this.phoneNumber,
    required this.balance,
    this.created,
  });

  final String phoneNumber;
  final double balance;
  final DateTime? created;

  factory BankUser.fromJson(Map<String, dynamic> json) {
    return BankUser(
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      balance: _asDouble(json['balance']),
      created: _asDate(json['created']),
    );
  }

  Map<String, dynamic> toJson() => {
        'phoneNumber': phoneNumber,
        'balance': balance,
        if (created != null) 'created': created!.toIso8601String(),
      };
}

class DirectoryUser {
  const DirectoryUser({
    required this.phoneNumber,
    this.created,
  });

  final String phoneNumber;
  final DateTime? created;

  factory DirectoryUser.fromJson(Map<String, dynamic> json) {
    return DirectoryUser(
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      created: _asDate(json['created']),
    );
  }
}

class AuthSession {
  const AuthSession({
    required this.token,
    required this.user,
    this.tokenType = 'Bearer',
    this.expiresIn = 86400,
  });

  final String token;
  final String tokenType;
  final int expiresIn;
  final BankUser user;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final userJson = data['user'] as Map<String, dynamic>? ?? {};
    return AuthSession(
      token: data['token']?.toString() ?? '',
      tokenType: data['tokenType']?.toString() ?? 'Bearer',
      expiresIn: (data['expiresIn'] as num?)?.toInt() ?? 86400,
      user: BankUser.fromJson(userJson),
    );
  }
}

double _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

DateTime? _asDate(dynamic value) {
  if (value == null) return null;
  return DateTime.tryParse(value.toString());
}
