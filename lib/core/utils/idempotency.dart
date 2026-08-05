import 'package:uuid/uuid.dart';

/// Stable key for a money-mutation attempt. Reuse the same key on retries
/// of the same logical operation so the API can dedupe safely.
class IdempotencyKeyStore {
  IdempotencyKeyStore();

  final _uuid = const Uuid();
  final Map<String, String> _keys = {};

  String keyFor(String operationId) {
    return _keys.putIfAbsent(operationId, _uuid.v4);
  }

  void clear(String operationId) => _keys.remove(operationId);

  String fresh() => _uuid.v4();
}
