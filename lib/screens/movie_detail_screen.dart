import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/movie.dart';
import '../models/video.dart';
import '../providers/movie_provider.dart';
import '../widgets/youtube_player_widget.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  bool _isFavorite = false;
  bool _isInWatchlist = false;
  List<Video> _trailers = [];
  bool _loadingTrailers = true;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
    _checkWatchlistStatus();
    _loadTrailers();
  }

  Future<void> _checkFavoriteStatus() async {
    final movieProvider = Provider.of<MovieProvider>(context, listen: false);
    final isFav = await movieProvider.isFavorite(widget.movie, 'movie');
    if (mounted) {
      setState(() {
        _isFavorite = isFav;
      });
    }
  }

  Future<void> _checkWatchlistStatus() async {
    final movieProvider = Provider.of<MovieProvider>(context, listen: false);
    final isInWatchlist = await movieProvider.isInWatchlist(widget.movie, 'movie');
    if (mounted) {
      setState(() {
        _isInWatchlist = isInWatchlist;
      });
    }
  }

  Future<void> _loadTrailers() async {
    final movieProvider = Provider.of<MovieProvider>(context, listen: false);
    final trailers = await movieProvider.getMovieTrailers(widget.movie.id);
    if (mounted) {
      setState(() {
        _trailers = trailers;
        _loadingTrailers = false;
      });
    }
  }

  void _playTrailer(Video trailer) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => YoutubePlayerWidget(
          videoId: trailer.key,
          title: trailer.name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: widget.movie.backdropPath != null
                  ? CachedNetworkImage(
                      imageUrl: widget.movie.fullBackdropUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[300],
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.movie, size: 50),
                      ),
                    )
                  : Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.movie, size: 50),
                    ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite ? Colors.red : Colors.white,
                ),
                onPressed: () async {
                  final movieProvider = Provider.of<MovieProvider>(context, listen: false);
                  await movieProvider.toggleFavorite(widget.movie, 'movie');
                  await _checkFavoriteStatus();
                },
              ),
              IconButton(
                icon: Icon(
                  _isInWatchlist ? Icons.bookmark : Icons.bookmark_border,
                  color: _isInWatchlist ? Colors.blue : Colors.white,
                ),
                onPressed: () async {
                  final movieProvider = Provider.of<MovieProvider>(context, listen: false);
                  await movieProvider.toggleWatchlist(widget.movie, 'movie');
                  await _checkWatchlistStatus();
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Poster
                      Container(
                        width: 120,
                        height: 180,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: widget.movie.posterPath != null
                              ? CachedNetworkImage(
                                  imageUrl: widget.movie.fullPosterUrl,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    color: Colors.grey[300],
                                    child: const Center(child: CircularProgressIndicator()),
                                  ),
                                  errorWidget: (context, url, error) => Container(
                                    color: Colors.grey[300],
                                    child: const Icon(Icons.movie, size: 30),
                                  ),
                                )
                              : Container(
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.movie, size: 30),
                                ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Movie Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.movie.title,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 20),
                                const SizedBox(width: 4),
                                Text(
                                  widget.movie.formattedRating,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  ' (${widget.movie.voteCount} votes)',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Release Date: ${widget.movie.releaseDate}',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Language: ${widget.movie.originalLanguage.toUpperCase()}',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Synopsis
                  Text(
                    'Synopsis',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.movie.synopsis.isNotEmpty 
                        ? widget.movie.synopsis 
                        : 'No synopsis available.',
                    style: const TextStyle(height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  
                  // Trailers
                  if (_loadingTrailers)
                    const Center(child: CircularProgressIndicator())
                  else if (_trailers.isNotEmpty) ...[
                    Text(
                      'Trailers',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _trailers.length,
                        itemBuilder: (context, index) {
                          final trailer = _trailers[index];
                          return Container(
                            width: 200,
                            margin: const EdgeInsets.only(right: 12),
                            child: Card(
                              child: InkWell(
                                onTap: () => _playTrailer(trailer),
                                child: Container(
                                  height: 96,
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Icon(
                                        Icons.play_circle_fill,
                                        size: 32,
                                        color: Colors.red,
                                      ),
                                      Flexible(
                                        child: Text(
                                          trailer.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
