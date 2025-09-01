import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/movie_tile.dart';
import '../widgets/tv_series_tile.dart';
import 'search_screen.dart';
import 'smart_search_screen.dart';
import 'favorites_screen.dart';
import 'watchlist_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeTab(),
    const SearchScreen(),
    const FavoritesScreen(),
    const WatchlistScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final movieProvider = Provider.of<MovieProvider>(context, listen: false);
      movieProvider.loadPopularContent();
      movieProvider.loadFavorites();
      movieProvider.loadWatchlist();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Buscar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: 'Mi Lista',
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "smart_search",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SmartSearchScreen()),
              );
            },
            backgroundColor: Colors.purple,
            child: const Icon(Icons.psychology, color: Colors.white),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: "regular_search",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SearchScreen()),
              );
            },
            child: const Icon(Icons.search),
          ),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recomendaciones de Películas'),
        actions: [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return IconButton(
                icon: Icon(
                  themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                ),
                onPressed: () {
                  themeProvider.toggleTheme();
                },
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                authProvider.signOut();
                Navigator.of(context).pushReplacementNamed('/auth');
              }
            },
            itemBuilder: (BuildContext context) => [
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Cerrar Sesión'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<MovieProvider>(
        builder: (context, movieProvider, child) {
          if (movieProvider.isLoadingPopular) {
            return const Center(child: CircularProgressIndicator());
          }

          if (movieProvider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Algo salió mal',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    movieProvider.errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      movieProvider.clearError();
                      movieProvider.loadPopularContent();
                    },
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await movieProvider.loadPopularContent();
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Popular Movies Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Películas Populares',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // TODO: Navigate to see all movies
                        },
                        child: const Text('Ver Todas'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 280,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: movieProvider.popularMovies.take(10).length,
                      itemBuilder: (context, index) {
                        final movie = movieProvider.popularMovies[index];
                        return Container(
                          width: 150,
                          margin: const EdgeInsets.only(right: 12),
                          child: MovieTile(movie: movie),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Popular TV Series Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Series Populares',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // TODO: Navigate to see all TV series
                        },
                        child: const Text('Ver Todas'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 280,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: movieProvider.popularTvSeries.take(10).length,
                      itemBuilder: (context, index) {
                        final tvSeries = movieProvider.popularTvSeries[index];
                        return Container(
                          width: 150,
                          margin: const EdgeInsets.only(right: 12),
                          child: TvSeriesTile(tvSeries: tvSeries),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Recommendations Section
                  Text(
                    'Recomendado para Ti',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder(
                    future: Future.wait([
                      movieProvider.getRecommendedMovies(),
                      movieProvider.getRecommendedTvSeries(),
                    ]),
                    builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      
                      if (snapshot.hasError || !snapshot.hasData) {
                        return const Center(
                          child: Text('No hay recomendaciones disponibles'),
                        );
                      }
                      
                      final recommendedMovies = snapshot.data![0] as List;
                      final recommendedTv = snapshot.data![1] as List;
                      final allRecommendations = [...recommendedMovies, ...recommendedTv];
                      
                      if (allRecommendations.isEmpty) {
                        return const Center(
                          child: Text('No hay recomendaciones disponibles'),
                        );
                      }
                      
                      return SizedBox(
                        height: 280,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: allRecommendations.take(10).length,
                          itemBuilder: (context, index) {
                            final item = allRecommendations[index];
                            return Container(
                              width: 150,
                              margin: const EdgeInsets.only(right: 12),
                              child: item.runtimeType.toString().contains('Movie')
                                  ? MovieTile(movie: item)
                                  : TvSeriesTile(tvSeries: item),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 32),
                  
                  // Popular TV Series Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Series Populares',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // TODO: Navigate to see all TV series
                        },
                        child: const Text('Ver Todas'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 280,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: movieProvider.popularTvSeries.take(10).length,
                      itemBuilder: (context, index) {
                        final tvSeries = movieProvider.popularTvSeries[index];
                        return Container(
                          width: 150,
                          margin: const EdgeInsets.only(right: 12),
                          child: TvSeriesTile(tvSeries: tvSeries),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Recommendations Section
                  Text(
                    'Recomendado para Ti',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder(
                    future: Future.wait([
                      movieProvider.getRecommendedMovies(),
                      movieProvider.getRecommendedTvSeries(),
                    ]),
                    builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      
                      if (snapshot.hasError || !snapshot.hasData) {
                        return const Center(
                          child: Text('No hay recomendaciones disponibles'),
                        );
                      }
                      
                      final recommendedMovies = snapshot.data![0] as List;
                      final recommendedTv = snapshot.data![1] as List;
                      final allRecommendations = [...recommendedMovies, ...recommendedTv];
                      
                      if (allRecommendations.isEmpty) {
                        return const Center(
                          child: Text('No hay recomendaciones disponibles'),
                        );
                      }
                      
                      return SizedBox(
                        height: 280,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: allRecommendations.take(10).length,
                          itemBuilder: (context, index) {
                            final item = allRecommendations[index];
                            return Container(
                              width: 150,
                              margin: const EdgeInsets.only(right: 12),
                              child: item.runtimeType.toString().contains('Movie')
                                  ? MovieTile(movie: item)
                                  : TvSeriesTile(tvSeries: item),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
