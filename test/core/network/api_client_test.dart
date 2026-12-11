import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_app/core/error/app_exception.dart';
import 'package:weather_app/core/network/api_client.dart';

void main() {
  final uri = Uri.https('api.example.com', '/data');

  ApiClient clientReturning(String body, int status) =>
      ApiClient(MockClient((_) async => http.Response(body, status)));

  group('ApiClient.getJson', () {
    test('returns the decoded JSON object on 200', () async {
      final json = await clientReturning('{"a": 1}', 200).getJson(uri);
      expect(json, {'a': 1});
    });

    test('throws ServerException with the API reason on non-2xx', () async {
      final call = clientReturning(
        '{"error": true, "reason": "Invalid timezone"}',
        400,
      ).getJson(uri);

      await expectLater(
        call,
        throwsA(isA<ServerException>()
            .having((e) => e.statusCode, 'statusCode', 400)
            .having((e) => e.message, 'message', 'Invalid timezone')),
      );
    });

    test('throws ServerException with a generic message for non-JSON errors',
        () async {
      await expectLater(
        clientReturning('<html>Bad gateway</html>', 502).getJson(uri),
        throwsA(isA<ServerException>()
            .having((e) => e.statusCode, 'statusCode', 502)),
      );
    });

    test('throws ParseException for invalid JSON', () async {
      await expectLater(
        clientReturning('not json', 200).getJson(uri),
        throwsA(isA<ParseException>()),
      );
    });

    test('throws ParseException when the top level is not an object', () async {
      await expectLater(
        clientReturning('[1, 2]', 200).getJson(uri),
        throwsA(isA<ParseException>()),
      );
    });

    test('throws NetworkException when the connection fails', () async {
      final client = ApiClient(
        MockClient((_) => throw http.ClientException('Connection refused')),
      );
      await expectLater(client.getJson(uri), throwsA(isA<NetworkException>()));
    });

    test('throws NetworkException on timeout', () async {
      final never = Completer<http.Response>();
      final client = ApiClient(
        MockClient((_) => never.future),
        timeout: const Duration(milliseconds: 10),
      );
      await expectLater(client.getJson(uri), throwsA(isA<NetworkException>()));
    });
  });

  group('parseOrThrow', () {
    test('returns the parsed value', () {
      expect(parseOrThrow(() => 42, what: 'x'), 42);
    });

    test('converts TypeError into ParseException', () {
      final Object value = 'text';
      expect(
        () => parseOrThrow(() => value as int, what: 'x'),
        throwsA(isA<ParseException>()),
      );
    });

    test('converts FormatException into ParseException', () {
      expect(
        () => parseOrThrow(() => DateTime.parse('nope'), what: 'x'),
        throwsA(isA<ParseException>()),
      );
    });

    test('lets AppExceptions through unchanged', () {
      expect(
        () => parseOrThrow(
          () => throw const ServerException('boom'),
          what: 'x',
        ),
        throwsA(isA<ServerException>()),
      );
    });
  });
}
