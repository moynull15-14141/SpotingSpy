# Implementation Guide - SportingSpy Flutter App

## Current Status
You have the complete core foundation of the SportingSpy app with:
- ✅ Project structure and organization
- ✅ Model classes (Post, Category, MediaDetails)
- ✅ API Service with full error handling
- ✅ Provider-based state management
- ✅ Beautiful theme system (Dark/Light mode)
- ✅ Home screen with all major components
- ✅ Supporting widgets (Carousel, Ticker, Category Chips, etc.)

## Next Implementation Steps

### 1. Post Detail Screen
Create `lib/screens/post_detail_screen.dart`
- Navigate when post is tapped
- Display full HTML content using `flutter_html`
- Show featured image, title, author, date
- Adjustable text size (12-24pt)
- Social sharing buttons (WhatsApp, Facebook)
- Bookmark functionality
- Related posts widget

**Key Implementation:**
```dart
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(title: Text('Article')),
    body: SingleChildScrollView(
      child: Column(
        children: [
          // Featured Image
          CachedNetworkImage(imageUrl: post.featuredMediaUrl)
          // Title & Meta
          // HTML Content with flutter_html
          // Related Posts
          // Share Buttons
        ],
      ),
    ),
  );
}
```

### 2. Search Screen
Create `lib/screens/search_screen.dart`
- Full-screen search UI
- Search as you type
- Recent searches
- Search history management
- Filter by category in search

### 3. Bookmarks Screen
Create `lib/screens/bookmarks_screen.dart`
- Display saved posts
- Local storage with Hive
- Delete bookmarks
- Sort options

### 4. Local Storage Setup
Update `lib/services/` with:
- `cache_service.dart` - Hive box management
- Handle offline reading
- Auto-sync when online

### 5. Firebase Cloud Messaging
Update `lib/services/` with:
- `firebase_service.dart` - FCM setup
- Handle push notifications
- Deep linking to posts

### 6. HTML Table Rendering for Tournaments
Create `lib/widgets/` with:
- `tournament_table_widget.dart` - Sticky table headers
- `table_scroll_view.dart` - Horizontal scrolling for wide tables

## File Navigation Guide

### To Add New Feature:

**1. Create Model (if needed)**
```
lib/models/your_model.dart
```

**2. Update API Service**
```
lib/services/api_service.dart
// Add new methods
```

**3. Create/Update Provider**
```
lib/providers/your_provider.dart
```

**4. Create Screen**
```
lib/screens/your_screen.dart
```

**5. Create Widgets (if needed)**
```
lib/widgets/your_widget.dart
```

**6. Update Navigation**
```
lib/main.dart
// Add route if needed
```

## Key File Locations

| File | Purpose |
|------|---------|
| `lib/main.dart` | App entry point |
| `lib/config/app_theme.dart` | Theme definitions |
| `lib/config/app_constants.dart` | Constants and configs |
| `lib/services/api_service.dart` | API endpoints |
| `lib/providers/*.dart` | State management |
| `lib/screens/home_screen.dart` | Main feed |
| `lib/widgets/*` | Reusable components |

## Environment Setup Checklist

- [ ] Install dependencies: `flutter pub get`
- [ ] Update `.env` with API settings
- [ ] Test API connectivity
- [ ] Run app: `flutter run`
- [ ] Test dark/light mode toggle
- [ ] Verify infinite scrolling
- [ ] Test category filtering
- [ ] Verify breaking news ticker

## API Response Examples

### Posts Response
```json
{
  "id": 1,
  "title": { "rendered": "Post Title" },
  "content": { "rendered": "<p>Content</p>" },
  "date": "2024-03-16T10:00:00",
  "author": 1,
  "featured_media": 123,
  "categories": [1, 2],
  "_embedded": {
    "wp:featuredmedia": [{ "source_url": "..." }],
    "author": [{ "name": "Author Name" }]
  }
}
```

### Categories Response
```json
{
  "id": 1,
  "name": "Cricket",
  "slug": "cricket",
  "description": "Cricket news",
  "count": 42
}
```

## Testing Checklist

- [ ] Network requests complete successfully
- [ ] Error handling displays properly
- [ ] Pagination works smoothly
- [ ] Filtering by category works
- [ ] Search returns relevant results
- [ ] Images load and cache correctly
- [ ] Bookmarks persist locally
- [ ] Dark/Light mode toggles properly
- [ ] App handles offline state

## Performance Tips

1. **Images**: Always use `cached_network_image`
2. **Lists**: Use `ListView.builder` with `physics: NeverScrollableScrollPhysics()` inside parent scroll
3. **State**: Only use `ChangeNotifier` for global state
4. **Animations**: Use `AnimatedContainer` for smooth transitions
5. **Shimmer**: Show during all data loading

## Common Issues & Solutions

**Issue**: Images not loading
- **Solution**: Verify `featured_media` and use `_embed` parameter in API calls

**Issue**: Pagination not working
- **Solution**: Ensure `ScrollController` is properly attached and limits are checked

**Issue**: State not updating
- **Solution**: Ensure `notifyListeners()` is called after state changes

**Issue**: Theme not switching
- **Solution**: Wrap with `Consumer<ThemeProvider>` and use `context.read<ThemeProvider>()`

## Useful Flutter Commands

```bash
# Get dependencies
flutter pub get

# Run app
flutter run

# Build APK
flutter build apk

# Build iOS
flutter build ios

# Run tests
flutter test

# Format code
flutter format .

# Analyze code
flutter analyze
```

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Provider Package](https://pub.dev/packages/provider)
- [WordPress REST API](https://developer.wordpress.org/rest-api/)
- [Flutter HTML](https://pub.dev/packages/flutter_html)
- [Firebase Flutter](https://firebase.flutter.dev/)

---

Happy coding! 🚀
