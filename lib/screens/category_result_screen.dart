import 'package:flutter/material.dart';
import '../widgets/news_feed_widget.dart';

class CategoryResultScreen extends StatelessWidget {
  final int categoryId;
  final String categoryName;

  const CategoryResultScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: NewsFeedWidget(
        categoryId: categoryId,
        categoryName: categoryName,
        showFeaturedSection:
            false, // Don't show featured section for category pages
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: Text(
        categoryName,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
      ),
      centerTitle: false,
      elevation: 1,
      surfaceTintColor: Theme.of(context).colorScheme.surface,
      backgroundColor: Theme.of(context).colorScheme.surface,
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Search coming soon')),
            );
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
