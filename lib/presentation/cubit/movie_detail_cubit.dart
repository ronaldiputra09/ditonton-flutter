import 'package:ditonton/domain/entities/movie.dart';
import 'package:ditonton/domain/entities/movie_detail.dart';
import 'package:ditonton/domain/usecases/get_movie_detail.dart';
import 'package:ditonton/domain/usecases/get_movie_recommendations.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/usecases/get_watchlist_status.dart';
import 'package:ditonton/domain/usecases/remove_watchlist.dart';
import 'package:ditonton/domain/usecases/save_watchlist.dart';
import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MovieDetailState {
  final MovieDetail? movie;
  final RequestState movieState;
  final List<Movie> movieRecommendations;
  final RequestState recommendationState;
  final String message;
  final bool isAddedToWatchlist;
  final String watchlistMessage;

  const MovieDetailState({
    this.movie,
    this.movieState = RequestState.Empty,
    this.movieRecommendations = const [],
    this.recommendationState = RequestState.Empty,
    this.message = '',
    this.isAddedToWatchlist = false,
    this.watchlistMessage = '',
  });

  MovieDetailState copyWith({
    MovieDetail? movie,
    RequestState? movieState,
    List<Movie>? movieRecommendations,
    RequestState? recommendationState,
    String? message,
    bool? isAddedToWatchlist,
    String? watchlistMessage,
  }) => MovieDetailState(
    movie: movie ?? this.movie,
    movieState: movieState ?? this.movieState,
    movieRecommendations: movieRecommendations ?? this.movieRecommendations,
    recommendationState: recommendationState ?? this.recommendationState,
    message: message ?? this.message,
    isAddedToWatchlist: isAddedToWatchlist ?? this.isAddedToWatchlist,
    watchlistMessage: watchlistMessage ?? this.watchlistMessage,
  );
}

class MovieDetailCubit extends Cubit<MovieDetailState> {
  static const watchlistAddSuccessMessage = 'Added to Watchlist';
  static const watchlistRemoveSuccessMessage = 'Removed from Watchlist';

  final GetMovieDetail getMovieDetail;
  final GetMovieRecommendations getMovieRecommendations;
  final GetWatchListStatus getWatchListStatus;
  final SaveWatchlist saveWatchlist;
  final RemoveWatchlist removeWatchlist;

  MovieDetailCubit({
    required this.getMovieDetail,
    required this.getMovieRecommendations,
    required this.getWatchListStatus,
    required this.saveWatchlist,
    required this.removeWatchlist,
  }) : super(const MovieDetailState());

  Future<void> fetchMovieDetail(int id) async {
    emit(state.copyWith(movieState: RequestState.Loading, message: ''));
    final result = await getMovieDetail.execute(id);
    if (isClosed) return;
    await result.fold(
      (failure) async {
        emit(
          state.copyWith(
            movieState: RequestState.Error,
            message: failure.message,
          ),
        );
      },
      (movie) async {
        emit(
          state.copyWith(
            movie: movie,
            movieState: RequestState.Loaded,
            recommendationState: RequestState.Loading,
            movieRecommendations: const [],
          ),
        );
        final recommendations = await getMovieRecommendations.execute(id);
        if (isClosed) return;
        emit(
          recommendations.fold(
            (failure) => state.copyWith(
              recommendationState: RequestState.Error,
              message: failure.message,
            ),
            (movies) => state.copyWith(
              recommendationState: RequestState.Loaded,
              movieRecommendations: List.unmodifiable(movies),
            ),
          ),
        );
      },
    );
  }

  Future<void> addWatchlist(MovieDetail movie) =>
      _changeWatchlist(movie.id, () => saveWatchlist.execute(movie));

  Future<void> removeFromWatchlist(MovieDetail movie) =>
      _changeWatchlist(movie.id, () => removeWatchlist.execute(movie));

  Future<void> _changeWatchlist(
    int id,
    Future<Either<Failure, String>> Function() update,
  ) async {
    final result = await update();
    final saved = await getWatchListStatus.execute(id);
    if (isClosed) return;
    emit(
      state.copyWith(
        isAddedToWatchlist: saved,
        watchlistMessage: result.fold(
          (failure) => failure.message,
          (message) => message,
        ),
      ),
    );
  }

  Future<void> loadWatchlistStatus(int id) async {
    final saved = await getWatchListStatus.execute(id);
    if (!isClosed) emit(state.copyWith(isAddedToWatchlist: saved));
  }
}
