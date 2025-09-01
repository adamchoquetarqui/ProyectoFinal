import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/movie.dart';
import '../models/tv_series.dart';
import '../models/video.dart';
import '../models/genre.dart';
import 'ai_search_service.dart';

class TmdbService {
  static const String _baseUrl = 'https://api.themoviedb.org/3';
  static const String _imageBaseUrl = 'https://image.tmdb.org/t/p/w500';
  
  final AISearchService _aiSearchService = AISearchService();
  
  String get _apiKey => dotenv.env['TMDB_API_KEY'] ?? '';
  String get _accessToken => dotenv.env['TMDB_ACCESS_TOKEN'] ?? '';

  Map<String, String> get _headers => {
    'Authorization': 'Bearer $_accessToken',
    'Content-Type': 'application/json',
  };

  // Popular Movies
  Future<MovieResponse> getPopularMovies({int page = 1}) async {
    final url = '$_baseUrl/movie/popular?page=$page';
    final response = await http.get(Uri.parse(url), headers: _headers);
    
    if (response.statusCode == 200) {
      return MovieResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load popular movies: ${response.statusCode}');
    }
  }

  // Popular TV Series
  Future<TvSeriesResponse> getPopularTvSeries({int page = 1}) async {
    final url = '$_baseUrl/tv/popular?page=$page';
    final response = await http.get(Uri.parse(url), headers: _headers);
    
    if (response.statusCode == 200) {
      return TvSeriesResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load popular TV series: ${response.statusCode}');
    }
  }

  // Enhanced AI-powered search for movies
  Future<MovieResponse> searchMovies(String query, {int page = 1}) async {
    // Process natural language query
    final processedQuery = await _aiSearchService.processNaturalLanguageQuery(query);
    final searchTerms = _aiSearchService.generateSearchTerms(processedQuery);
    
    // Try multiple search strategies
    final results = <Movie>{};
    
    // 1. Search with original query
    final originalResults = await _performMovieSearch(query, page);
    results.addAll(originalResults.results);
    
    // 2. Search with AI-generated terms
    for (final term in searchTerms.take(3)) {
      try {
        final termResults = await _performMovieSearch(term, 1);
        results.addAll(termResults.results.take(5));
      } catch (e) {
        // Continue with other terms if one fails
      }
    }
    
    // 3. Genre-based search if genre detected
    if (processedQuery['genre'] != null) {
      try {
        final genreResults = await _searchByGenre(processedQuery['genre'], 'movie', page);
        results.addAll(genreResults.cast<Movie>().take(10));
      } catch (e) {
        // Continue if genre search fails
      }
    }
    
    // Filter by year range if specified
    var filteredResults = results.toList();
    if (processedQuery['year_range'] != null) {
      final yearRange = processedQuery['year_range'];
      filteredResults = filteredResults.where((movie) {
        if (movie.releaseDate.isEmpty) return true;
        final year = int.tryParse(movie.releaseDate.split('-')[0]) ?? 0;
        return year >= yearRange['start'] && year <= yearRange['end'];
      }).toList();
    }
    
    // Sort by relevance (popularity and rating)
    filteredResults.sort((a, b) {
      final scoreA = a.popularity * 0.7 + a.rating * 0.3;
      final scoreB = b.popularity * 0.7 + b.rating * 0.3;
      return scoreB.compareTo(scoreA);
    });
    
    return MovieResponse(
      page: page,
      results: filteredResults.take(20).toList(),
      totalPages: (filteredResults.length / 20).ceil(),
      totalResults: filteredResults.length,
    );
  }
  
  Future<MovieResponse> _performMovieSearch(String query, int page) async {
    final encodedQuery = Uri.encodeComponent(query);
    final url = '$_baseUrl/search/movie?query=$encodedQuery&page=$page';
    final response = await http.get(Uri.parse(url), headers: _headers);
    
    if (response.statusCode == 200) {
      return MovieResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to search movies: ${response.statusCode}');
    }
  }

  // Enhanced AI-powered search for TV series
  Future<TvSeriesResponse> searchTvSeries(String query, {int page = 1}) async {
    // Process natural language query
    final processedQuery = await _aiSearchService.processNaturalLanguageQuery(query);
    final searchTerms = _aiSearchService.generateSearchTerms(processedQuery);
    
    // Try multiple search strategies
    final results = <TvSeries>{};
    
    // 1. Search with original query
    final originalResults = await _performTvSearch(query, page);
    results.addAll(originalResults.results);
    
    // 2. Search with AI-generated terms
    for (final term in searchTerms.take(3)) {
      try {
        final termResults = await _performTvSearch(term, 1);
        results.addAll(termResults.results.take(5));
      } catch (e) {
        // Continue with other terms if one fails
      }
    }
    
    // 3. Genre-based search if genre detected
    if (processedQuery['genre'] != null) {
      try {
        final genreResults = await _searchByGenre(processedQuery['genre'], 'tv', page);
        results.addAll(genreResults.cast<TvSeries>().take(10));
      } catch (e) {
        // Continue if genre search fails
      }
    }
    
    // Filter by year range if specified
    var filteredResults = results.toList();
    if (processedQuery['year_range'] != null) {
      final yearRange = processedQuery['year_range'];
      filteredResults = filteredResults.where((series) {
        if (series.firstAirDate.isEmpty) return true;
        final year = int.tryParse(series.firstAirDate.split('-')[0]) ?? 0;
        return year >= yearRange['start'] && year <= yearRange['end'];
      }).toList();
    }
    
    // Sort by relevance (popularity and rating)
    filteredResults.sort((a, b) {
      final scoreA = a.popularity * 0.7 + a.rating * 0.3;
      final scoreB = b.popularity * 0.7 + b.rating * 0.3;
      return scoreB.compareTo(scoreA);
    });
    
    return TvSeriesResponse(
      page: page,
      results: filteredResults.take(20).toList(),
      totalPages: (filteredResults.length / 20).ceil(),
      totalResults: filteredResults.length,
    );
  }
  
  Future<TvSeriesResponse> _performTvSearch(String query, int page) async {
    final encodedQuery = Uri.encodeComponent(query);
    final url = '$_baseUrl/search/tv?query=$encodedQuery&page=$page';
    final response = await http.get(Uri.parse(url), headers: _headers);
    
    if (response.statusCode == 200) {
      return TvSeriesResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to search TV series: ${response.statusCode}');
    }
  }

  // Get Movie Details
  Future<Movie> getMovieDetails(int movieId) async {
    final url = '$_baseUrl/movie/$movieId';
    final response = await http.get(Uri.parse(url), headers: _headers);
    
    if (response.statusCode == 200) {
      return Movie.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load movie details: ${response.statusCode}');
    }
  }

  // Get TV Series Details
  Future<TvSeries> getTvSeriesDetails(int seriesId) async {
    final url = '$_baseUrl/tv/$seriesId';
    final response = await http.get(Uri.parse(url), headers: _headers);
    
    if (response.statusCode == 200) {
      return TvSeries.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load TV series details: ${response.statusCode}');
    }
  }

  // Get Movie Videos (Trailers)
  Future<VideoResponse> getMovieVideos(int movieId) async {
    final url = '$_baseUrl/movie/$movieId/videos';
    final response = await http.get(Uri.parse(url), headers: _headers);
    
    if (response.statusCode == 200) {
      return VideoResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load movie videos: ${response.statusCode}');
    }
  }

  // Get TV Series Videos (Trailers)
  Future<VideoResponse> getTvSeriesVideos(int seriesId) async {
    final url = '$_baseUrl/tv/$seriesId/videos';
    final response = await http.get(Uri.parse(url), headers: _headers);
    
    if (response.statusCode == 200) {
      return VideoResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load TV series videos: ${response.statusCode}');
    }
  }

  // Get Movie Genres
  Future<GenreResponse> getMovieGenres() async {
    final url = '$_baseUrl/genre/movie/list';
    final response = await http.get(Uri.parse(url), headers: _headers);
    
    if (response.statusCode == 200) {
      return GenreResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load movie genres: ${response.statusCode}');
    }
  }

  // Get TV Series Genres
  Future<GenreResponse> getTvGenres() async {
    final url = '$_baseUrl/genre/tv/list';
    final response = await http.get(Uri.parse(url), headers: _headers);
    
    if (response.statusCode == 200) {
      return GenreResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load TV genres: ${response.statusCode}');
    }
  }

  // Get Similar Movies
  Future<MovieResponse> getSimilarMovies(int movieId, {int page = 1}) async {
    final url = '$_baseUrl/movie/$movieId/similar?page=$page';
    final response = await http.get(Uri.parse(url), headers: _headers);
    
    if (response.statusCode == 200) {
      return MovieResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load similar movies: ${response.statusCode}');
    }
  }

  // Get Similar TV Series
  Future<TvSeriesResponse> getSimilarTvSeries(int seriesId, {int page = 1}) async {
    final url = '$_baseUrl/tv/$seriesId/similar?page=$page';
    final response = await http.get(Uri.parse(url), headers: _headers);
    
    if (response.statusCode == 200) {
      return TvSeriesResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load similar TV series: ${response.statusCode}');
    }
  }

  // Get Trending Movies
  Future<MovieResponse> getTrendingMovies({String timeWindow = 'day'}) async {
    final url = '$_baseUrl/trending/movie/$timeWindow';
    final response = await http.get(Uri.parse(url), headers: _headers);
    
    if (response.statusCode == 200) {
      return MovieResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load trending movies: ${response.statusCode}');
    }
  }

  // Get Trending TV Series
  Future<TvSeriesResponse> getTrendingTvSeries({String timeWindow = 'day'}) async {
    final url = '$_baseUrl/trending/tv/$timeWindow';
    final response = await http.get(Uri.parse(url), headers: _headers);
    
    if (response.statusCode == 200) {
      return TvSeriesResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load trending TV series: ${response.statusCode}');
    }
  }

  // Search by genre (helper method for AI search)
  Future<List<dynamic>> _searchByGenre(String genreName, String type, int page) async {
    try {
      // First get genre list to find ID
      final genreUrl = '$_baseUrl/genre/$type/list';
      final genreResponse = await http.get(Uri.parse(genreUrl), headers: _headers);
      
      if (genreResponse.statusCode != 200) return [];
      
      final genreData = json.decode(genreResponse.body);
      final genres = genreData['genres'] as List;
      
      // Find matching genre
      final matchingGenre = genres.firstWhere(
        (genre) => genre['name'].toString().toLowerCase().contains(genreName.toLowerCase()),
        orElse: () => null,
      );
      
      if (matchingGenre == null) return [];
      
      // Search by genre ID
      final discoverUrl = '$_baseUrl/discover/$type?with_genres=${matchingGenre['id']}&page=$page&sort_by=popularity.desc';
      final discoverResponse = await http.get(Uri.parse(discoverUrl), headers: _headers);
      
      if (discoverResponse.statusCode == 200) {
        final data = json.decode(discoverResponse.body);
        final results = data['results'] as List;
        
        if (type == 'movie') {
          return results.map((json) => Movie.fromJson(json)).toList();
        } else {
          return results.map((json) => TvSeries.fromJson(json)).toList();
        }
      }
      
      return [];
    } catch (e) {
      return [];
    }
  }
}
