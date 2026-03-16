import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/category_config.dart';
import '../providers/theme_provider.dart';
import '../widgets/news_feed_widget.dart';
import 'more_screen.dart';
import 'live_score_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _onNavItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomNavPages = _buildPages();

    return Scaffold(
      appBar: _buildAppBar(context),
      body: IndexedStack(
        index: _selectedIndex,
        children: bottomNavPages,
      ),
      bottomNavigationBar: _buildBottomNavigationBar(context),
    );
  }

  BottomNavigationBar _buildBottomNavigationBar(BuildContext context) {
    // Calculate which index to show as selected
    // If _selectedIndex is 0-4, show that index
    // The More button is at position 5 but should only be "active" temporarily when tapped
    int displayIndex = _selectedIndex < 5 ? _selectedIndex : 0;

    return BottomNavigationBar(
      currentIndex: displayIndex,
      type: BottomNavigationBarType.fixed,
      items: [
        // All News
        BottomNavigationBarItem(
          icon: Icon(
            Icons.home_outlined,
            color: _selectedIndex == 0
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline,
          ),
          activeIcon: Icon(
            Icons.home,
            color: Theme.of(context).colorScheme.primary,
          ),
          label: 'All News',
        ),
        // Live Scores
        BottomNavigationBarItem(
          icon: Icon(
            Icons.live_tv_outlined,
            color: _selectedIndex == 1
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.outline,
          ),
          activeIcon: Icon(
            Icons.live_tv,
            color: Theme.of(context).colorScheme.primary,
          ),
          label: 'Live Scores',
        ),
        // Cricket, Football, Tennis (skip first item which is "All News" - already added above)
        ...CategoryConfig.bottomNavCategories
            .skip(1)
            .toList()
            .asMap()
            .entries
            .map((entry) {
          final index = entry.key + 2; // Offset by 2 for All News + Live Scores
          final category = entry.value;
          return _buildNavItem(context, category, _selectedIndex == index);
        }),
        // More
        BottomNavigationBarItem(
          icon: Icon(
            Icons.more_horiz,
            color: Theme.of(context).colorScheme.outline,
          ),
          activeIcon: Icon(
            Icons.more_horiz,
            color: Theme.of(context).colorScheme.primary,
          ),
          label: 'More',
        ),
      ],
      onTap: (index) {
        if (index == 5) {
          // More button tapped - navigate without changing _selectedIndex
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const MoreScreen()),
          );
        } else {
          _onNavItemTapped(index);
        }
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    String title;

    switch (_selectedIndex) {
      case 0:
        title = 'All News';
        break;
      case 1:
        title = 'Live Scores';
        break;
      case 2:
        title = 'Cricket';
        break;
      case 3:
        title = 'Football';
        break;
      case 4:
        title = 'Tennis';
        break;
      default:
        title = 'Sports';
    }

    return AppBar(
      title: Text(
        title,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
      ),
      centerTitle: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Search coming soon')),
            );
          },
          tooltip: 'Search news',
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
              tooltip: themeProvider.isDarkMode ? 'Light mode' : 'Dark mode',
            );
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  List<Widget> _buildPages() {
    return [
      // Home (All News)
      NewsFeedWidget(
        key: const ValueKey('all-news'),
        categoryId: null,
        categoryName: 'All News',
        showFeaturedSection: true,
      ),
      // Live Scores
      const LiveScoreScreen(),
      // Cricket
      NewsFeedWidget(
        key: const ValueKey('cricket'),
        categoryId: CategoryConfig.CRICKET_ID,
        categoryName: 'Cricket',
        showFeaturedSection: false,
      ),
      // Football
      NewsFeedWidget(
        key: const ValueKey('football'),
        categoryId: CategoryConfig.FOOTBALL_ID,
        categoryName: 'Football',
        showFeaturedSection: false,
      ),
      // Tennis
      NewsFeedWidget(
        key: const ValueKey('tennis'),
        categoryId: CategoryConfig.TENNIS_ID,
        categoryName: 'Tennis',
        showFeaturedSection: false,
      ),
    ];
  }

  BottomNavigationBarItem _buildNavItem(
    BuildContext context,
    CategoryTab category,
    bool isSelected,
  ) {
    return BottomNavigationBarItem(
      icon: Icon(
        category.icon,
        color: isSelected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.outline,
      ),
      activeIcon: Icon(
        category.icon,
        color: Theme.of(context).colorScheme.primary,
      ),
      label: category.name,
    );
  }
}
