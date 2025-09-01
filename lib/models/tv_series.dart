import 'package:json_annotation/json_annotation.dart';

part 'tv_series.g.dart';

@JsonSerializable()
class TvSeries {
  final int id;
  final String name;
  @JsonKey(name: 'overview')
  final String synopsis;
  @JsonKey(name: 'poster_path')
  final String? posterPath;
  @JsonKey(name: 'backdrop_path')
  final String? backdropPath;
  @JsonKey(name: 'first_air_date')
  final String firstAirDate;
  @JsonKey(name: 'vote_average')
  final double rating;
  @JsonKey(name: 'vote_count')
  final int voteCount;
  @JsonKey(name: 'genre_ids')
  final List<int> genreIds;
  @JsonKey(name: 'origin_country')
  final List<String> originCountry;
  @JsonKey(name: 'original_language')
  final String originalLanguage;
  @JsonKey(name: 'original_name')
  final String originalName;
  final double popularity;

  TvSeries({
    required this.id,
    required this.name,
    required this.synopsis,
    this.posterPath,
    this.backdropPath,
    required this.firstAirDate,
    required this.rating,
    required this.voteCount,
    required this.genreIds,
    required this.originCountry,
    required this.originalLanguage,
    required this.originalName,
    required this.popularity,
  });

  factory TvSeries.fromJson(Map<String, dynamic> json) => _$TvSeriesFromJson(json);
  Map<String, dynamic> toJson() => _$TvSeriesToJson(this);

  String get fullPosterUrl => posterPath != null 
      ? 'https://image.tmdb.org/t/p/w500$posterPath'
      : '';

  String get fullBackdropUrl => backdropPath != null 
      ? 'https://image.tmdb.org/t/p/w1280$backdropPath'
      : '';

  String get formattedRating => rating.toStringAsFixed(1);

  String get firstAirYear {
    if (firstAirDate.isEmpty) return '';
    return firstAirDate.split('-')[0];
  }
}

@JsonSerializable()
class TvSeriesResponse {
  final int page;
  final List<TvSeries> results;
  @JsonKey(name: 'total_pages')
  final int totalPages;
  @JsonKey(name: 'total_results')
  final int totalResults;

  TvSeriesResponse({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  factory TvSeriesResponse.fromJson(Map<String, dynamic> json) => _$TvSeriesResponseFromJson(json);
  Map<String, dynamic> toJson() => _$TvSeriesResponseToJson(this);
}
