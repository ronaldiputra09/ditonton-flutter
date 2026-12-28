import 'package:ditonton/presentation/cubit/movie_collection_cubit.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/presentation/pages/popular_movies_page.dart';
import 'package:ditonton/presentation/cubit/popular_movies_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../provider/popular_movies_notifier_test.mocks.dart';

void main() {
  late _StubPopularMoviesCubit cubit;

  setUp(() {
    cubit = _StubPopularMoviesCubit();
  });
  tearDown(() => cubit.close());

  Widget _makeTestableWidget(Widget body) {
    return BlocProvider<PopularMoviesCubit>.value(
      value: cubit,
      child: MaterialApp(home: body),
    );
  }

  testWidgets('Page should display center progress bar when loading', (
    WidgetTester tester,
  ) async {
    cubit.currentState = const MovieCollectionState(
      status: RequestState.Loading,
    );

    final progressBarFinder = find.byType(CircularProgressIndicator);
    final centerFinder = find.byType(Center);

    await tester.pumpWidget(_makeTestableWidget(PopularMoviesPage()));

    expect(centerFinder, findsOneWidget);
    expect(progressBarFinder, findsOneWidget);
  });

  testWidgets('Page should display ListView when data is loaded', (
    WidgetTester tester,
  ) async {
    cubit.currentState = const MovieCollectionState(
      status: RequestState.Loaded,
    );

    final listViewFinder = find.byType(ListView);

    await tester.pumpWidget(_makeTestableWidget(PopularMoviesPage()));

    expect(listViewFinder, findsOneWidget);
  });

  testWidgets('Page should display text with message when Error', (
    WidgetTester tester,
  ) async {
    cubit.currentState = const MovieCollectionState(
      status: RequestState.Error,
      message: 'Error message',
    );

    final textFinder = find.byKey(Key('error_message'));

    await tester.pumpWidget(_makeTestableWidget(PopularMoviesPage()));

    expect(textFinder, findsOneWidget);
  });
}

class _StubPopularMoviesCubit extends PopularMoviesCubit {
  _StubPopularMoviesCubit() : super(MockGetPopularMovies());
  MovieCollectionState currentState = const MovieCollectionState();

  @override
  MovieCollectionState get state => currentState;

  @override
  Future<void> fetchPopularMovies() async {}
}
