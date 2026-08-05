import 'package:finpay/core/error/api_exception.dart';
import 'package:finpay/core/network/api_client.dart';
import 'package:finpay/core/services/bank_api.dart';
import 'package:finpay/core/utils/idempotency.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('ApiClient error fallbacks', () {
    test('maps HTTP error body to ApiException', () async {
      final client = ApiClient(
        httpClient: MockClient((request) async {
          return http.Response(
            '{"status":"error","message":"Invalid credentials","code":"INVALID_CREDENTIALS","data":null}',
            401,
          );
        }),
      );

      expect(
        () => client.post('/auth/login', auth: false, body: {'phoneNumber': '1', 'password': 'x'}),
        throwsA(
          isA<ApiException>()
              .having((e) => e.message, 'message', 'Invalid credentials')
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.code, 'code', 'INVALID_CREDENTIALS'),
        ),
      );
    });

    test('rejects protected calls without a token', () async {
      final client = ApiClient(
        httpClient: MockClient((request) async => http.Response('{}', 200)),
        tokenReader: () async => null,
      );

      expect(
        () => client.get('/auth/me'),
        throwsA(isA<ApiException>().having((e) => e.code, 'code', 'NO_TOKEN')),
      );
    });

    test('parses successful login payload', () async {
      final client = ApiClient(
        httpClient: MockClient((request) async {
          return http.Response(
            '''
            {
              "status":"success",
              "message":"Login successful",
              "data":{
                "token":"abc",
                "tokenType":"Bearer",
                "expiresIn":86400,
                "user":{"phoneNumber":"08100177435","balance":5000}
              }
            }
            ''',
            200,
          );
        }),
      );
      final session = await AuthApi(client).login(phoneNumber: '08100177435', password: 'password');
      expect(session.token, 'abc');
      expect(session.user.phoneNumber, '08100177435');
      expect(session.user.balance, 5000);
    });
  });

  group('IdempotencyKeyStore', () {
    test('reuses the same key for one attempt id', () {
      final store = IdempotencyKeyStore();
      final a = store.keyFor('deposit-1');
      final b = store.keyFor('deposit-1');
      final c = store.keyFor('deposit-2');
      expect(a, b);
      expect(a, isNot(c));
    });
  });
}
