import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../error/app_exception.dart';

/// Thin wrapper around [http.Client] that performs JSON GET requests and maps
/// every failure to an [AppException].
class ApiClient {
  ApiClient(
    this._client, {
    this.timeout = const Duration(seconds: 15),
  });

  final http.Client _client;
  final Duration timeout;

  Future<Map<String, dynamic>> getJson(
    Uri uri, {
    Map<String, String>? headers,
  }) async {
    final decoded = await _getDecoded(uri, headers);
    if (decoded is! Map<String, dynamic>) {
      throw const ParseException('Expected a JSON object at the top level');
    }
    return decoded;
  }

  /// For endpoints that answer with a JSON array, such as Open-Meteo when
  /// asked about several places at once.
  Future<List<dynamic>> getJsonList(
    Uri uri, {
    Map<String, String>? headers,
  }) async {
    final decoded = await _getDecoded(uri, headers);
    if (decoded is! List<dynamic>) {
      throw const ParseException('Expected a JSON array at the top level');
    }
    return decoded;
  }

  Future<Object?> _getDecoded(Uri uri, Map<String, String>? headers) async {
    final http.Response response;
    try {
      response = await _client.get(uri, headers: headers).timeout(timeout);
    } on TimeoutException catch (e) {
      throw NetworkException('Request to ${uri.host} timed out', cause: e);
    } on http.ClientException catch (e) {
      throw NetworkException('Could not reach ${uri.host}', cause: e);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ServerException(
        _errorReason(response.body) ??
            'Request failed with status ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }

    try {
      return jsonDecode(response.body);
    } on FormatException catch (e) {
      throw ParseException('Response body is not valid JSON', cause: e);
    }
  }

  /// Open-Meteo reports errors as `{"error": true, "reason": "..."}`.
  String? _errorReason(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['reason'] is String) {
        return decoded['reason'] as String;
      }
    } on FormatException {
      // Not JSON: fall back to the generic message.
    }
    return null;
  }
}

/// Runs [parse] and converts the errors that malformed JSON produces
/// (failed casts, missing keys, bad number/date formats) into a
/// [ParseException].
T parseOrThrow<T>(T Function() parse, {required String what}) {
  try {
    return parse();
  } on AppException {
    rethrow;
  } on TypeError catch (e) {
    throw ParseException('Unexpected shape for $what', cause: e);
  } on FormatException catch (e) {
    throw ParseException('Invalid value in $what', cause: e);
  }
}
