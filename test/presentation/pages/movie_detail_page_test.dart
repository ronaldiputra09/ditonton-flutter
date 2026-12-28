import 'package:ditonton/domain/entities/movie_detail.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/presentation/pages/movie_detail_page.dart';
import 'package:ditonton/presentation/cubit/movie_detail_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dummy_data/dummy_objects.dart';
import '../provider/movie_detail_notifier_test.mocks.dart';

void main() {
  late _StubMovieDetailCubit cubit;

  setUp(() {
    cubit = _StubMovieDetailCubit();
  });
  tearDown(() => cubit.close());

  Widget _makeTestableWidget(Widget body) {
    return BlocProvider<MovieDetailCubit>.value(
      value: cubit,
      child: MaterialApp(home: body),
    );
  }

  testWidgets(
    'Watchlist button should display add icon when movie not added to watchlist',
    (WidgetTester tester) async {
      cubit.currentState = MovieDetailState(
        movieState: RequestState.Loaded,
        movie: testMovieDetail,
        recommendationState: RequestState.Loaded,
        isAddedToWatchlist: false,
      );

      final watchlistButtonIcon = find.byIcon(Icons.add);

      await tester.pumpWidget(_makeTestableWidget(MovieDetailPage(id: 1)));

      expect(watchlistButtonIcon, findsOneWidget);
    },
  );

  testWidgets(
    'Watchlist button should dispay check icon when movie is added to wathclist',
    (WidgetTester tester) async {
      cubit.currentState = MovieDetailState(
        movieState: RequestState.Loaded,
        movie: testMovieDetail,
        recommendationState: RequestState.Loaded,
        isAddedToWatchlist: true,
      );

      final watchlistButtonIcon = find.byIcon(Icons.check);

      await tester.pumpWidget(_makeTestableWidget(MovieDetailPage(id: 1)));

      expect(watchlistButtonIcon, findsOneWidget);
    },
  );

  testWidgets(
    'Watchlist button should display Snackbar when added to watchlist',
    (WidgetTester tester) async {
      cubit.currentState = MovieDetailState(
        movieState: RequestState.Loaded,
        movie: testMovieDetail,
        recommendationState: RequestState.Loaded,
        isAddedToWatchlist: false,
        watchlistMessage: 'Added to Watchlist',
      );

      final watchlistButton = find.byIcon(Icons.add);

      await tester.pumpWidget(_makeTestableWidget(MovieDetailPage(id: 1)));

      expect(find.byIcon(Icons.add), findsOneWidget);

      await tester.tap(watchlistButton);
      await tester.pump();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Added to Watchlist'), findsOneWidget);
    },
  );

  testWidgets(
    'Watchlist button should display AlertDialog when add to watchlist failed',
    (WidgetTester tester) async {
      cubit.currentState = MovieDetailState(
        movieState: RequestState.Loaded,
        movie: testMovieDetail,
        recommendationState: RequestState.Loaded,
        isAddedToWatchlist: false,
        watchlistMessage: 'Failed',
      );

      final watchlistButton = find.byIcon(Icons.add);

      await tester.pumpWidget(_makeTestableWidget(MovieDetailPage(id: 1)));

      expect(find.byIcon(Icons.add), findsOneWidget);

      await tester.tap(watchlistButton);
      await tester.pump();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Failed'), findsOneWidget);
    },
  );
}

class _StubMovieDetailCubit extends MovieDetailCubit {
  _StubMovieDetailCubit()
    : super(
        getMovieDetail: MockGetMovieDetail(),
        getMovieRecommendations: MockGetMovieRecommendations(),
        getWatchListStatus: MockGetWatchListStatus(),
        saveWatchlist: MockSaveWatchlist(),
        removeWatchlist: MockRemoveWatchlist(),
      );
  MovieDetailState currentState = const MovieDetailState();

  @override
  MovieDetailState get state => currentState;

  @override
  Future<void> fetchMovieDetail(int id) async {}

  @override
  Future<void> loadWatchlistStatus(int id) async {}

  @override
  Future<void> addWatchlist(MovieDetail movie) async {}

  @override
  Future<void> removeFromWatchlist(MovieDetail movie) async {}
}
