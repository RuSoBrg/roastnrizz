import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:roast_n_rizz/backend/api_requests/api_calls.dart';
import 'package:roast_n_rizz/config/app_config.dart';

void main() {
  setUp(() {
    dotenv.loadFromString(
      envString: '''
APP_ENV=prod
CLOUDFLARE_WORKER_URL_PROD=https://roast-rizz-api.rusobrg.workers.dev
CLOUDFLARE_WORKER_URL_DEV=http://localhost:8787
''',
      isOptional: true,
    );
  });

  tearDown(() {
    GetRoastCall.clientOverride = null;
  });

  group('Worker Client Contract Tests', () {
    test('Loads worker URL from app config for prod and dev', () {
      expect(
        AppConfig.workerUrl,
        equals('https://roast-rizz-api.rusobrg.workers.dev'),
      );

      dotenv.loadFromString(
        envString: '''
APP_ENV=dev
CLOUDFLARE_WORKER_URL_DEV=http://localhost:8787
''',
        isOptional: true,
      );
      expect(AppConfig.workerUrl, equals('http://localhost:8787'));
    });

    test(
      'POST / sends Firebase JWT, optional App Check, and photo payload',
      () async {
        late http.Request capturedRequest;
        GetRoastCall.clientOverride = MockClient((request) async {
          capturedRequest = request;
          return http.Response(
            jsonEncode({'result': 'Certified roast.', 'credits': 2}),
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final response = await GetRoastCall.call(
          photoBase64: 'YWJj',
          authToken: 'firebase-jwt-token',
          appCheckToken: 'app-check-token',
          language: 'en',
          persona: 'Gordon Ramsay',
          isRizz: false,
        );

        expect(capturedRequest.method, equals('POST'));
        expect(
          capturedRequest.url.toString(),
          equals('https://roast-rizz-api.rusobrg.workers.dev'),
        );
        expect(
          capturedRequest.headers['Authorization'],
          equals('Bearer firebase-jwt-token'),
        );
        expect(
          capturedRequest.headers['X-Firebase-AppCheck'],
          equals('app-check-token'),
        );
        expect(
          capturedRequest.headers['Idempotency-Key'],
          matches(RegExp(r'^[A-Za-z0-9_-]{32}$')),
        );

        final decodedBody =
            jsonDecode(capturedRequest.body) as Map<String, dynamic>;
        expect(decodedBody, {
          'photoBase64': 'YWJj',
          'language': 'en',
          'persona': 'Gordon Ramsay',
          'isRizz': false,
        });

        expect(response.succeeded, isTrue);
        expect(response.statusCode, equals(200));
        expect(response.jsonBody?['credits'], equals(2));
        expect(
          GetRoastCall.roastText(response.jsonBody, response.bodyText),
          equals('Certified roast.'),
        );
      },
    );

    test(
      'Rejects oversized persona locally without sending HTTP request',
      () async {
        var called = false;
        GetRoastCall.clientOverride = MockClient((_) async {
          called = true;
          return http.Response('{}', 200);
        });

        final response = await GetRoastCall.call(
          photoBase64: 'YWJj',
          authToken: 'firebase-jwt-token',
          persona: 'A' * 81,
        );

        expect(called, isFalse);
        expect(response.succeeded, isFalse);
        expect(response.statusCode, equals(400));
      },
    );

    test('Rejects insecure non-localhost HTTP worker URLs', () async {
      dotenv.loadFromString(
        envString: '''
APP_ENV=prod
CLOUDFLARE_WORKER_URL_PROD=http://insecure.example.com
''',
        isOptional: true,
      );

      var called = false;
      GetRoastCall.clientOverride = MockClient((_) async {
        called = true;
        return http.Response('{}', 200);
      });

      final response = await GetRoastCall.call(
        photoBase64: 'YWJj',
        authToken: 'firebase-jwt-token',
        persona: 'Gordon Ramsay',
      );

      expect(called, isFalse);
      expect(response.statusCode, equals(503));
    });

    test('GET /sync-credits sends auth headers and parses credits', () async {
      late http.Request capturedRequest;
      GetRoastCall.clientOverride = MockClient((request) async {
        capturedRequest = request;
        return http.Response(jsonEncode({'success': true, 'credits': 3}), 200);
      });

      final response = await GetRoastCall.syncCredits(
        authToken: 'firebase-jwt-token',
        appCheckToken: 'app-check-token',
      );

      expect(capturedRequest.method, equals('GET'));
      expect(
        capturedRequest.url.toString(),
        equals('https://roast-rizz-api.rusobrg.workers.dev/sync-credits'),
      );
      expect(
        capturedRequest.headers['Authorization'],
        equals('Bearer firebase-jwt-token'),
      );
      expect(
        capturedRequest.headers['X-Firebase-AppCheck'],
        equals('app-check-token'),
      );
      expect(response.succeeded, isTrue);
      expect(response.jsonBody?['credits'], equals(3));
    });

    test('Retries once on 503 and returns subsequent 200 response', () async {
      var attempts = 0;
      final idempotencyKeys = <String?>[];
      GetRoastCall.clientOverride = MockClient((request) async {
        attempts++;
        idempotencyKeys.add(request.headers['Idempotency-Key']);
        if (attempts == 1) {
          return http.Response('{"error":"AI_ERROR"}', 503);
        }
        return http.Response('{"result":"Recovered response"}', 200);
      });

      final response = await GetRoastCall.call(
        photoBase64: 'YWJj',
        authToken: 'firebase-jwt-token',
        persona: 'Gordon Ramsay',
      );

      expect(attempts, equals(2));
      expect(idempotencyKeys.first, isNotNull);
      expect(idempotencyKeys[1], equals(idempotencyKeys.first));
      expect(response.succeeded, isTrue);
      expect(
        GetRoastCall.roastText(response.jsonBody, response.bodyText),
        equals('Recovered response'),
      );
    });

    test('roastText extracts supported keys and trims quotes cleanly', () {
      expect(
        GetRoastCall.roastText({'result': '  “Sharp burn.”  '}, ''),
        equals('Sharp burn.'),
      );
      expect(
        GetRoastCall.roastText({'text': "'Smooth rizz.'"}, ''),
        equals('Smooth rizz.'),
      );
      expect(
        GetRoastCall.roastText(null, '"Raw fallback"'),
        equals('Raw fallback'),
      );
      expect(
        GetRoastCall.roastText(null, ''),
        equals('No response generated.'),
      );
    });
  });
}
