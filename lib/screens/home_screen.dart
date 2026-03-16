import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../providers/category_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/breaking_news_ticker.dart';
import '../widgets/featured_carousel.dart';
import '../widgets/category_chips.dart';
import '../widgets/post_list_item.dart';
import '../widgets/shimmer_post_loader.dart';
import '../widgets/error_widget.dart' as app_error;
import 'post_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final int? categoryId;

  const HomeScreen({super.key, this.categoryId});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ScrollController _scrollController;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInitialized) {
      _hasInitialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _initializeData();
      });
    }
  }

  void _initializeData() {
    try {
      if (widget.categoryId != null) {
        // Filter by category
        context.read<PostProvider>().fetchPosts(
          categories: [widget.categoryId!],
        );
      } else {
        // Fetch all posts
        context.read<PostProvider>().fetchPosts();
      }
      context.read<PostProvider>().fetchFeaturedPosts();
      context.read<CategoryProvider>().fetchCategories();
    } catch (e) {
      debugPrint('Error initializing data: $e');
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 500) {
      final postProvider = context.read<PostProvider>();

      if (!postProvider.isLoadingMore && !postProvider.isLoading) {
        try {
          postProvider.loadMorePosts(
            categories: widget.categoryId != null ? [widget.categoryId!] : null,
          );
        } catch (e) {
          debugPrint('Error loading more posts: $e');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: RefreshIndicator(
        onRefresh: () async {
          try {
            _initializeData();
          } catch (e) {
            debugPrint('Error refreshing: $e');
          }
        },
        child: Consumer<PostProvider>(
          builder: (context, postProvider, _) {
            // Show loading state initially
            if (postProvider.isLoading && postProvider.posts.isEmpty) {
              return _buildLoadingState();
            }

            // Show error state if no posts and has error
            if (postProvider.error != null && postProvider.posts.isEmpty) {
              return app_error.ErrorWidget(
                title: 'Unable to Load News',
                message: postProvider.error ?? 'Something went wrong',
                onRetry: _initializeData,
                icon: Icons.cloud_off_outlined,
              );
            }

            // Show main content
            return _buildMainContent(context, postProvider);
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    String title = 'SportingSpy';

    if (widget.categoryId != null) {
      final categoryNames = {
        1: 'Cricket',
        2: 'Football',
        3: 'Tennis',
        4: 'Basketball',
        5: 'Rugby',
      };
      title = categoryNames[widget.categoryId] ?? 'SportingSpy';
    }

    return AppBar(
      title: Text(
        title,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
      ),
      centerTitle: false,
      elevation: 1,
      surfaceTintColor: Theme.of(context).colorScheme.surface,
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            // TODO: Navigate to search screen
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Search coming soon')),
            );
          },
        ),
        Consumer<ThemeProvider>(
          builder: (context, themeProvider, _) {
            return IconButton(
              icon: Icon(
                themeProvider.isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
              onPressed: () => themeProvider.toggleTheme(),
            );
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildLoadingState() {
    return SingleChildScrollView(
      child: Column(
        children: [
          ShimmerCarousel(),
          const SizedBox(height: 12),
          ShimmerCategoryChip(),
          const SizedBox(height: 12),
          ShimmerPostLoader(itemCount: 5),
        ],
      ),
    );
  }

  Widget _buildMainContent(BuildContext context, PostProvider postProvider) {
    return ListView(
      controller: _scrollController,
      children: [
        // Breaking News Ticker
        if (postProvider.featuredPosts.isNotEmpty)
          BreakingNewsTicker(
            posts: postProvider.featuredPosts.take(3).toList(),
            onPostTap: (post) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PostDetailScreen(post: post),
                ),
              );
            },
          ),

        const SizedBox(height: 8),

        // Featured Carousel
        if (postProvider.featuredPosts.isNotEmpty)
          FeaturedCarousel(
            posts: postProvider.featuredPosts,
            isLoading: false,
            onPostTap: (post) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PostDetailScreen(post: post),
                ),
              );
            },
          ),

        const SizedBox(height: 16),

        // Category Chips (only show if not filtered by category)
        if (widget.categoryId == null)
          Consumer<CategoryProvider>(
            builder: (context, categoryProvider, _) {
              if (categoryProvider.isLoading) {
                return ShimmerCategoryChip();
              }

              if (categoryProvider.categories.isEmpty) {
                return const SizedBox.shrink();
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Filter by Sport',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  CategoryChips(
                    categories: categoryProvider.categories,
                    isSelectable: true,
                    onCategoriesChanged: (selectedCategories) {
                      // Handle category selection
                    },
                  ),
                ],
              );
            },
          ),

        const SizedBox(height: 16),

        // Posts List Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Latest News',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              Text(
                '${postProvider.posts.length} posts',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Posts List
        if (postProvider.posts.isEmpty)
          app_error.NoDataWidget(
            title: 'No Posts Found',
            subtitle: 'Try adjusting your filters or check back later',
            icon: Icons.newspaper_outlined,
            onAction: _initializeData,
            actionLabel: 'Refresh',
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: postProvider.posts.length +
                (postProvider.isLoadingMore ? 1 : 0),
            itemBuilder: (context, index) {
              if (index == postProvider.posts.length) {
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: LinearProgressIndicator(
                    minHeight: 2.5,
                    backgroundColor: Colors.orange.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.orange[700] ?? Colors.orange,
                    ),
                  ),
                );
              }

              final post = postProvider.posts[index];
              return PostListItem(
                post: post,
                isBookmarked: post.isBookmarked,
                onTap: (post) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PostDetailScreen(post: post),
                    ),
                  );
                },
                onBookmarkTap: (post) {
                  context.read<PostProvider>().toggleBookmark(post);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        post.isBookmarked
                            ? 'Added to bookmarks'
                            : 'Removed from bookmarks',
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              );
            },
          ),

        const SizedBox(height: 24),
      ],
    );
  }
}
