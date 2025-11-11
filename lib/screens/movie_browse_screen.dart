import 'package:flutter/material.dart';
import 'dart:async';
import '../models/movie.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';
import '../widgets/movie_card.dart';
import 'my_bookings_screen.dart';

class MovieBrowseScreen extends StatefulWidget {
  const MovieBrowseScreen({Key? key}) : super(key: key);

  @override
  State<MovieBrowseScreen> createState() => _MovieBrowseScreenState();
}

class _MovieBrowseScreenState extends State<MovieBrowseScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<Movie> _movies = [];
  List<String> _genres = ['All Genres'];
  String _selectedGenre = 'All Genres';
  String _searchQuery = '';
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadGenres();
    _loadMovies();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreMovies();
    }
  }

  Future<void> _loadGenres() async {
    try {
      final genres = await _apiService.getGenres();
      setState(() {
        _genres = ['All Genres', ...genres];
      });
    } catch (e) {
      setState(() {
        _genres = ['All Genres', 'Action', 'Horror', 'Romance', 'Thriller', 'Sci-Fi', 'Comedy', 'Drama'];
      });
    }
  }

  Future<void> _loadMovies({bool refresh = false}) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      if (refresh) {
        _currentPage = 1;
        _movies.clear();
      }
    });

    try {
      // ✅ FIX: Removed undefined `_limit` and used correct `getMovies()`
      final result = await _apiService.getMovies(
        page: _currentPage,
        search: _searchQuery,
        genre: _selectedGenre,
      );

      setState(() {
        _movies.addAll(result['movies'] as List<Movie>);
        _totalPages = result['totalPages'];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        context.showSnackBar('Failed to load movies', isError: true);
      }
    }
  }

  Future<void> _loadMoreMovies() async {
    if (_isLoadingMore || _currentPage >= _totalPages) return;

    setState(() {
      _isLoadingMore = true;
      _currentPage++;
    });

    await _loadMovies();
    setState(() => _isLoadingMore = false);
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(AppConstants.debounceDelay, () {
      setState(() => _searchQuery = query);
      _loadMovies(refresh: true);
    });
  }

  void _onGenreSelected(String genre) {
    setState(() => _selectedGenre = genre);
    _loadMovies(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            _buildSearchAndFilter(),
            Expanded(child: _buildMovieGrid()),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingMD),
      child: Row(
        children: [
          const Icon(Icons.movie, color: AppColors.primaryRed, size: AppSizes.iconLG),
          const SizedBox(width: AppSizes.paddingSM),
          const Text(
            AppStrings.appName,
            style: TextStyle(color: AppColors.primaryRed, fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          _buildNavButton(AppStrings.navHome, true),
          const SizedBox(width: AppSizes.paddingMD),
          _buildNavButton(AppStrings.navMyBookings, false),
        ],
      ),
    );
  }

  Widget _buildNavButton(String title, bool isActive) {
    return GestureDetector(
      onTap: () {
        if (title == AppStrings.navMyBookings) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MyBookingsScreen()),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingLG, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryRed : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusMD),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isActive ? Colors.white : AppColors.textSecondary,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingMD),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: AppStrings.searchHint,
                prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                )
                    : null,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.paddingMD),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMD),
            decoration: BoxDecoration(
              color: AppColors.searchBackground,
              borderRadius: BorderRadius.circular(AppSizes.radiusMD),
            ),
            child: DropdownButton<String>(
              value: _selectedGenre,
              underline: const SizedBox(),
              dropdownColor: AppColors.cardBackground,
              icon: const Icon(Icons.arrow_drop_down, color: AppColors.textPrimary),
              style: const TextStyle(color: AppColors.textPrimary),
              items: _genres.map((genre) {
                return DropdownMenuItem(value: genre, child: Text(genre));
              }).toList(),
              onChanged: (value) {
                if (value != null) _onGenreSelected(value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMovieGrid() {
    if (_isLoading && _movies.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primaryRed));
    }

    if (_movies.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.movie_outlined, size: 80, color: AppColors.textSecondary.withOpacity(0.5)),
            const SizedBox(height: AppSizes.paddingMD),
            Text(
              AppStrings.noMoviesFound,
              style: TextStyle(color: AppColors.textSecondary.withOpacity(0.7), fontSize: AppSizes.fontLG),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(AppSizes.paddingMD),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: context.isDesktop ? 5 : context.isTablet ? 4 : 2,
        childAspectRatio: AppSizes.movieCardAspectRatio,
        crossAxisSpacing: AppSizes.paddingMD,
        mainAxisSpacing: AppSizes.paddingMD,
      ),
      itemCount: _movies.length + (_isLoadingMore ? 2 : 0),
      itemBuilder: (context, index) {
        if (index >= _movies.length) {
          return const MovieCardShimmer();
        }
        return MovieCard(movie: _movies[index]);
      },
    );
  }
}
