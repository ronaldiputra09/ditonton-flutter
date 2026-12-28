import 'package:ditonton/domain/usecases/get_popular_movies.dart';
import 'movie_collection_cubit.dart';

class PopularMoviesCubit extends MovieCollectionCubit {
  final GetPopularMovies getPopularMovies;

  PopularMoviesCubit(this.getPopularMovies);

  Future<void> fetchPopularMovies() => load(getPopularMovies.execute);
}
