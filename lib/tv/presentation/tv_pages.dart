import 'package:flutter/material.dart';

import '../domain/tv_catalog.dart';

class TvHomePage extends StatelessWidget {
  const TvHomePage({super.key, required this.catalog});
  final TvCatalog catalog;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('TV Series'),
      actions: [
        IconButton(
          tooltip: 'Cari TV Series',
          icon: const Icon(Icons.search),
          onPressed: () => _open(context, TvSearchPage(catalog: catalog)),
        ),
        IconButton(
          tooltip: 'Watchlist TV',
          icon: const Icon(Icons.bookmarks_outlined),
          onPressed: () => _open(context, TvWatchlistPage(catalog: catalog)),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        for (final category in TvCategory.values)
          _CategorySection(catalog: catalog, category: category),
      ],
    ),
  );
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({required this.catalog, required this.category});
  final TvCatalog catalog;
  final TvCategory category;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                category.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            TextButton(
              onPressed:
                  () => _open(
                    context,
                    TvCategoryPage(catalog: catalog, category: category),
                  ),
              child: const Text('Lihat semua'),
            ),
          ],
        ),
        SizedBox(
          height: 210,
          child: _AsyncPanel<List<TvSeries>>(
            load: () => catalog.list(category),
            content:
                (context, items) =>
                    items.isEmpty
                        ? const Center(child: Text('Belum ada TV Series.'))
                        : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: items.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return SizedBox(
                              width: 112,
                              child: InkWell(
                                onTap: () => _detail(context, catalog, item),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: 112,
                                      height: 162,
                                      child: _Poster(series: item),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      item.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
          ),
        ),
      ],
    ),
  );
}

class TvCategoryPage extends StatelessWidget {
  const TvCategoryPage({
    super.key,
    required this.catalog,
    required this.category,
  });
  final TvCatalog catalog;
  final TvCategory category;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(category.title)),
    body: _AsyncPanel<List<TvSeries>>(
      load: () => catalog.list(category),
      content: (context, items) => _TvList(catalog: catalog, items: items),
    ),
  );
}

class TvSearchPage extends StatefulWidget {
  const TvSearchPage({super.key, required this.catalog});
  final TvCatalog catalog;

  @override
  State<TvSearchPage> createState() => _TvSearchPageState();
}

class _TvSearchPageState extends State<TvSearchPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cari TV Series')),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            autofocus: true,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Masukkan judul TV Series',
            ),
            onSubmitted: (value) => setState(() => _query = value.trim()),
          ),
        ),
        Expanded(
          child:
              _query.isEmpty
                  ? const Center(child: Text('Ketik judul, lalu tekan Cari.'))
                  : _AsyncPanel<List<TvSeries>>(
                    key: ValueKey(_query),
                    load: () => widget.catalog.search(_query),
                    content:
                        (context, items) => _TvList(
                          catalog: widget.catalog,
                          items: items,
                          emptyMessage: 'Tidak ada hasil pencarian.',
                        ),
                  ),
        ),
      ],
    ),
  );
}

class TvDetailPage extends StatefulWidget {
  const TvDetailPage({super.key, required this.catalog, required this.id});
  final TvCatalog catalog;
  final int id;

  @override
  State<TvDetailPage> createState() => _TvDetailPageState();
}

class _TvDetailPageState extends State<TvDetailPage> {
  bool? _saved;
  bool _saving = false;

  Future<TvSeries> _load() async {
    final item = await widget.catalog.detail(widget.id);
    final saved = await widget.catalog.isSaved(item.id);
    if (mounted) setState(() => _saved = saved);
    return item;
  }

  Future<void> _toggle(TvSeries item) async {
    if (_saving || _saved == null) return;
    final add = !_saved!;
    setState(() => _saving = true);
    try {
      if (add) {
        await widget.catalog.save(item);
      } else {
        await widget.catalog.remove(item.id);
      }
      if (!mounted) return;
      setState(() => _saved = add);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            add ? 'Ditambahkan ke watchlist.' : 'Dihapus dari watchlist.',
          ),
        ),
      );
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perubahan watchlist gagal disimpan.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail TV Series')),
    body: _AsyncPanel<TvSeries>(
      load: _load,
      content:
          (context, item) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Align(
                child: SizedBox(
                  width: 180,
                  height: 260,
                  child: _Poster(series: item),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                item.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text('Rating ${item.rating.toStringAsFixed(1)} / 10'),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed:
                    _saving || _saved == null ? null : () => _toggle(item),
                icon: Icon(
                  _saved == true ? Icons.bookmark : Icons.bookmark_add_outlined,
                ),
                label: Text(
                  _saved == true
                      ? 'Hapus dari watchlist'
                      : 'Simpan ke watchlist',
                ),
              ),
              const SizedBox(height: 16),
              Text('Sinopsis', style: Theme.of(context).textTheme.titleLarge),
              Text(
                item.overview.isEmpty
                    ? 'Sinopsis belum tersedia.'
                    : item.overview,
              ),
              const SizedBox(height: 24),
              Text(
                'Rekomendasi',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              _AsyncPanel<List<TvSeries>>(
                load: () => widget.catalog.recommendations(item.id),
                content:
                    (context, items) =>
                        items.isEmpty
                            ? const Text('Belum ada rekomendasi.')
                            : Column(
                              children:
                                  items
                                      .map(
                                        (series) => _TvTile(
                                          catalog: widget.catalog,
                                          series: series,
                                        ),
                                      )
                                      .toList(),
                            ),
              ),
            ],
          ),
    ),
  );
}

class TvWatchlistPage extends StatefulWidget {
  const TvWatchlistPage({super.key, required this.catalog});
  final TvCatalog catalog;

  @override
  State<TvWatchlistPage> createState() => _TvWatchlistPageState();
}

class _TvWatchlistPageState extends State<TvWatchlistPage> {
  int _revision = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Watchlist TV')),
    body: _AsyncPanel<List<TvSeries>>(
      key: ValueKey(_revision),
      load: widget.catalog.watchlist,
      content:
          (context, items) => _TvList(
            catalog: widget.catalog,
            items: items,
            emptyMessage: 'Watchlist TV masih kosong.',
            onReturn: () {
              if (mounted) setState(() => _revision++);
            },
          ),
    ),
  );
}

class _TvList extends StatelessWidget {
  const _TvList({
    required this.catalog,
    required this.items,
    this.emptyMessage = 'Belum ada TV Series.',
    this.onReturn,
  });
  final TvCatalog catalog;
  final List<TvSeries> items;
  final String emptyMessage;
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) =>
      items.isEmpty
          ? Center(child: Text(emptyMessage))
          : ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: items.length,
            itemBuilder:
                (context, index) => _TvTile(
                  catalog: catalog,
                  series: items[index],
                  onReturn: onReturn,
                ),
          );
}

class _TvTile extends StatelessWidget {
  const _TvTile({required this.catalog, required this.series, this.onReturn});
  final TvCatalog catalog;
  final TvSeries series;
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: SizedBox(width: 42, height: 56, child: _Poster(series: series)),
    title: Text(series.title),
    subtitle: Text(
      series.overview,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: const Icon(Icons.chevron_right),
    onTap: () async {
      await _detail(context, catalog, series);
      onReturn?.call();
    },
  );
}

class _Poster extends StatelessWidget {
  const _Poster({required this.series});
  final TvSeries series;

  @override
  Widget build(BuildContext context) {
    const placeholder = ColoredBox(
      color: Color(0xFF252B32),
      child: Center(child: Icon(Icons.tv)),
    );
    final path = series.posterPath;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child:
          path == null || !path.startsWith('/')
              ? placeholder
              : Image.network(
                'https://image.tmdb.org/t/p/w342$path',
                fit: BoxFit.cover,
                semanticLabel: 'Poster ${series.title}',
                errorBuilder: (_, _, _) => placeholder,
              ),
    );
  }
}

class _AsyncPanel<T> extends StatefulWidget {
  const _AsyncPanel({super.key, required this.load, required this.content});
  final Future<T> Function() load;
  final Widget Function(BuildContext, T) content;

  @override
  State<_AsyncPanel<T>> createState() => _AsyncPanelState<T>();
}

class _AsyncPanelState<T> extends State<_AsyncPanel<T>> {
  late Future<T> _result = widget.load();

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: _result,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Data gagal dimuat.'),
              TextButton(
                onPressed: () {
                  final result = widget.load();
                  setState(() {
                    _result = result;
                  });
                },
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        );
      }
      return widget.content(context, snapshot.data as T);
    },
  );
}

Future<void> _open(BuildContext context, Widget page) =>
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => page));

Future<void> _detail(BuildContext context, TvCatalog catalog, TvSeries item) =>
    _open(context, TvDetailPage(catalog: catalog, id: item.id));
