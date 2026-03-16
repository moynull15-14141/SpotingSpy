# SportingSpy - Flutter News App

A professional, high-performance Flutter news app for SportingSpy featuring a futuristic, clean UI with sports-centric design. The app integrates with WordPress REST API to deliver breaking news, featured content, and filterable news feeds.

## Features

### Core Features
- ✨ **Breaking News Ticker** - Auto-scrolling breaking news at the top
- 🎠 **Featured Image Carousel** - Beautiful slider for top 5 posts
- 📱 **Category Filtering** - Dynamic sports category chips for filtering
- ♻️ **Infinite Scrolling** - Seamless pagination with load more functionality
- 🌙 **Dark/Light Mode** - Beautiful theme support (defaults to dark mode)
- 🔍 **Search Functionality** - Full-text search across posts
- 📰 **Responsive Feed** - Clean list view with images, titles, and metadata

### Advanced Features
- 🔔 **Push Notifications** - Firebase Cloud Messaging integration (setup ready)
- 📖 **Offline Reading** - Sqflite/Hive support for offline caching
- ⭐ **Bookmarks** - Save posts for later reading
- 🎨 **HTML Content** - flutter_html rendering for complex content
- 📊 **Tournament Schedules** - Responsive table handling
- 📸 **Cached Images** - Fast loading with cached_network_image
- ✨ **Shimmer Effects** - Professional skeleton loaders

## Architecture

```
lib/
├── config/           # App configuration, themes, constants
├── models/          # Data models (Post, Category, MediaDetails)
├── services/        # API service and error handling
├── providers/       # Provider state management
├── screens/         # App screens (Home, Post Detail, Search)
└── widgets/         # Reusable widgets and components
```

## Quick Start

### Prerequisites
- Flutter 3.0+
- Dart 3.0+
- Android Studio / Xcode

### Installation

1. **Clone the repository**
```bash
cd sportingspy
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Configure environment**
- Copy `.env` template and add your configuration
- Update `lib/config/app_constants.dart` if needed

4. **Run the app**
```bash
flutter run
```

## API Integration

### Base URL
```
https://sportingspy.com/wp-json/wp/v2
```

### Endpoints Used
- `/posts` - Fetch posts with pagination and filtering
- `/posts?search=` - Search posts
- `/categories` - Get sport categories
- `/media/{id}` - Fetch media details
- `/posts?sticky=true` - Get featured posts

### Usage Example
```dart
final apiService = APIService();

// Fetch posts
final posts = await apiService.getPosts(page: 1);

// Search posts
final results = await apiService.searchPosts(query: 'cricket');

// Get categories
final categories = await apiService.getCategories();

// Get featured posts
final featured = await apiService.getFeaturedPosts(limit: 5);
```

## State Management (Provider)

### PostProvider
- Manages news feed state
- Handles pagination and filtering
- Manages search functionality
- Bookmark management

```dart
context.read<PostProvider>().fetchPosts();
context.read<PostProvider>().loadMorePosts();
context.read<PostProvider>().searchPosts(query);
```

### CategoryProvider
- Manages category data
- Handles category selection
- Provides filtering capability

```dart
context.read<CategoryProvider>().fetchCategories();
context.read<CategoryProvider>().toggleCategory(id);
```

### ThemeProvider
- Dark/Light mode toggle
- Default dark mode for sports aesthetic

```dart
context.read<ThemeProvider>().toggleTheme();
```

## Theming

### Light Theme
- Primary: #1A73E8 (Blue)
- Accent: #FF6B35 (Orange)
- Background: #FAFAFA

### Dark Theme (Default)
- Primary: #4A9EFF (Light Blue)
- Accent: #FF8A50 (Light Orange)
- Background: #0D0D0D

### Custom Fonts
- **Urbanist** - Modern, geometric font family used throughout the app

## Dependencies

### State Management
- `provider: ^6.1.0` - Reactive state management

### API & HTTP
- `http: ^1.1.0` - HTTP client for API calls
- `logger: ^2.0.0` - Structured logging

### UI & Design
- `carousel_slider: ^4.2.1` - Featured carousel
- `shimmer: ^3.0.0` - Skeleton loaders
- `cached_network_image: ^3.3.0` - Image caching
- `flutter_html: ^3.0.0` - HTML rendering

### Storage
- `sqflite: ^2.3.0` - Local database
- `hive: ^2.2.0` - Fast key-value storage
- `path_provider: ^2.1.0` - File system access

### Firebase
- `firebase_core: ^2.24.0` - Firebase setup
- `firebase_messaging: ^14.7.0` - Push notifications

### Utilities
- `intl: ^0.19.0` - Internationalization
- `share_plus: ^7.2.0` - Social sharing
- `url_launcher: ^6.2.0` - URL handling
- `connectivity_plus: ^5.0.0` - Connectivity detection

## Error Handling

The app includes robust error handling:
- Network timeout errors
- Connection failures
- Server errors (4xx, 5xx)
- Empty responses
- JSON parsing errors

Custom `ErrorWidget` and `NoDataWidget` for user-friendly error display.

## Next Steps & TODO

### Phase 1 - Complete (Core Foundation)
- ✅ API integration with WordPress REST API
- ✅ Model classes and data structures
- ✅ Provider-based state management
- ✅ Home screen with all major components
- ✅ Dark/Light theme support

### Phase 2 - In Progress
- ⏳ Post detail screen with HTML content rendering
- ⏳ Search screen implementation
- ⏳ Bookmark/Save for later functionality
- ⏳ Local caching with Hive

### Phase 3 - Coming Soon
- ⏹️ Firebase Cloud Messaging setup
- ⏹️ Offline reading support
- ⏹️ Image optimization and lazy loading
- ⏹️ Social sharing integration
- ⏹️ Tournament schedule table rendering

## Firebase Setup

To enable push notifications:

1. Create a Firebase project at [firebase.google.com](https://firebase.google.com)
2. Add Android and iOS apps to your project
3. Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
4. Follow Firebase documentation for Flutter setup
5. Uncomment Firebase initialization in `main.dart`

## Performance Optimization

- **Image Caching** - Automatic with `cached_network_image`
- **Lazy Loading** - Pagination prevents loading all posts at once
- **Shimmer Effects** - Better perceived performance
- **Code Splitting** - Modular architecture for efficient compilation

## UI Components

### BreakingNewsTicker
Auto-rotating news headline with gradient background and trending indicator.

### FeaturedCarousel
Swipeable carousel with beautiful image overlays and meta information.

### CategoryChips
Filterable sport category chips with emoji icons and selection states.

### PostListItem
Card-based post display with image, title, excerpt, and metadata.

### ShimmerPostLoader
Professional skeleton loaders for async content.

## Testing

Ready for integration with:
- **Unit Tests** - Model and service layer testing
- **Widget Tests** - Component testing
- **Integration Tests** - End-to-end flows

## Contributing

1. Create a feature branch
2. Make your changes
3. Test thoroughly
4. Submit a pull request

## License

This project is proprietary and confidential for SportingSpy.

## Support

For issues, questions, or suggestions:
1. Check existing issues
2. Create a detailed bug report
3. Include device info and logs

---

Build with ❤️ using Flutter and Provider
