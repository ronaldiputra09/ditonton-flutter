import 'package:dartz/dartz.dart';
import 'package:ditonton/common/failure.dart';
import 'package:ditonton/common/state_enum.dart';
import 'package:ditonton/domain/usecases/get_watchlist_movies.dart';
import 'package:ditonton/presentation/cubit/watchlist_movie_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../dummy_data/dummy_objects.dart';
import 'watchlist_movie_notifier_test.mocks.dart';

@GenerateMocks([GetWatchlistMovies])
void main() {
  late WatchlistMovieCubit provider;
  late MockGetWatchlistMovies mockGetWatchlistMovies;
  late int listenerCallCount;

  setUp(() {
    listenerCallCount = 0;
    mockGetWatchlistMovies = MockGetWatchlistMovies();
    provider = WatchlistMovieCubit(getWatchlistMovies: mockGetWatchlistMovies);
    provider.stream.listen((_) {
      listenerCallCount += 1;
    });
  });

  tearDown(() => provider.close());

  test('should change movies data when data is gotten successfully', () async {
    // arrange
    when(
      mockGetWatchlistMovies.execute(),
    ).thenAnswer((_) async => Right([testWatchlistMovie]));
    // act
    await provider.fetchWatchlistMovies();
    // assert
    expect(provider.state.status, RequestState.Loaded);
    expect(provider.state.movies, [testWatchlistMovie]);
    await pumpEventQueue(times: 1);
    expect(listenerCallCount, 2);
  });

  test('should return error when data is unsuccessful', () async {
    // arrange
    when(
      mockGetWatchlistMovies.execute(),
    ).thenAnswer((_) async => Left(DatabaseFailure("Can't get data")));
    // act
    await provider.fetchWatchlistMovies();
    // assert
    expect(provider.state.status, RequestState.Error);
    expect(provider.state.message, "Can't get data");
    await pumpEventQueue(times: 1);
    expect(listenerCallCount, 2);
  });
}
