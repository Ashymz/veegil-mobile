class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
    this.requestId,
  });

  final String message;
  final int? statusCode;
  final String? code;
  final String? requestId;

  bool get isUnauthorized => statusCode == 401;
  bool get isNetwork => statusCode == null && code == 'NETWORK_ERROR';
  bool get isTimeout => code == 'TIMEOUT';

  @override
  String toString() => message;
}

class ApiResult<T> {
  const ApiResult._({this.data, this.error});

  factory ApiResult.success(T data) => ApiResult._(data: data);
  factory ApiResult.failure(ApiException error) => ApiResult._(error: error);

  final T? data;
  final ApiException? error;

  bool get isSuccess => error == null && data != null;
}
