import 'package:ditonton/data/datasources/tmdb_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'the pinned client rejects other hosts, plain HTTP, and other ports',
    () async {
      final client = await TmdbClient.create();
      addTearDown(client.close);
      for (final url in [
        'https://example.com/',
        'http://api.themoviedb.org/3/',
        'https://api.themoviedb.org:8443/3/',
      ]) {
        await expectLater(
          client.send(http.Request('GET', Uri.parse(url))),
          throwsArgumentError,
        );
      }
    },
  );
}
