import 'package:flutter/material.dart';

// Category IDs from your WordPress site
class CategoryConfig {
  // Main Navigation Categories (Bottom Nav)
  static const int CRICKET_ID = 1;
  static const int FOOTBALL_ID = 2;
  static const int TENNIS_ID = 3;

  // Additional Categories (More Screen)
  static const int BASKETBALL_ID = 4;
  static const int RUGBY_ID = 5;
  static const int GOLF_ID = 6;
  static const int NFL_ID = 7;
  static const int RACING_ID = 8;
  static const int FIGHT_ID = 9;
  static const int ATHLETICS_ID = 10;

  // Category mapping for navigation
  static const List<CategoryTab> bottomNavCategories = [
    CategoryTab(
      id: 0, // Home (all news)
      name: 'All News',
      icon: Icons.home_outlined,
      categoryId: null,
    ),
    CategoryTab(
      id: 1,
      name: 'Cricket',
      icon: Icons.sports_cricket_outlined,
      categoryId: CRICKET_ID,
    ),
    CategoryTab(
      id: 2,
      name: 'Football',
      icon: Icons.sports_soccer_outlined,
      categoryId: FOOTBALL_ID,
    ),
    CategoryTab(
      id: 3,
      name: 'Tennis',
      icon: Icons.sports_tennis_outlined,
      categoryId: TENNIS_ID,
    ),
  ];

  // All other categories for "More" screen
  static const List<CategoryTab> moreCategories = [
    CategoryTab(
      id: 4,
      name: 'Basketball',
      icon: Icons.sports_basketball_outlined,
      categoryId: BASKETBALL_ID,
    ),
    CategoryTab(
      id: 5,
      name: 'Rugby',
      icon: Icons.sports_rugby_outlined,
      categoryId: RUGBY_ID,
    ),
    CategoryTab(
      id: 6,
      name: 'Golf',
      icon: Icons.sports_golf_outlined,
      categoryId: GOLF_ID,
    ),
    CategoryTab(
      id: 7,
      name: 'NFL',
      icon: Icons.sports_football_outlined,
      categoryId: NFL_ID,
    ),
    CategoryTab(
      id: 8,
      name: 'Racing',
      icon: Icons.speed_outlined,
      categoryId: RACING_ID,
    ),
    CategoryTab(
      id: 9,
      name: 'Fight Sports',
      icon: Icons.sports_mma_outlined,
      categoryId: FIGHT_ID,
    ),
    CategoryTab(
      id: 10,
      name: 'Athletics',
      icon: Icons.directions_run_outlined,
      categoryId: ATHLETICS_ID,
    ),
  ];

  // Get category name by ID
  static String getCategoryName(int? categoryId) {
    if (categoryId == null) return 'All News';

    final allCategories = [...bottomNavCategories, ...moreCategories];
    try {
      return allCategories
          .firstWhere((cat) => cat.categoryId == categoryId)
          .name;
    } catch (e) {
      return 'News';
    }
  }
}

class CategoryTab {
  final int id;
  final String name;
  final IconData icon;
  final int? categoryId; // null for "All News"

  const CategoryTab({
    required this.id,
    required this.name,
    required this.icon,
    required this.categoryId,
  });
}
