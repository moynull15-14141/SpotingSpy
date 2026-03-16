class AppConstants {
  // API
  static const String baseUrl = 'https://sportingspy.com/wp-json/wp/v2';
  static const int postsPerPage = 10;
  static const Duration apiTimeout = Duration(seconds: 10);

  // App Info
  static const String appName = 'SportingSpy';
  static const String appVersion = '1.0.0';

  // Local Storage Keys
  static const String bookmarkedPostsKey = 'bookmarked_posts';
  static const String themeModeKey = 'theme_mode';
  static const String fontSizeKey = 'font_size';
  static const String lastRefreshKey = 'last_refresh';

  // Hive Box Names
  static const String postsBoxName = 'posts';
  static const String categoriesBoxName = 'categories';
  static const String bookmarksBoxName = 'bookmarks';

  // Default Values
  static const double defaultFontSize = 16.0;
  static const double minFontSize = 12.0;
  static const double maxFontSize = 24.0;

  // Pagination
  static const int initialPage = 1;
  static const int pageSize = 10;

  // Animation Durations
  static const Duration shortDuration = Duration(milliseconds: 300);
  static const Duration mediumDuration = Duration(milliseconds: 500);
  static const Duration longDuration = Duration(milliseconds: 1000);

  // UI Dimensions
  static const double appBarHeight = 56.0;
  static const double bottomNavHeight = 56.0;
  static const double horizontalPadding = 16.0;
  static const double verticalPadding = 12.0;

  // Breaking News Update Interval
  static const Duration breakingNewsUpdateInterval = Duration(seconds: 30);

  // Featured Posts Count
  static const int featuredPostsCount = 5;

  // Maximum Posts to Cache Locally
  static const int maxCachedPosts = 100;
}
