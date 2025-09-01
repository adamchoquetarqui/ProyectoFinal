import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../models/tv_series.dart';
import '../providers/movie_provider.dart';
import '../widgets/movie_tile.dart';
import '../widgets/tv_series_tile.dart';

class SmartSearchScreen extends StatefulWidget {
  const SmartSearchScreen({super.key});

  @override
  State<SmartSearchScreen> createState() => _SmartSearchScreenState();
}

class _SmartSearchScreenState extends State<SmartSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  List<Movie> _movieResults = [];
  List<TvSeries> _tvResults = [];
  String _lastQuery = '';

  final List<String> _exampleQueries = [
    'película de un detective que resuelve un crimen en el siglo XIX',
    'serie de ciencia ficción en el espacio',
    'comedia romántica de los años 90',
    'película de terror en una casa embrujada',
    'serie de drama sobre médicos',
    'película de acción con explosiones',
    'documental sobre naturaleza',
    'anime de aventuras',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isSearching = true;
      _lastQuery = query;
    });

    try {
      final movieProvider = Provider.of<MovieProvider>(context, listen: false);
      
      // Clear previous results
      _movieResults.clear();
      _tvResults.clear();

      // Perform AI-powered search
      await movieProvider.searchContent(query);
      
      if (mounted) {
        setState(() {
          _movieResults = movieProvider.searchMovieResults;
          _tvResults = movieProvider.searchTvResults;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error en la búsqueda: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildExampleQueries() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Prueba estas búsquedas inteligentes:',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _exampleQueries.map((query) {
            return ActionChip(
              label: Text(
                query,
                style: const TextStyle(fontSize: 12),
              ),
              onPressed: () {
                _searchController.text = query;
                _performSearch(query);
              },
              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSearchResults() {
    if (_isSearching) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Procesando búsqueda con IA...'),
          ],
        ),
      );
    }

    if (_movieResults.isEmpty && _tvResults.isEmpty && _lastQuery.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              'No se encontraron resultados para:\n"$_lastQuery"',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Intenta con una descripción diferente',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        if (_movieResults.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.movie, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    'Películas (${_movieResults.length})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return MovieTile(movie: _movieResults[index]);
              },
              childCount: _movieResults.length,
            ),
          ),
        ],
        if (_tvResults.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.tv, color: Colors.green),
                  const SizedBox(width: 8),
                  Text(
                    'Series (${_tvResults.length})',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.7,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return TvSeriesTile(tvSeries: _tvResults[index]);
              },
              childCount: _tvResults.length,
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Búsqueda Inteligente'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Describe lo que buscas en lenguaje natural...',
                    prefixIcon: const Icon(Icons.psychology),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () => _performSearch(_searchController.text),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onSubmitted: _performSearch,
                  maxLines: 2,
                ),
                const SizedBox(height: 8),
                const Text(
                  '💡 Ejemplo: "película de un detective que resuelve un crimen en el siglo XIX"',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          
          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _lastQuery.isEmpty 
                  ? _buildExampleQueries()
                  : _buildSearchResults(),
            ),
          ),
        ],
      ),
    );
  }
}
