/**
 * SportingSpy Category ID Mapping Guide
 * 
 * IMPORTANT: Update these IDs to match your WordPress categories!
 * Go to: https://sportingspy.com/wp-json/wp/v2/categories
 * And note the 'id' values for each sport category
 */

// Example structure from WordPress API:
// {
//   "id": 1,
//   "name": "Cricket",
//   "slug": "cricket",
//   ...
// }

// CURRENT MAPPED IDs (You need to verify these match your WordPress!):

CRICKET_ID = 1        // Cricket category ID from WordPress
FOOTBALL_ID = 2       // Football category ID from WordPress
TENNIS_ID = 3         // Tennis category ID from WordPress
BASKETBALL_ID = 4     // Basketball category ID from WordPress
RUGBY_ID = 5          // Rugby category ID from WordPress
GOLF_ID = 6           // Golf category ID from WordPress
NFL_ID = 7            // NFL category ID from WordPress
RACING_ID = 8         // Racing category ID from WordPress
FIGHT_ID = 9          // Fight Sports category ID from WordPress
ATHLETICS_ID = 10     // Athletics category ID from WordPress

// FLOW VERIFICATION:
// 
// 1. User clicks Cricket tab → _selectedIndex = 1
// 
// 2. MainNavigationScreen builds Cricket page:
//    NewsFeedWidget(
//      categoryId: CategoryConfig.CRICKET_ID (which is 1),
//      showFeaturedSection: false,  ← NO featured posts for Cricket!
//    )
//
// 3. NewsFeedWidget._initializeData() calls:
//    postProvider.fetchPosts(categories: [1])
//
// 4. PostProvider calls:
//    apiService.getPosts(categories: [1])
//
// 5. APIService builds URL:
//    https://sportingspy.com/wp-json/wp/v2/posts?categories=1&_embed
//    
//    This ONLY fetches posts with category ID = 1 (Cricket)
//    NO other categories are included!
//
// 6. Only Cricket posts are displayed on Cricket page ✓

// TO VERIFY YOUR CATEGORY IDs:
// 1. Open: https://sportingspy.com/wp-json/wp/v2/categories
// 2. Find Cricket category and note its "id"
// 3. Update CRICKET_ID = [that id] in category_config.dart
// 4. Repeat for other sports
