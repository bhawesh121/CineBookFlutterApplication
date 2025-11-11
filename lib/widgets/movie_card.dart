
import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../utils/constants.dart';
import '../screens/movie_detail_screen.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;
  final VoidCallback? onTap;

  const MovieCard({
    Key? key,
    required this.movie,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ??
              () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MovieDetailScreen(movieId: movie.id),
              ),
            );
          },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(AppSizes.radiusLG),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Movie Poster
            Expanded(
              child: _buildPoster(context),
            ),

            // Movie Info
            _buildInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildPoster(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusLG),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Poster Image
          Image.network(
            movie.posterUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                color: AppColors.searchBackground,
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryRed,
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: AppColors.searchBackground,
                child: const Center(
                  child: Icon(
                    Icons.movie,
                    color: AppColors.textSecondary,
                    size: AppSizes.iconXL,
                  ),
                ),
              );
            },
          ),

          // Gradient Overlay
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.cardBackground.withOpacity(0.8),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfo() {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingSM + 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            movie.title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: AppSizes.fontMD,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSizes.paddingXS),

          // Genre
          Text(
            movie.genresFormatted,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: AppSizes.fontXS + 1,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSizes.paddingSM),

          // Rating and Price
          Row(
            children: [
              // Rating
              const Icon(
                Icons.star,
                color: AppColors.starYellow,
                size: AppSizes.iconSM,
              ),
              const SizedBox(width: AppSizes.paddingXS),
              Text(
                movie.rating.toStringAsFixed(1),
                style: const TextStyle(
                  color: AppColors.starYellow,
                  fontSize: AppSizes.fontXS + 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),

              // Price
              Text(
                '₹${movie.price.toInt()}',
                style: const TextStyle(
                  color: AppColors.primaryRed,
                  fontSize: AppSizes.fontSM,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MovieCardShimmer extends StatelessWidget {
  const MovieCardShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(AppSizes.radiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppSizes.radiusLG),
              ),
              child: Container(
                color: AppColors.searchBackground,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSizes.paddingSM + 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.searchBackground,
                    borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                  ),
                ),
                const SizedBox(height: AppSizes.paddingSM),
                Container(
                  width: 100,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.searchBackground,
                    borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                  ),
                ),
                const SizedBox(height: AppSizes.paddingSM),
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.searchBackground,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 50,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.searchBackground,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSM),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}