import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/entities/movie.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MovieCollectionState {
  final RequestState status;
  final List<Movie> movies;
  final String message;

  const MovieCollectionState({
    this.status = RequestState.Empty,
    this.movies = const [],
    this.message = '',
  });
}

abstract class MovieCollectionCubit extends Cubit<MovieCollectionState> {
  MovieCollectionCubit() : super(const MovieCollectionState());

  int _request = 0;

  Future<void> load(
    Future<Either<Failure, List<Movie>>> Function() fetch,
  ) async {
    final request = ++_request;
    emit(
      MovieCollectionState(status: RequestState.Loading, movies: state.movies),
    );
    final result = await fetch();
    if (isClosed || request != _request) return;
    emit(
      result.fold(
        (failure) => MovieCollectionState(
          status: RequestState.Error,
          movies: state.movies,
          message: failure.message,
        ),
        (movies) => MovieCollectionState(
          status: RequestState.Loaded,
          movies: List.unmodifiable(movies),
        ),
      ),
    );
  }
}
