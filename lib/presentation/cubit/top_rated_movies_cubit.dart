import 'package:ditonton/domain/usecases/get_top_rated_movies.dart';
import 'movie_collection_cubit.dart';

class TopRatedMoviesCubit extends MovieCollectionCubit {
  final GetTopRatedMovies getTopRatedMovies;

  TopRatedMoviesCubit({required this.getTopRatedMovies});

  Future<void> fetchTopRatedMovies() => load(getTopRatedMovies.execute);
}
