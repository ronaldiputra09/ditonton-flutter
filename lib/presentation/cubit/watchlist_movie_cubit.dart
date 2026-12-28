import 'package:ditonton/domain/usecases/get_watchlist_movies.dart';
import 'movie_collection_cubit.dart';

class WatchlistMovieCubit extends MovieCollectionCubit {
  final GetWatchlistMovies getWatchlistMovies;

  WatchlistMovieCubit({required this.getWatchlistMovies});

  Future<void> fetchWatchlistMovies() => load(getWatchlistMovies.execute);
}
