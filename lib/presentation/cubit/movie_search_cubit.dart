import 'package:ditonton/domain/usecases/search_movies.dart';
import 'movie_collection_cubit.dart';

class MovieSearchCubit extends MovieCollectionCubit {
  final SearchMovies searchMovies;

  MovieSearchCubit({required this.searchMovies});

  Future<void> fetchMovieSearch(String query) =>
      load(() => searchMovies.execute(query));
}
