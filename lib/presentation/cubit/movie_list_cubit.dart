import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/usecases/get_now_playing_movies.dart';
import 'package:ditonton/domain/usecases/get_popular_movies.dart';
import 'package:ditonton/domain/usecases/get_top_rated_movies.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'movie_collection_cubit.dart';

class MovieListState {
  final MovieCollectionState nowPlaying;
  final MovieCollectionState popular;
  final MovieCollectionState topRated;

  const MovieListState({
    this.nowPlaying = const MovieCollectionState(),
    this.popular = const MovieCollectionState(),
    this.topRated = const MovieCollectionState(),
  });

  MovieListState copyWith({
    MovieCollectionState? nowPlaying,
    MovieCollectionState? popular,
    MovieCollectionState? topRated,
  }) => MovieListState(
    nowPlaying: nowPlaying ?? this.nowPlaying,
    popular: popular ?? this.popular,
    topRated: topRated ?? this.topRated,
  );
}

class MovieListCubit extends Cubit<MovieListState> {
  MovieListCubit({
    required this.getNowPlayingMovies,
    required this.getPopularMovies,
    required this.getTopRatedMovies,
  }) : super(const MovieListState());

  final GetNowPlayingMovies getNowPlayingMovies;
  final GetPopularMovies getPopularMovies;
  final GetTopRatedMovies getTopRatedMovies;

  Future<void> fetchNowPlayingMovies() => _load(
    getNowPlayingMovies.execute,
    (result) => state.copyWith(nowPlaying: result),
  );

  Future<void> fetchPopularMovies() => _load(
    getPopularMovies.execute,
    (result) => state.copyWith(popular: result),
  );

  Future<void> fetchTopRatedMovies() => _load(
    getTopRatedMovies.execute,
    (result) => state.copyWith(topRated: result),
  );

  Future<void> _load(
    Future<Either<Failure, List<Movie>>> Function() fetch,
    MovieListState Function(MovieCollectionState) update,
  ) async {
    emit(update(const MovieCollectionState(status: RequestState.Loading)));
    final result = await fetch();
    if (isClosed) return;
    emit(
      update(
        result.fold(
          (failure) => MovieCollectionState(
            status: RequestState.Error,
            message: failure.message,
          ),
          (movies) => MovieCollectionState(
            status: RequestState.Loaded,
            movies: List.unmodifiable(movies),
          ),
        ),
      ),
    );
  }
}
