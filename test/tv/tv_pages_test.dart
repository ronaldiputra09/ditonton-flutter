import 'package:ditonton/tv/domain/tv_catalog.dart';
import 'package:ditonton/tv/presentation/tv_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class TestCatalog implements TvCatalog {
  static const series =
      TvSeries(id: 7, title: 'Signal', overview: 'Sinopsis seri', rating: 8.5);
  static const related =
      TvSeries(id: 9, title: 'The Next Story', overview: '', rating: 7);
  final saved = <TvSeries>[];
  bool fail = false;
  String? lastQuery;

  @override
  Future<List<TvSeries>> list(TvCategory category) async {
    if (fail) throw StateError('Offline');
    return [series];
  }

  @override
  Future<TvSeries> detail(int id) async => series;

  @override
  Future<List<TvSeries>> recommendations(int id) async => [related];

  @override
  Future<List<TvSeries>> search(String query) async {
    lastQuery = query;
    return query == 'absent' ? [] : [series];
  }

  @override
  Future<List<TvSeries>> watchlist() async => [...saved];

  @override
  Future<bool> isSaved(int id) async => saved.any((item) => item.id == id);

  @override
  Future<void> save(TvSeries item) async => saved.add(item);

  @override
  Future<void> remove(int id) async =>
      saved.removeWhere((item) => item.id == id);
}

void main() {
  testWidgets(
      'category, detail, recommendations and watchlist work through home',
      (tester) async {
    final catalog = TestCatalog();
    await tester.pumpWidget(MaterialApp(home: TvHomePage(catalog: catalog)));
    await tester.pumpAndSettle();
    expect(find.text('Sedang Tayang'), findsOneWidget);
    expect(find.text('Populer'), findsOneWidget);
    await tester.tap(find.text('Lihat semua').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Signal'));
    await tester.pumpAndSettle();
    expect(find.text('Rating 8.5 / 10'), findsOneWidget);
    expect(find.text('Sinopsis seri'), findsOneWidget);
    expect(find.text('The Next Story'), findsOneWidget);
    await tester.tap(find.text('Simpan ke watchlist'));
    await tester.pumpAndSettle();
    expect(catalog.saved.single.id, 7);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Watchlist TV'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Signal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus dari watchlist'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Watchlist TV masih kosong.'), findsOneWidget);
  });

  testWidgets('search runs through catalog and shows a meaningful empty state',
      (tester) async {
    final catalog = TestCatalog();
    await tester.pumpWidget(MaterialApp(home: TvHomePage(catalog: catalog)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cari TV Series'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), ' Signal ');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(catalog.lastQuery, 'Signal');
    expect(find.text('Signal'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'absent');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada hasil pencarian.'), findsOneWidget);
  });

  testWidgets('retry reloads a failed category', (tester) async {
    final catalog = TestCatalog()..fail = true;
    await tester.pumpWidget(MaterialApp(
      home: TvCategoryPage(catalog: catalog, category: TvCategory.topRated),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Data gagal dimuat.'), findsOneWidget);
    catalog.fail = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Signal'), findsOneWidget);
  });
}
