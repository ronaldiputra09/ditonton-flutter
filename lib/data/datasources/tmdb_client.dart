import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// Only the Amazon trust anchor currently used by TMDB can authenticate the
/// API. Dart still verifies the TLS chain, certificate dates and hostname.
class TmdbClient extends http.BaseClient {
  static const host = 'api.themoviedb.org';
  static const certificateAsset = 'assets/certificates/amazon-root-ca-1.pem';
  final http.Client _client;

  TmdbClient._(this._client);

  static Future<TmdbClient> create() async {
    final pem = await rootBundle.loadString(certificateAsset);
    final context = SecurityContext(withTrustedRoots: false)
      ..setTrustedCertificatesBytes(
        Platform.isIOS
            ? base64Decode(pem.replaceAll(RegExp(r'-----[^-]+-----|\s+'), ''))
            : utf8.encode(pem),
      );
    final transport = HttpClient(context: context)
      ..connectionTimeout = const Duration(seconds: 15);
    return TmdbClient._(IOClient(transport));
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final uri = request.url;
    if (uri.scheme != 'https' || uri.host != host || uri.port != 443) {
      throw ArgumentError('Only the TMDB HTTPS API is supported.');
    }
    request.followRedirects = false;
    try {
      return await _client.send(request);
    } on TlsException {
      throw const SocketException('Tidak dapat memverifikasi sertifikat TMDB.');
    }
  }

  @override
  void close() => _client.close();
}
