import 'package:json_annotation/json_annotation.dart';

part 'video.g.dart';

@JsonSerializable()
class Video {
  final String id;
  final String key;
  final String name;
  final String site;
  final int size;
  final String type;
  final bool official;
  @JsonKey(name: 'published_at')
  final String publishedAt;

  Video({
    required this.id,
    required this.key,
    required this.name,
    required this.site,
    required this.size,
    required this.type,
    required this.official,
    required this.publishedAt,
  });

  factory Video.fromJson(Map<String, dynamic> json) => _$VideoFromJson(json);
  Map<String, dynamic> toJson() => _$VideoToJson(this);

  String get youtubeUrl => 'https://www.youtube.com/watch?v=$key';
  
  bool get isTrailer => type.toLowerCase() == 'trailer';
  bool get isYoutube => site.toLowerCase() == 'youtube';
}

@JsonSerializable()
class VideoResponse {
  final int id;
  final List<Video> results;

  VideoResponse({
    required this.id,
    required this.results,
  });

  factory VideoResponse.fromJson(Map<String, dynamic> json) => _$VideoResponseFromJson(json);
  Map<String, dynamic> toJson() => _$VideoResponseToJson(this);
}
