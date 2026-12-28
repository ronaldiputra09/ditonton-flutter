class TvSeries {
  const TvSeries({
    required this.id,
    required this.title,
    required this.overview,
    required this.rating,
    this.posterPath,
  });

  final int id;
  final String title;
  final String overview;
  final double rating;
  final String? posterPath;
}

enum TvCategory {
  airing('Sedang Tayang', 'on_the_air'),
  popular('Populer', 'popular'),
  topRated('Rating Tertinggi', 'top_rated');

  const TvCategory(this.title, this.endpoint);
  final String title;
  final String endpoint;
}

abstract interface class TvCatalog {
  Future<List<TvSeries>> list(TvCategory category);
  Future<List<TvSeries>> search(String query);
  Future<TvSeries> detail(int id);
  Future<List<TvSeries>> recommendations(int id);
  Future<List<TvSeries>> watchlist();
  Future<bool> isSaved(int id);
  Future<void> save(TvSeries series);
  Future<void> remove(int id);
}
