// lib/services/remote_http_client.dart

import 'dart:async';

import 'package:http/http.dart' as http;

import 'storage_repository.dart';

/// An [http.Client] that gives up when the server does not answer.
///
/// A closed port on the LAN does not refuse the connection: it swallows the
/// SYN, and the socket waits for the operating system timeout, which can be
/// minutes. Without a limit, "Testar ligação" and the sync looked frozen, and
/// the user had no idea whether anything was being sent.
///
/// The limit covers the connection and the response headers. A server that
/// accepts the request and then stalls is the case that matters here; a slow
/// upload of the body is left to the operating system.
class TimeoutClient extends http.BaseClient {
  TimeoutClient(this._inner, {required this.timeout});

  final http.Client _inner;
  final Duration timeout;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    try {
      return await _inner.send(request).timeout(timeout);
    } on TimeoutException {
      throw RemoteTimeoutException(timeout);
    }
  }

  @override
  void close() {
    _inner.close();
  }
}
