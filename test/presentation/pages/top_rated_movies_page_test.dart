import 'package:ditonton/presentation/cubit/movie_collection_cubit.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/presentation/pages/top_rated_movies_page.dart';
import 'package:ditonton/presentation/cubit/top_rated_movies_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../provider/top_rated_movies_notifier_test.mocks.dart';

void main() {
  late _StubTopRatedMoviesCubit cubit;

  setUp(() {
    cubit = _StubTopRatedMoviesCubit();
  });
  tearDown(() => cubit.close());

  Widget _makeTestableWidget(Widget body) {
    return BlocProvider<TopRatedMoviesCubit>.value(
      value: cubit,
      child: MaterialApp(home: body),
    );
  }

  testWidgets('Page should display progress bar when loading', (
    WidgetTester tester,
  ) async {
    cubit.currentState = const MovieCollectionState(
      status: RequestState.Loading,
    );

    final progressFinder = find.byType(CircularProgressIndicator);
    final centerFinder = find.byType(Center);

    await tester.pumpWidget(_makeTestableWidget(TopRatedMoviesPage()));

    expect(centerFinder, findsOneWidget);
    expect(progressFinder, findsOneWidget);
  });

  testWidgets('Page should display when data is loaded', (
    WidgetTester tester,
  ) async {
    cubit.currentState = const MovieCollectionState(
      status: RequestState.Loaded,
    );

    final listViewFinder = find.byType(ListView);

    await tester.pumpWidget(_makeTestableWidget(TopRatedMoviesPage()));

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

    await tester.pumpWidget(_makeTestableWidget(TopRatedMoviesPage()));

    expect(textFinder, findsOneWidget);
  });
}

class _StubTopRatedMoviesCubit extends TopRatedMoviesCubit {
  _StubTopRatedMoviesCubit()
    : super(getTopRatedMovies: MockGetTopRatedMovies());
  MovieCollectionState currentState = const MovieCollectionState();

  @override
  MovieCollectionState get state => currentState;

  @override
  Future<void> fetchTopRatedMovies() async {}
}
