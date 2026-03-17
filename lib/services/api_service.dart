import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:logger/logger.dart';
import 'package:flutter/foundation.dart';
import '../models/post_model.dart';
import '../models/category_model.dart' as category_model;
import '../models/media_details_model.dart';
import '../models/live_score_model.dart';
import 'error_handler.dart';

// Background parsing functions
List<Post> _parsePostsJson(String jsonString) {
  try {
    final List<dynamic> data = json.decode(jsonString) as List<dynamic>;
    return data
        .map((post) {
          try {
            return Post.fromJson(post as Map<String, dynamic>);
          } catch (e) {
            return null;
          }
        })
        .whereType<Post>()
        .toList();
  } catch (e) {
    return [];
  }
}

List<category_model.Category> _parseCategoriesJson(String jsonString) {
  try {
    final List<dynamic> data = json.decode(jsonString) as List<dynamic>;
    return data
        .map((cat) {
          try {
            return category_model.Category.fromJson(
                cat as Map<String, dynamic>);
          } catch (e) {
            return null;
          }
        })
        .whereType<category_model.Category>()
        .toList();
  } catch (e) {
    return [];
  }
}

class APIService {
  static const String baseUrl = 'https://sportingspy.com/wp-json/wp/v2';
  static const int postsPerPage = 10;

  final http.Client _httpClient;
  final Logger _logger = Logger();

  APIService({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  // ==================== POSTS ====================

  Future<List<Post>> getPosts({
    int page = 1,
    List<int>? categories,
    bool withEmbed = true,
  }) async {
    try {
      _logger.i('Fetching posts - Page: $page, Categories: $categories');

      String url = '$baseUrl/posts?page=$page&per_page=$postsPerPage&_embed';

      if (categories != null && categories.isNotEmpty) {
        url += '&categories=${categories.join(',')}';
      }

      final response = await _httpClient.get(Uri.parse(url)).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          _logger.e('Posts request timeout after 15 seconds');
          throw APIException('Request timeout', 'timeout');
        },
      );

      if (response.statusCode == 200) {
        try {
          // Parse JSON on background isolate to avoid blocking UI
          final validPosts = await compute(_parsePostsJson, response.body);
          _logger.d('Posts fetched successfully: ${validPosts.length} posts');
          return validPosts;
        } catch (e) {
          _logger.e('Error decoding response: $e');
          throw APIException('Invalid response format', 'invalid_response');
        }
      } else if (response.statusCode == 404) {
        _logger.w('Posts endpoint returned 404');
        return [];
      } else {
        _logger.e('Posts request failed with status ${response.statusCode}');
        throw APIException(
            'Failed to fetch posts (${response.statusCode})', 'server_error');
      }
    } catch (e) {
      _logger.e('Error fetching posts', error: e);
      rethrow;
    }
  }

  Future<List<Post>> searchPosts({
    required String query,
    int page = 1,
    bool withEmbed = true,
  }) async {
    try {
      _logger.i('Searching posts: $query');

      final url =
          '$baseUrl/posts?page=$page&per_page=$postsPerPage&search=${Uri.encodeComponent(query)}&_embed';

      final response = await _httpClient.get(Uri.parse(url)).timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw APIException('Request timeout', 'timeout'),
          );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _logger.d('Search results: ${data.length} posts found');
        return data
            .map((post) => Post.fromJson(post as Map<String, dynamic>))
            .toList();
      } else {
        throw APIException('Search failed', 'search_error');
      }
    } catch (e) {
      _logger.e('Error searching posts', error: e);
      rethrow;
    }
  }

  Future<Post> getPostById(int id) async {
    try {
      _logger.i('Fetching post: $id');

      final url = '$baseUrl/posts/$id?_embed';

      final response = await _httpClient.get(Uri.parse(url)).timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw APIException('Request timeout', 'timeout'),
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        _logger.d('Post fetched: ${data['title']}');
        return Post.fromJson(data);
      } else if (response.statusCode == 404) {
        throw APIException('Post not found', 'not_found');
      } else {
        throw APIException('Failed to fetch post', 'server_error');
      }
    } catch (e) {
      _logger.e('Error fetching post by id', error: e);
      rethrow;
    }
  }

  // ==================== CATEGORIES ====================

  Future<List<category_model.Category>> getCategories() async {
    try {
      _logger.i('Fetching categories');

      final url = '$baseUrl/categories?per_page=100';

      late http.Response response;
      try {
        response = await _httpClient.get(Uri.parse(url)).timeout(
              const Duration(seconds: 10),
            );
      } on TimeoutException {
        _logger.e('Categories request timeout');
        return [];
      }

      if (response.statusCode == 200) {
        try {
          // Parse JSON on background isolate to avoid blocking UI
          final categories = await compute(_parseCategoriesJson, response.body);
          _logger.d('Categories fetched: ${categories.length} categories');
          return categories;
        } catch (e) {
          _logger.e('Error decoding categories: $e');
          return [];
        }
      } else {
        _logger.w('Failed to fetch categories');
        return [];
      }
    } catch (e) {
      _logger.e('Error fetching categories', error: e);
      return [];
    }
  }

  Future<category_model.Category> getCategoryById(int id) async {
    try {
      _logger.i('Fetching category: $id');

      final url = '$baseUrl/categories/$id';

      final response = await _httpClient.get(Uri.parse(url)).timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw APIException('Request timeout', 'timeout'),
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        return category_model.Category.fromJson(data);
      } else {
        throw APIException('Category not found', 'not_found');
      }
    } catch (e) {
      _logger.e('Error fetching category by id', error: e);
      rethrow;
    }
  }

  // ==================== MEDIA ====================

  Future<MediaDetails> getMediaById(int id) async {
    try {
      _logger.i('Fetching media: $id');

      final url = '$baseUrl/media/$id';

      final response = await _httpClient.get(Uri.parse(url)).timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw APIException('Request timeout', 'timeout'),
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        return MediaDetails.fromJson(data);
      } else {
        throw APIException('Media not found', 'not_found');
      }
    } catch (e) {
      _logger.e('Error fetching media by id', error: e);
      rethrow;
    }
  }

  Future<String> resolveMediaUrl(int mediaId) async {
    try {
      final media = await getMediaById(mediaId);
      return media.sourceUrl;
    } catch (e) {
      _logger.w('Failed to resolve media URL for id: $mediaId');
      return '';
    }
  }

  // ==================== FEATURED POSTS ====================

  Future<List<Post>> getFeaturedPosts({int limit = 5}) async {
    try {
      _logger.i('Fetching featured posts');

      final url = '$baseUrl/posts?per_page=$limit&sticky=true&_embed';

      late http.Response response;
      try {
        response = await _httpClient.get(Uri.parse(url)).timeout(
              const Duration(seconds: 10),
            );
      } on TimeoutException {
        _logger.e('Featured posts request timeout');
        return [];
      }

      if (response.statusCode == 200) {
        try {
          // Parse JSON on background isolate to avoid blocking UI
          final posts = await compute(_parsePostsJson, response.body);
          _logger.d('Featured posts fetched: ${posts.length}');
          return posts;
        } catch (e) {
          _logger.e('Error decoding featured posts: $e');
          return [];
        }
      } else {
        _logger.w('Failed to fetch featured posts');
        return [];
      }
    } catch (e) {
      _logger.e('Error fetching featured posts', error: e);
      return [];
    }
  }

  // ==================== LIVE SCORES ====================

  /// Fetch live scores for all sports
  /// Uses mock data - Replace with actual API integration
  /// Recommended APIs:
  /// - CricketAPI (cricket.sportmonks.com) - Free tier
  /// - RapidAPI - ESPN/API-Football (rapidapi.com)
  /// - cricapi.com - Free cricket API
  Future<List<LiveMatch>> fetchLiveScores() async {
    try {
      _logger.i('Fetching live scores for all sports');

      // TODO: Replace with actual API call
      // Example: https://api.cricapi.com/v1/matches?apikey=YOUR_KEY&status=live

      // For now, returning mock data structure
      // In production, fetch from: cricapi.com, api-football.com, espn-api, etc.

      await Future.delayed(const Duration(milliseconds: 500));

      final mockMatches = [
        LiveMatch(
          id: '1',
          title: 'India vs Australia',
          sport: 'Cricket',
          status: 'Live',
          statusShort: 'Live',
          score1: '156/4',
          score2: '0/0',
          team1: 'India',
          team2: 'Australia',
          overs: '15.3',
          inning: 'India Inning 1',
          league: 'ICC World Cup',
          venue: 'Sydney Cricket Ground',
          matchType: 'ODI',
          startTime: DateTime.now(),
          team1Logo: '🇮🇳',
          team2Logo: '🇦🇺',
          sportIcon: '🏏',
          runRate: 10,
          summary: 'India batting first, strong start',
        ),
        LiveMatch(
          id: '2',
          title: 'Manchester United vs Liverpool',
          sport: 'Football',
          status: 'Live',
          statusShort: 'Live',
          score1: '2',
          score2: '1',
          team1: 'Manchester United',
          team2: 'Liverpool',
          league: 'Premier League',
          venue: 'Old Trafford',
          matchType: 'League Match',
          startTime: DateTime.now(),
          team1Logo: '🇬🇧',
          team2Logo: '🇬🇧',
          sportIcon: '⚽',
          summary: '67th minute: United leading 2-1',
        ),
        LiveMatch(
          id: '3',
          title: 'Djokovic vs Alcaraz',
          sport: 'Tennis',
          status: 'Upcoming',
          statusShort: 'Upcoming',
          score1: '0',
          score2: '0',
          team1: 'Novak Djokovic',
          team2: 'Carlos Alcaraz',
          league: 'Wimbledon Championships',
          venue: 'Centre Court, Wimbledon',
          matchType: 'Grand Slam',
          startTime: DateTime.now().add(const Duration(hours: 2)),
          team1Logo: '🇷🇸',
          team2Logo: '🇪🇸',
          sportIcon: '🎾',
          summary: 'Starts in 2 hours',
        ),
      ];

      _logger.d('Live scores fetched: ${mockMatches.length} matches');
      return mockMatches;
    } catch (e) {
      _logger.e('Error fetching live scores', error: e);
      rethrow;
    }
  }

  /// Fetch live scores for specific sport
  Future<List<LiveMatch>> fetchLiveScoresBySport(String sport) async {
    try {
      _logger.i('Fetching live scores for sport: $sport');

      final allMatches = await fetchLiveScores();
      final filtered = allMatches
          .where((match) => match.sport.toLowerCase() == sport.toLowerCase())
          .toList();

      _logger.d('Filtered matches for $sport: ${filtered.length}');
      return filtered;
    } catch (e) {
      _logger.e('Error fetching live scores by sport', error: e);
      rethrow;
    }
  }

  /// Fetch detailed match information
  Future<MatchDetail> fetchMatchDetail(String matchId) async {
    try {
      _logger.i('Fetching detailed info for match: $matchId');

      // TODO: Replace with actual API call for detailed match data
      // This should fetch ball-by-ball updates, lineups, venue info, etc.

      await Future.delayed(const Duration(milliseconds: 300));

      // Mock detailed match data for all match IDs
      LiveMatch match;
      if (matchId == '1') {
        match = LiveMatch(
          id: '1',
          title: 'India vs Australia',
          sport: 'Cricket',
          status: 'Live',
          statusShort: 'Live',
          score1: '156/4',
          score2: '0/0',
          team1: 'India',
          team2: 'Australia',
          overs: '15.3',
          inning: 'India Inning 1',
          league: 'ICC World Cup',
          venue: 'Sydney Cricket Ground',
          matchType: 'ODI',
          startTime: DateTime.now(),
          team1Logo: '🇮🇳',
          team2Logo: '🇦🇺',
          sportIcon: '🏏',
          runRate: 10,
        );
      } else if (matchId == '2') {
        match = LiveMatch(
          id: '2',
          title: 'Manchester United vs Liverpool',
          sport: 'Football',
          status: 'Live',
          statusShort: 'Live',
          score1: '2',
          score2: '1',
          team1: 'Manchester United',
          team2: 'Liverpool',
          overs: null,
          inning: null,
          league: 'Premier League',
          venue: 'Old Trafford',
          matchType: 'League Match',
          startTime: DateTime.now(),
          team1Logo: '🇬🇧',
          team2Logo: '🇬🇧',
          sportIcon: '⚽',
          runRate: 0,
        );
      } else if (matchId == '3') {
        match = LiveMatch(
          id: '3',
          title: 'Djokovic vs Alcaraz',
          sport: 'Tennis',
          status: 'Upcoming',
          statusShort: 'Upcoming',
          score1: '0',
          score2: '0',
          team1: 'Novak Djokovic',
          team2: 'Carlos Alcaraz',
          overs: null,
          inning: null,
          league: 'Wimbledon Championships',
          venue: 'Centre Court, Wimbledon',
          matchType: 'Grand Slam',
          startTime: DateTime.now().add(const Duration(hours: 2)),
          team1Logo: '🇷🇸',
          team2Logo: '🇪🇸',
          sportIcon: '🎾',
          runRate: 0,
        );
      } else {
        // Unknown match, return minimal mock
        match = LiveMatch(
          id: matchId,
          title: 'Unknown Match',
          sport: 'Unknown',
          status: 'Upcoming',
          statusShort: 'Upcoming',
          score1: '-',
          score2: '-',
          team1: 'Team 1',
          team2: 'Team 2',
          overs: null,
          inning: null,
          league: 'Unknown League',
          venue: null,
          matchType: null,
          startTime: DateTime.now(),
          team1Logo: '',
          team2Logo: '',
          sportIcon: '⚽',
          runRate: 0,
        );
      }

      final mockDetail = MatchDetail(
        matchId: matchId,
        match: match,
        ballUpdates: match.sport == 'Cricket'
            ? [
                BallByBallUpdate(
                  ball: 3,
                  over: 15,
                  bowler: 'Pat Cummins',
                  batter: 'Virat Kohli',
                  runs: 2,
                  description: 'Scored 2 runs off the bowler',
                ),
                BallByBallUpdate(
                  ball: 2,
                  over: 15,
                  bowler: 'Pat Cummins',
                  batter: 'Virat Kohli',
                  runs: 0,
                  description: 'Defended the ball',
                ),
              ]
            : [],
        team1Lineup: match.sport == 'Cricket'
            ? TeamLineup(
                teamName: 'India',
                players: [
                  'Virat Kohli',
                  'Rohit Sharma',
                  'KL Rahul',
                  'Suryakumar Yadav'
                ],
                captain: 'Rohit Sharma',
                wicketkeeper: 'Rishabh Pant',
              )
            : null,
        team2Lineup: match.sport == 'Cricket'
            ? TeamLineup(
                teamName: 'Australia',
                players: [
                  'David Warner',
                  'Steve Smith',
                  'Marnus Labuschagne',
                  'Cameron Green'
                ],
                captain: 'Pat Cummins',
                wicketkeeper: 'Alex Carey',
              )
            : null,
        venue: match.venue ?? '',
        tossInfo: match.sport == 'Cricket'
            ? 'India won the toss and chose to bat'
            : null,
        condition: match.sport == 'Cricket' ? 'Clear, Temperature: 25°C' : null,
      );

      _logger.d('Match detail fetched for: $matchId');
      return mockDetail;
    } catch (e) {
      _logger.e('Error fetching match detail', error: e);
      rethrow;
    }
  }
}
