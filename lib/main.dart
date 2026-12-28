import 'package:ditonton/common/app_telemetry.dart';
import 'package:ditonton/data/datasources/tmdb_client.dart';
import 'package:ditonton/data/datasources/movie_remote_data_source.dart';
import 'package:ditonton/tv/domain/tv_catalog.dart';
import 'package:ditonton/tv/data/tmdb_tv_catalog.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ditonton/common/constants.dart';
import 'package:ditonton/common/utils.dart';
import 'package:ditonton/presentation/pages/about_page.dart';
import 'package:ditonton/presentation/pages/movie_detail_page.dart';
import 'package:ditonton/presentation/pages/home_movie_page.dart';
import 'package:ditonton/presentation/pages/popular_movies_page.dart';
import 'package:ditonton/presentation/pages/search_page.dart';
import 'package:ditonton/presentation/pages/top_rated_movies_page.dart';
import 'package:ditonton/presentation/pages/watchlist_movies_page.dart';
import 'package:ditonton/presentation/cubit/movie_detail_cubit.dart';
import 'package:ditonton/presentation/cubit/movie_list_cubit.dart';
import 'package:ditonton/presentation/cubit/movie_search_cubit.dart';
import 'package:ditonton/presentation/cubit/popular_movies_cubit.dart';
import 'package:ditonton/presentation/cubit/top_rated_movies_cubit.dart';
import 'package:ditonton/presentation/cubit/watchlist_movie_cubit.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ditonton/injection.dart' as di;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final client = await TmdbClient.create();
  final analytics = await initializeTelemetry();
  di.init(client: client);
  runApp(MyApp(analyticsObserver: analytics));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.analyticsObserver});

  final NavigatorObserver? analyticsObserver;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<TvCatalog>(
      create:
          (_) => TmdbTvCatalog(
            client: di.locator<http.Client>(),
            apiKey: MovieRemoteDataSourceImpl.tmdbKey,
            preferences: SharedPreferences.getInstance,
          ),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => di.locator<MovieListCubit>()),
          BlocProvider(create: (_) => di.locator<MovieSearchCubit>()),
          BlocProvider(create: (_) => di.locator<TopRatedMoviesCubit>()),
          BlocProvider(create: (_) => di.locator<PopularMoviesCubit>()),
          BlocProvider(create: (_) => di.locator<WatchlistMovieCubit>()),
        ],
        child: MaterialApp(
          title: 'Ditonton',
          theme: ThemeData.dark().copyWith(
            colorScheme: kColorScheme,
            primaryColor: kRichBlack,
            scaffoldBackgroundColor: kRichBlack,
            textTheme: kTextTheme,
            drawerTheme: kDrawerTheme,
          ),
          home: HomeMoviePage(),
          navigatorObservers: [
            routeObserver,
            if (analyticsObserver != null) analyticsObserver!,
          ],
          onGenerateRoute: (RouteSettings settings) {
            switch (settings.name) {
              case '/home':
                return MaterialPageRoute(
                  builder: (_) => HomeMoviePage(),
                  settings: settings,
                );
              case PopularMoviesPage.ROUTE_NAME:
                return CupertinoPageRoute(
                  builder: (_) => PopularMoviesPage(),
                  settings: settings,
                );
              case TopRatedMoviesPage.ROUTE_NAME:
                return CupertinoPageRoute(
                  builder: (_) => TopRatedMoviesPage(),
                  settings: settings,
                );
              case MovieDetailPage.ROUTE_NAME:
                final id = settings.arguments as int;
                return MaterialPageRoute(
                  builder:
                      (_) => BlocProvider(
                        create: (_) => di.locator<MovieDetailCubit>(),
                        child: MovieDetailPage(id: id),
                      ),
                  settings: settings,
                );
              case SearchPage.ROUTE_NAME:
                return CupertinoPageRoute(
                  builder: (_) => SearchPage(),
                  settings: settings,
                );
              case WatchlistMoviesPage.ROUTE_NAME:
                return MaterialPageRoute(
                  builder: (_) => WatchlistMoviesPage(),
                  settings: settings,
                );
              case AboutPage.ROUTE_NAME:
                return MaterialPageRoute(
                  builder: (_) => AboutPage(),
                  settings: settings,
                );
              default:
                return MaterialPageRoute(
                  builder: (_) {
                    return Scaffold(
                      body: Center(child: Text('Page not found :(')),
                    );
                  },
                );
            }
          },
        ),
      ),
    );
  }
}
