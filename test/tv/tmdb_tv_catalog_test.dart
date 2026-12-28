import 'dart:convert';

import 'package:ditonton/tv/data/tmdb_tv_catalog.dart';
import 'package:ditonton/tv/domain/tv_catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const series = TvSeries(id: 7, title: 'Signal', overview: 'Story', rating: 8);
  const payload = {
    'id': 7,
    'name': 'Signal',
    'overview': 'Story',
    'vote_average': 8
  };

  setUp(() => SharedPreferences.setMockInitialValues({}));

  TmdbTvCatalog catalog(MockClient client) => TmdbTvCatalog(
        client: client,
        apiKey: 'test',
        preferences: SharedPreferences.getInstance,
      );

  test('fetches all three category endpoints and parses numeric ratings',
      () async {
    final paths = <String>[];
    final repo = catalog(MockClient((request) async {
      paths.add(request.url.path);
      expect(request.url.queryParameters['api_key'], 'test');
      return http.Response(
          jsonEncode({
            'results': [payload]
          }),
          200);
    }));
    for (final category in TvCategory.values) {
      final result = (await repo.list(category)).single;
      expect(result.id, 7);
      expect(result.title, 'Signal');
      expect(result.rating, 8.0);
    }
    expect(paths, ['/3/tv/on_the_air', '/3/tv/popular', '/3/tv/top_rated']);
  });

  test('encodes user search as a query parameter and skips blank input',
      () async {
    var requests = 0;
    final repo = catalog(MockClient((request) async {
      requests++;
      expect(request.url.path, '/3/search/tv');
      expect(request.url.queryParameters['query'], 'R&D / Signal?');
      return http.Response(
          jsonEncode({
            'results': [payload]
          }),
          200);
    }));
    expect(await repo.search('   '), isEmpty);
    expect((await repo.search(' R&D / Signal? ')).single.title, 'Signal');
    expect(requests, 1);
  });

  test('loads detail and recommendations by ID', () async {
    final repo = catalog(MockClient((request) async {
      if (request.url.path == '/3/tv/7') {
        return http.Response(
            jsonEncode({...payload, 'poster_path': '/signal.jpg'}), 200);
      }
      expect(request.url.path, '/3/tv/7/recommendations');
      return http.Response(
          jsonEncode({
            'results': [payload]
          }),
          200);
    }));
    expect((await repo.detail(7)).posterPath, '/signal.jpg');
    expect((await repo.recommendations(7)).single.overview, 'Story');
  });

  test('reports HTTP errors and malformed responses', () async {
    final apiFailure =
        catalog(MockClient((_) async => http.Response('{}', 500)));
    await expectLater(
      apiFailure.detail(7),
      throwsA(isA<TvCatalogException>()
          .having((e) => e.toString(), 'message', contains('TMDB'))),
    );
    final badResponse =
        catalog(MockClient((_) async => http.Response('[]', 200)));
    await expectLater(badResponse.detail(7), throwsFormatException);
  });

  test('persists, deduplicates and removes entries across catalog instances',
      () async {
    final client =
        MockClient((_) async => throw StateError('Unexpected network request'));
    final first = catalog(client);
    expect(await first.isSaved(7), isFalse);
    await Future.wait([
      first.save(series),
      first.save(series),
      first.save(const TvSeries(id: 8, title: 'Next', overview: '', rating: 0)),
    ]);
    final reopened = catalog(client);
    expect((await reopened.watchlist()).map((item) => item.id), [8, 7]);
    expect(await reopened.isSaved(7), isTrue);
    await reopened.remove(7);
    expect(await catalog(client).isSaved(7), isFalse);
    expect((await first.watchlist()).single.title, 'Next');
  });
}
