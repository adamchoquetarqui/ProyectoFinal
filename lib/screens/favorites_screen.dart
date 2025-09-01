import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/movie_provider.dart';
import '../models/movie.dart';
import '../models/tv_series.dart';
import '../widgets/movie_tile.dart';
import '../widgets/tv_series_tile.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _showMovies = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoritos'),
      ),
      body: Consumer<MovieProvider>(
        builder: (context, movieProvider, child) {
          if (movieProvider.isLoadingFavorites) {
            return const Center(child: CircularProgressIndicator());
          }

          final movieFavorites = movieProvider.favorites
              .where((item) => item['itemType'] == 'movie')
              .toList();
          final tvFavorites = movieProvider.favorites
              .where((item) => item['itemType'] == 'tv')
              .toList();

          if (movieProvider.favorites.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No tienes favoritos aún',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Agrega películas y series a tus favoritos',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Toggle between Movies and TV Series
              Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _showMovies = true),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _showMovies ? Theme.of(context).primaryColor : Colors.transparent,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Text(
                            'Películas (${movieFavorites.length})',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _showMovies ? Colors.white : null,
                              fontWeight: _showMovies ? FontWeight.bold : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _showMovies = false),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: !_showMovies ? Theme.of(context).primaryColor : Colors.transparent,
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Text(
                            'Series (${tvFavorites.length})',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: !_showMovies ? Colors.white : null,
                              fontWeight: !_showMovies ? FontWeight.bold : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Favorites Grid
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.7,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _showMovies ? movieFavorites.length : tvFavorites.length,
                    itemBuilder: (context, index) {
                      if (_showMovies) {
                        final favoriteData = movieFavorites[index];
                        final movie = Movie.fromJson(favoriteData['itemData']);
                        return MovieTile(movie: movie);
                      } else {
                        final favoriteData = tvFavorites[index];
                        final tvSeries = TvSeries.fromJson(favoriteData['itemData']);
                        return TvSeriesTile(tvSeries: tvSeries);
                      }
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
