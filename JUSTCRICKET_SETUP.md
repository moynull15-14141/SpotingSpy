# JustCricket API Integration Guide

## ✅ Setup Completed

Your SportingSpy app now has **JustCricket API** integration for live cricket scores!

### API Configuration

- **API Endpoint:** `https://api.just-cricket.com/v1/match`
- **API Key:** `d614c54d-5b12-446a-81cb-3291a650ac9f`
- **Service File:** [lib/services/just_cricket_service.dart](../lib/services/just_cricket_service.dart)

### What's Included

#### 1. **JustCricket Service** (`just_cricket_service.dart`)
   - `fetchLiveMatches()` - Get all live cricket matches
   - `fetchUpcomingMatches()` - Get upcoming cricket matches
   - `fetchAllMatches()` - Get both live and upcoming matches
   - `validateApiKey()` - Test API key validity
   - Smart parsing of different API response formats

#### 2. **Updated API Service** (`api_service.dart`)
   - Integrated JustCricket API into `fetchLiveScores()`
   - Falls back to mock data if API is unavailable
   - Sport-specific fetching with `fetchLiveScoresBySport('cricket')`

#### 3. **Live Score Page** (`screens/live_score_screen.dart`)
   - Already configured to display cricket scores
   - Shows live matches with scores, overs, status
   - Search functionality for matches, teams, leagues
   - Real-time updates ready

### Features

✅ **Live Cricket Matches**
- Match scores and status
- Overs and innings information
- Team names and country flags
- Run rate and match summaries

✅ **Upcoming Cricket Matches**
- Scheduled matches
- Detailed league and venue information
- Match types (Test, ODI, T20, etc.)

✅ **Error Handling**
- Automatic fallback to mock data
- Detailed error logging
- API key validation

✅ **Data Parsing**
- Handles multiple API response formats
- Country flag emojis for teams
- Safe null handling

### Usage Example

```dart
// In your provider or widget
final service = JustCricketService();

// Fetch live cricket matches
final liveMatches = await service.fetchLiveMatches();

// Fetch upcoming matches
final upcomingMatches = await service.fetchUpcomingMatches();

// Validate API key
final isValid = await service.validateApiKey();

// Fetch by sport (cricket)
final cricketMatches = await apiService.fetchLiveScoresBySport('cricket');
```

### API Response Handling

The service automatically handles different response formats:

```dart
// Format 1: Array
[{ match1 }, { match2 }]

// Format 2: Object with 'matches' key
{ "matches": [{ match1 }, { match2 }] }

// Format 3: Object with 'data' key
{ "data": [{ match1 }, { match2 }] }
```

### Country Flags Supported

The service includes flag emojis for 30+ cricket nations:
- 🇮🇳 India
- 🇦🇺 Australia
- 🇵🇰 Pakistan
- 🇬🇧 England
- 🇿🇦 South Africa
- 🇱🇰 Sri Lanka
- 🇳🇿 New Zealand
- 🇧🇩 Bangladesh
- 🇦🇫 Afghanistan
- And more...

### Testing the Integration

1. **Run the app:**
   ```bash
   flutter run
   ```

2. **Navigate to Live Score Screen** to see cricket matches from JustCricket API

3. **Check logs** for API responses and any errors

4. **Test with different match statuses:**
   - Live matches
   - Upcoming matches
   - Search for specific teams or leagues

### Troubleshooting

**Issue:** Getting 401 error (Authentication failed)
- **Solution:** Check if API key is correct in `just_cricket_service.dart`

**Issue:** No matches showing
- **Solution:** Check if API endpoint is reachable and returning data

**Issue:** Incorrect team names or scores
- **Solution:** Verify API response format matches expected fields

### Future Enhancements

- Add other cricket APIs for redundancy
- Implement WebSocket for real-time updates
- Add ball-by-ball commentary
- Add player statistics and predictions
- Add fantasy cricket scoring
- Multi-sport support (football, tennis, etc.)

### Files Modified

- ✅ `lib/services/just_cricket_service.dart` (NEW)
- ✅ `lib/services/api_service.dart` (UPDATED)
- ✅ `lib/main.dart` (Already configured)
- ✅ `lib/providers/live_score_provider.dart` (Already configured)

### Next Steps

1. Test the integration by running the app
2. Verify cricket matches appear on the live score screen
3. Monitor the API usage and plan for quota management
4. Consider adding caching for better performance
5. Add other sports APIs as needed

---

**Setup Date:** March 28, 2026
**API Key Status:** ✅ Configured and Ready
