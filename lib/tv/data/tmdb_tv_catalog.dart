import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/tv_catalog.dart';

class TvCatalogException implements Exception {
  const TvCatalogException(this.message);
  final String message;

  @override
  String toString() => message;
}

class TmdbTvCatalog implements TvCatalog {
  TmdbTvCatalog({
    required http.Client client,
    required String apiKey,
    required Future<SharedPreferences> Function() preferences,
  })  : _client = client,
        _apiKey = apiKey,
        _preferences = preferences;

  final http.Client _client;
  final String _apiKey;
  final Future<SharedPreferences> Function() _preferences;
  static const _watchlistKey = 'tv_watchlist_v1';
  Future<void> _writes = Future.value();

  Future<Map<String, dynamic>> _get(
    String path, {
    Map<String, String> parameters = const {},
  }) async {
    final uri = Uri.https('api.themoviedb.org', '/3/$path', {
      'api_key': _apiKey,
      ...parameters,
    });
    final response =
        await _client.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != HttpStatus.ok) {
      throw const TvCatalogException('Gagal mengambil data dari TMDB.');
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Respons katalog tidak valid.');
    }
    return decoded;
  }

  TvSeries _fromJson(Map<String, dynamic> json) => TvSeries(
        id: json['id'] as int,
        title: json['name'] as String? ?? '',
        overview: json['overview'] as String? ?? '',
        rating: (json['vote_average'] as num?)?.toDouble() ?? 0,
        posterPath: json['poster_path'] as String?,
      );

  Map<String, Object?> _toJson(TvSeries series) => {
        'id': series.id,
        'name': series.title,
        'overview': series.overview,
        'vote_average': series.rating,
        'poster_path': series.posterPath,
      };

  List<TvSeries> _results(Map<String, dynamic> data) =>
      (data['results'] as List<dynamic>)
          .map((item) => _fromJson(item as Map<String, dynamic>))
          .toList(growable: false);

  @override
  Future<List<TvSeries>> list(TvCategory category) async =>
      _results(await _get('tv/${category.endpoint}'));

  @override
  Future<List<TvSeries>> search(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return [];
    return _results(await _get('search/tv', parameters: {'query': normalized}));
  }

  @override
  Future<TvSeries> detail(int id) async => _fromJson(await _get('tv/$id'));

  @override
  Future<List<TvSeries>> recommendations(int id) async =>
      _results(await _get('tv/$id/recommendations'));

  List<TvSeries> _read(SharedPreferences prefs) =>
      (prefs.getStringList(_watchlistKey) ?? const [])
          .map((item) => _fromJson(jsonDecode(item) as Map<String, dynamic>))
          .toList();

  @override
  Future<List<TvSeries>> watchlist() async {
    await _writes;
    return _read(await _preferences());
  }

  @override
  Future<bool> isSaved(int id) async =>
      (await watchlist()).any((item) => item.id == id);

  Future<void> _update(void Function(List<TvSeries>) change) {
    final write = _writes.then((_) async {
      final prefs = await _preferences();
      final current = _read(prefs);
      change(current);
      final stored = await prefs.setStringList(
        _watchlistKey,
        current.map((item) => jsonEncode(_toJson(item))).toList(),
      );
      if (!stored) {
        await prefs.reload();
        throw const TvCatalogException('Gagal menyimpan watchlist.');
      }
    });
    _writes = write.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return write;
  }

  @override
  Future<void> save(TvSeries series) => _update((items) {
        items.removeWhere((item) => item.id == series.id);
        items.insert(0, series);
      });

  @override
  Future<void> remove(int id) =>
      _update((items) => items.removeWhere((item) => item.id == id));
}
