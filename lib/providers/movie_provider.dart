import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/tv_series.dart';
import '../models/video.dart';
import '../services/tmdb_service.dart';
import '../services/firebase_service.dart';

class MovieProvider with ChangeNotifier {
  final TmdbService _tmdbService = TmdbService();
  final FirebaseService _firebaseService = FirebaseService();

  // Popular content
  List<Movie> _popularMovies = [];
  List<TvSeries> _popularTvSeries = [];
  
  // Search results
  List<Movie> _searchMovieResults = [];
  List<TvSeries> _searchTvResults = [];
  
  // Favorites and Watchlist
  List<Map<String, dynamic>> _favorites = [];
  List<Map<String, dynamic>> _watchlist = [];
  
  // Loading states
  bool _isLoadingPopular = false;
  bool _isLoadingSearch = false;
  bool _isLoadingFavorites = false;
  bool _isLoadingWatchlist = false;
  
  // Error messages
  String? _errorMessage;

  // Getters
  List<Movie> get popularMovies => _popularMovies;
  List<TvSeries> get popularTvSeries => _popularTvSeries;
  List<Movie> get searchMovieResults => _searchMovieResults;
  List<TvSeries> get searchTvResults => _searchTvResults;
  List<Map<String, dynamic>> get favorites => _favorites;
  List<Map<String, dynamic>> get watchlist => _watchlist;
  
  bool get isLoadingPopular => _isLoadingPopular;
  bool get isLoadingSearch => _isLoadingSearch;
  bool get isLoadingFavorites => _isLoadingFavorites;
  bool get isLoadingWatchlist => _isLoadingWatchlist;
  String? get errorMessage => _errorMessage;

  // Load popular content
  Future<void> loadPopularContent() async {
    try {
      _isLoadingPopular = true;
      _errorMessage = null;
      notifyListeners();

      final movieResponse = await _tmdbService.getPopularMovies();
      final tvResponse = await _tmdbService.getPopularTvSeries();
      
      _popularMovies = movieResponse.results;
      _popularTvSeries = tvResponse.results;
    } catch (e) {
      _errorMessage = 'Failed to load popular content: ${e.toString()}';
    } finally {
      _isLoadingPopular = false;
      notifyListeners();
    }
  }

  // Search content
  Future<void> searchContent(String query) async {
    if (query.trim().isEmpty) {
      _searchMovieResults = [];
      _searchTvResults = [];
      notifyListeners();
      return;
    }

    try {
      _isLoadingSearch = true;
      _errorMessage = null;
      notifyListeners();

      final movieResponse = await _tmdbService.searchMovies(query);
      final tvResponse = await _tmdbService.searchTvSeries(query);
      
      _searchMovieResults = movieResponse.results;
      _searchTvResults = tvResponse.results;

      // Add to search history
      await _firebaseService.addToSearchHistory(query);
    } catch (e) {
      _errorMessage = 'Failed to search content: ${e.toString()}';
    } finally {
      _isLoadingSearch = false;
      notifyListeners();
    }
  }

  // Clear search results
  void clearSearchResults() {
    _searchMovieResults = [];
    _searchTvResults = [];
    notifyListeners();
  }

  // Favorites management
  Future<void> toggleFavorite(dynamic item, String itemType) async {
    try {
      final itemId = item.id.toString();
      final isFav = await _firebaseService.isFavorite(itemId, itemType);
      
      if (isFav) {
        await _firebaseService.removeFromFavorites(itemId, itemType);
      } else {
        await _firebaseService.addToFavorites(itemId, itemType, item.toJson());
      }
      
      await loadFavorites();
    } catch (e) {
      _errorMessage = 'Failed to update favorites: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<bool> isFavorite(dynamic item, String itemType) async {
    try {
      return await _firebaseService.isFavorite(item.id.toString(), itemType);
    } catch (e) {
      return false;
    }
  }

  Future<void> loadFavorites() async {
    try {
      _isLoadingFavorites = true;
      notifyListeners();

      _firebaseService.getFavorites().listen((snapshot) {
        _favorites = snapshot.docs.map((doc) {
          return {
            'id': doc.id,
            ...doc.data() as Map<String, dynamic>,
          };
        }).toList();
        _isLoadingFavorites = false;
        notifyListeners();
      });
    } catch (e) {
      _errorMessage = 'Failed to load favorites: ${e.toString()}';
      _isLoadingFavorites = false;
      notifyListeners();
    }
  }

  // Watchlist management
  Future<void> toggleWatchlist(dynamic item, String itemType) async {
    try {
      final itemId = item.id.toString();
      final isInWatchlist = await _firebaseService.isInWatchlist(itemId, itemType);
      
      if (isInWatchlist) {
        await _firebaseService.removeFromWatchlist(itemId, itemType);
      } else {
        await _firebaseService.addToWatchlist(itemId, itemType, item.toJson());
      }
      
      await loadWatchlist();
    } catch (e) {
      _errorMessage = 'Failed to update watchlist: ${e.toString()}';
      notifyListeners();
    }
  }

  Future<bool> isInWatchlist(dynamic item, String itemType) async {
    try {
      return await _firebaseService.isInWatchlist(item.id.toString(), itemType);
    } catch (e) {
      return false;
    }
  }

  Future<void> loadWatchlist() async {
    try {
      _isLoadingWatchlist = true;
      notifyListeners();

      _firebaseService.getWatchlist().listen((snapshot) {
        _watchlist = snapshot.docs.map((doc) {
          return {
            'id': doc.id,
            ...doc.data() as Map<String, dynamic>,
          };
        }).toList();
        _isLoadingWatchlist = false;
        notifyListeners();
      });
    } catch (e) {
      _errorMessage = 'Failed to load watchlist: ${e.toString()}';
      _isLoadingWatchlist = false;
      notifyListeners();
    }
  }

  // Get video trailers
  Future<List<Video>> getMovieTrailers(int movieId) async {
    try {
      final videoResponse = await _tmdbService.getMovieVideos(movieId);
      return videoResponse.results
          .where((video) => video.isTrailer && video.isYoutube)
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<Video>> getTvTrailers(int seriesId) async {
    try {
      final videoResponse = await _tmdbService.getTvSeriesVideos(seriesId);
      return videoResponse.results
          .where((video) => video.isTrailer && video.isYoutube)
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Get recommendations
  Future<List<Movie>> getRecommendedMovies() async {
    try {
      // Get trending movies as recommendations
      final response = await _tmdbService.getTrendingMovies();
      return response.results;
    } catch (e) {
      return [];
    }
  }

  Future<List<TvSeries>> getRecommendedTvSeries() async {
    try {
      // Get trending TV series as recommendations
      final response = await _tmdbService.getTrendingTvSeries();
      return response.results;
    } catch (e) {
      return [];
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
