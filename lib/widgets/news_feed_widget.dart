import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/post_provider.dart';
import '../models/post_model.dart';
import '../widgets/breaking_news_ticker.dart';
import '../widgets/featured_carousel.dart';
import '../widgets/post_list_item.dart';
import '../widgets/shimmer_post_loader.dart';
import '../widgets/error_widget.dart' as app_error;
import '../screens/post_detail_screen.dart';

class NewsFeedWidget extends StatefulWidget {
  final int? categoryId;
  final String categoryName;
  final bool showFeaturedSection;

  const NewsFeedWidget({
    super.key,
    required this.categoryId,
    required this.categoryName,
    this.showFeaturedSection = true,
  });

  @override
  State<NewsFeedWidget> createState() => _NewsFeedWidgetState();
}

class _NewsFeedWidgetState extends State<NewsFeedWidget> {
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

  @override
  void didUpdateWidget(NewsFeedWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If categoryId changed, refetch data
    if (oldWidget.categoryId != widget.categoryId) {
      _initializeData();
    }
  }

  void _initializeData() {
    try {
      final postProvider = context.read<PostProvider>();

      // Reset posts and page counter for new category
      postProvider.reset();

      if (widget.categoryId != null) {
        postProvider.fetchPosts(categories: [widget.categoryId!]);
      } else {
        postProvider.fetchPosts();
      }

      if (widget.showFeaturedSection) {
        postProvider.fetchFeaturedPosts();
      }
    } catch (e) {
      debugPrint('Error initializing data: $e');
    }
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
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PostProvider>(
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
        return RefreshIndicator(
          onRefresh: () async {
            _initializeData();
          },
          child: _buildNewsFeed(context, postProvider),
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return SingleChildScrollView(
      child: Column(
        children: [
          if (widget.showFeaturedSection) ...[
            const SizedBox(height: 12),
            ShimmerCarousel(),
          ],
          const SizedBox(height: 16),
          ShimmerPostLoader(itemCount: 5),
        ],
      ),
    );
  }

  Widget _buildNewsFeed(BuildContext context, PostProvider postProvider) {
    return ListView(
      controller: _scrollController,
      children: [
        // Featured Section (only for All News)
        if (widget.showFeaturedSection &&
            postProvider.featuredPosts.isNotEmpty) ...[
          BreakingNewsTicker(
            posts: postProvider.featuredPosts.take(3).toList(),
            onPostTap: (post) {
              _navigateToDetail(post);
            },
          ),
          const SizedBox(height: 8),
          FeaturedCarousel(
            posts: postProvider.featuredPosts,
            isLoading: false,
            onPostTap: (post) {
              _navigateToDetail(post);
            },
          ),
          const SizedBox(height: 16),
        ],

        // News Feed
        if (postProvider.posts.isEmpty && !postProvider.isLoading)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(
                'No news available',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: postProvider.posts.length +
                  (postProvider.isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                // Loading indicator at bottom
                if (index == postProvider.posts.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 20),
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
                    _navigateToDetail(post);
                  },
                );
              },
            ),
          ),

        const SizedBox(height: 24),
      ],
    );
  }

  void _navigateToDetail(Post post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PostDetailScreen(post: post),
      ),
    );
  }
}
