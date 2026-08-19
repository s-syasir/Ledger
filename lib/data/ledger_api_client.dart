import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../models/item.dart';
import 'app_settings.dart';

/// Thrown for anything that means "couldn't reach ledger-backend at all"
/// (DNS failure, connection refused, timeout) — as opposed to a request
/// that reached the backend but got an error response.
class LedgerOfflineException implements Exception {
  @override
  String toString() => "Can't reach ledger-backend — check you're on Tailscale (or wherever it's reachable from)";
}

class LedgerApiException implements Exception {
  final String message;
  LedgerApiException(this.message);
  @override
  String toString() => message;
}

const _requestTimeout = Duration(seconds: 10);

class LedgerApiClient {
  final LedgerSettings settings;
  LedgerApiClient(this.settings);

  Uri _uri(String path) => Uri.parse('${settings.backendUrl}$path');

  Map<String, String> get _headers => {
    'Authorization': 'Bearer ${settings.token}',
    'Content-Type': 'application/json',
  };

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(_requestTimeout);
    } on SocketException {
      throw LedgerOfflineException();
    } on TimeoutException {
      throw LedgerOfflineException();
    } on http.ClientException {
      throw LedgerOfflineException();
    }
  }

  void _checkOk(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) return;
    Map<String, dynamic>? body;
    try {
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {}
    throw LedgerApiException(body?['error'] as String? ?? 'ledger-backend error ${res.statusCode}');
  }

  Future<List<Item>> getItems() async {
    final res = await _send(() => http.get(_uri('/items'), headers: _headers));
    _checkOk(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return (data['items'] as List<dynamic>).map((e) => Item.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Item> addItem({
    required String name,
    required int quantity,
    required String room,
    String area = '',
    String container = '',
  }) async {
    final res = await _send(
      () => http.post(
        _uri('/items'),
        headers: _headers,
        body: jsonEncode({'name': name, 'quantity': quantity, 'room': room, 'area': area, 'container': container}),
      ),
    );
    _checkOk(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return Item.fromJson(data['item'] as Map<String, dynamic>);
  }

  Future<Item> updateItem(String id, {String? name, int? quantity}) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (quantity != null) body['quantity'] = quantity;
    final res = await _send(() => http.patch(_uri('/items/$id'), headers: _headers, body: jsonEncode(body)));
    _checkOk(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return Item.fromJson(data['item'] as Map<String, dynamic>);
  }

  Future<void> deleteItem(String id) async {
    final res = await _send(() => http.delete(_uri('/items/$id'), headers: _headers));
    if (res.statusCode == 404) return;
    _checkOk(res);
  }

  /// The URL an `Image.network`/`NetworkImage` can hit directly - pair
  /// with [authHeaders], since the backend requires the bearer token on
  /// every request including image fetches.
  Uri photoUri(String itemId) => _uri('/items/$itemId/photo');

  Map<String, String> get authHeaders => {'Authorization': 'Bearer ${settings.token}'};

  Future<Item> uploadPhoto(String itemId, List<int> bytes, {required String filename, required String mimeType}) async {
    final request = http.MultipartRequest('POST', _uri('/items/$itemId/photo'))
      ..headers['Authorization'] = 'Bearer ${settings.token}'
      ..files.add(http.MultipartFile.fromBytes('photo', bytes, filename: filename, contentType: MediaType.parse(mimeType)));

    final res = await _send(() async {
      final streamed = await request.send().timeout(_requestTimeout);
      return http.Response.fromStream(streamed);
    });
    _checkOk(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return Item.fromJson(data['item'] as Map<String, dynamic>);
  }

  Future<void> deletePhoto(String itemId) async {
    final res = await _send(() => http.delete(_uri('/items/$itemId/photo'), headers: authHeaders));
    if (res.statusCode == 404) return;
    _checkOk(res);
  }
}
