import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/tv_series.dart';
import '../providers/movie_provider.dart';
import '../screens/tv_series_detail_screen.dart';

class TvSeriesTile extends StatefulWidget {
  final TvSeries tvSeries;
  final bool showFavoriteButton;

  const TvSeriesTile({
    super.key,
    required this.tvSeries,
    this.showFavoriteButton = true,
  });

  @override
  State<TvSeriesTile> createState() => _TvSeriesTileState();
}

class _TvSeriesTileState extends State<TvSeriesTile> {
  bool _isFavorite = false;
  bool _isInWatchlist = false;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
    _checkWatchlistStatus();
  }

  Future<void> _checkFavoriteStatus() async {
    final movieProvider = Provider.of<MovieProvider>(context, listen: false);
    final isFav = await movieProvider.isFavorite(widget.tvSeries, 'tv');
    if (mounted) {
      setState(() {
        _isFavorite = isFav;
      });
    }
  }

  Future<void> _checkWatchlistStatus() async {
    final movieProvider = Provider.of<MovieProvider>(context, listen: false);
    final isInWatchlist = await movieProvider.isInWatchlist(widget.tvSeries, 'tv');
    if (mounted) {
      setState(() {
        _isInWatchlist = isInWatchlist;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TvSeriesDetailScreen(tvSeries: widget.tvSeries),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      color: Colors.grey[300],
                    ),
                    child: widget.tvSeries.posterPath != null
                        ? ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                            child: CachedNetworkImage(
                              imageUrl: widget.tvSeries.fullPosterUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                              errorWidget: (context, url, error) => const Icon(
                                Icons.tv,
                                size: 50,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : const Center(
                            child: Icon(
                              Icons.tv,
                              size: 50,
                              color: Colors.grey,
                            ),
                          ),
                  ),
                  if (widget.showFavoriteButton)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: IconButton(
                              icon: Icon(
                                _isFavorite ? Icons.favorite : Icons.favorite_border,
                                color: _isFavorite ? Colors.red : Colors.white,
                                size: 20,
                              ),
                              onPressed: () async {
                                final movieProvider = Provider.of<MovieProvider>(context, listen: false);
                                await movieProvider.toggleFavorite(widget.tvSeries, 'tv');
                                await _checkFavoriteStatus();
                              },
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: IconButton(
                              icon: Icon(
                                _isInWatchlist ? Icons.bookmark : Icons.bookmark_border,
                                color: _isInWatchlist ? Colors.blue : Colors.white,
                                size: 20,
                              ),
                              onPressed: () async {
                                final movieProvider = Provider.of<MovieProvider>(context, listen: false);
                                await movieProvider.toggleWatchlist(widget.tvSeries, 'tv');
                                await _checkWatchlistStatus();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star,
                            color: Colors.amber,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.tvSeries.formattedRating,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 70,
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      widget.tvSeries.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    widget.tvSeries.firstAirYear,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
