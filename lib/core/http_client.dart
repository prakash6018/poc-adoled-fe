import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class HttpClient {
  HttpClient({http.Client? client, this.timeout = const Duration(seconds: 10)})
      : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  Map<String, String> get _defaultHeaders => <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Future<http.Response> get(Uri uri, {Map<String, String>? headers}) async {
    return _withRetry(() {
      _log('GET', uri);
      return _client
          .get(uri, headers: {..._defaultHeaders, ...?headers})
          .timeout(timeout);
    });
  }

  Future<http.Response> post(Uri uri,
      {Map<String, String>? headers, Object? body}) async {
    _log('POST', uri, body: body);
    return _client
        .post(uri,
            headers: {..._defaultHeaders, ...?headers},
            body: body is String ? body : jsonEncode(body))
        .timeout(timeout);
  }

  Future<T> _withRetry<T>(Future<T> Function() fn) async {
    try {
      return await fn();
    } on TimeoutException catch (_) {
      // retry once
      return await fn();
    } on http.ClientException catch (_) {
      // retry once
      return await fn();
    }
  }

  void close() {
    _client.close();
  }

  void _log(String method, Uri uri, {Object? body}) {
    // Basic logging
    // ignore: avoid_print
    print('[HTTP] $method ${uri.toString()}${body != null ? ' body=$body' : ''}');
  }
}


