import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:logger/logger.dart';
import '../models/live_score_model.dart';
import '../models/cricket_model.dart';
import 'error_handler.dart';

class JustCricketService {
  static const String baseUrl =
      'https://api.cricapi.com/v1/cricScore?apikey=d614c54d-5b12-446a-81cb-3291a650ac9f';
  static const String apiKey = 'd614c54d-5b12-446a-81cb-3291a650ac9f';

  final http.Client _httpClient;
  final Logger _logger = Logger();

  JustCricketService({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  /// Fetch live cricket matches from JustCricket API
  Future<List<LiveMatch>> fetchLiveMatches() async {
    try {
      _logger.i('Fetching live cricket matches from JustCricket API');

      final response = await _httpClient
          .get(
        Uri.parse('$baseUrl/v1/match').replace(
          queryParameters: {
            'apikey': apiKey,
            'status': 'live',
          },
        ),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          _logger.e('JustCricket API request timeout after 15 seconds');
          throw APIException('Request timeout', 'timeout');
        },
      );

      if (response.statusCode == 200) {
        try {
          final jsonData = json.decode(response.body);

          // Handle different response formats
          List<dynamic> matchesData = [];

          if (jsonData is List) {
            matchesData = jsonData;
          } else if (jsonData is Map && jsonData.containsKey('matches')) {
            matchesData = jsonData['matches'] as List<dynamic>? ?? [];
          } else if (jsonData is Map && jsonData.containsKey('data')) {
            matchesData = jsonData['data'] as List<dynamic>? ?? [];
          }

          final matches = matchesData
              .map((match) {
                try {
                  return _parseJustCricketMatch(match as Map<String, dynamic>);
                } catch (e) {
                  _logger.w('Error parsing match data: $e');
                  return null;
                }
              })
              .whereType<LiveMatch>()
              .toList();

          _logger.d('Live cricket matches fetched: ${matches.length}');
          return matches;
        } catch (e) {
          _logger.e('Error decoding JustCricket response: $e');
          throw APIException('Invalid response format', 'invalid_response');
        }
      } else if (response.statusCode == 401) {
        _logger.e('JustCricket API: Authentication failed - Invalid API key');
        throw APIException('Invalid API key', 'auth_error');
      } else if (response.statusCode == 404) {
        _logger.w('JustCricket API: No matches found');
        return [];
      } else {
        _logger.e(
            'JustCricket API request failed with status ${response.statusCode}');
        throw APIException(
          'Failed to fetch cricket matches (${response.statusCode})',
          'server_error',
        );
      }
    } catch (e) {
      _logger.e('Error fetching live cricket matches', error: e);
      rethrow;
    }
  }

  /// Fetch upcoming cricket matches
  Future<List<LiveMatch>> fetchUpcomingMatches() async {
    try {
      _logger.i('Fetching upcoming cricket matches from JustCricket API');

      final response = await _httpClient
          .get(
        Uri.parse('$baseUrl/v1/match').replace(
          queryParameters: {
            'apikey': apiKey,
            'status': 'upcoming',
          },
        ),
      )
          .timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          _logger.e('JustCricket API request timeout after 15 seconds');
          throw APIException('Request timeout', 'timeout');
        },
      );

      if (response.statusCode == 200) {
        try {
          final jsonData = json.decode(response.body);

          List<dynamic> matchesData = [];

          if (jsonData is List) {
            matchesData = jsonData;
          } else if (jsonData is Map && jsonData.containsKey('matches')) {
            matchesData = jsonData['matches'] as List<dynamic>? ?? [];
          } else if (jsonData is Map && jsonData.containsKey('data')) {
            matchesData = jsonData['data'] as List<dynamic>? ?? [];
          }

          final matches = matchesData
              .map((match) {
                try {
                  return _parseJustCricketMatch(match as Map<String, dynamic>);
                } catch (e) {
                  _logger.w('Error parsing match data: $e');
                  return null;
                }
              })
              .whereType<LiveMatch>()
              .toList();

          _logger.d('Upcoming cricket matches fetched: ${matches.length}');
          return matches;
        } catch (e) {
          _logger.e('Error decoding JustCricket response: $e');
          throw APIException('Invalid response format', 'invalid_response');
        }
      } else {
        throw APIException(
          'Failed to fetch upcoming matches (${response.statusCode})',
          'server_error',
        );
      }
    } catch (e) {
      _logger.e('Error fetching upcoming cricket matches', error: e);
      rethrow;
    }
  }

  /// Fetch all cricket matches (live + upcoming)
  Future<List<LiveMatch>> fetchAllMatches() async {
    try {
      final live = await fetchLiveMatches();
      final upcoming = await fetchUpcomingMatches();

      final allMatches = [...live, ...upcoming];
      _logger.d('All cricket matches fetched: ${allMatches.length}');
      return allMatches;
    } catch (e) {
      _logger.e('Error fetching all cricket matches', error: e);
      rethrow;
    }
  }

  /// Parse JustCricket API match response
  LiveMatch _parseJustCricketMatch(Map<String, dynamic> json) {
    // First try to parse as CricketMatch for proper field mapping
    try {
      final cricketMatch = CricketMatch.fromJson(json);
      
      // Map CricketMatch to LiveMatch
      return LiveMatch(
        id: cricketMatch.id,
        title: '${cricketMatch.t1} vs ${cricketMatch.t2}',
        sport: 'Cricket',
        status: _mapCricketStatusToStatus(cricketMatch.ms),
        statusShort: _mapCricketStatusToShort(cricketMatch.ms),
        score1: cricketMatch.t1s,
        score2: cricketMatch.t2s,
        team1: cricketMatch.t1,
        team2: cricketMatch.t2,
        overs: null,
        inning: null,
        league: cricketMatch.series,
        venue: null,
        matchType: cricketMatch.matchType,
        startTime: DateTime.tryParse(cricketMatch.dateTimeGMT) ?? DateTime.now(),
        team1Logo: cricketMatch.t1img ?? _getFlagEmoji(cricketMatch.t1) ?? '🏏',
        team2Logo: cricketMatch.t2img ?? _getFlagEmoji(cricketMatch.t2) ?? '🏏',
        sportIcon: '🏏',
        runRate: 0,
        summary: null,
      );
    } catch (e) {
      // Fallback to generic parsing for other API formats
      final matchId =
          json['match_id'] as String? ?? json['id'] as String? ?? 'unknown';

      final status = json['status'] as String? ?? 'Upcoming';
      final statusShort = json['status_str'] as String? ?? status;

      final team1 = json['team1'] as String? ??
          (json['teams'] as Map?)?.keys.first as String? ??
          json['t1'] as String? ??
          '';

      final team2 = json['team2'] as String? ??
          (json['teams'] as Map?)?.values.first as String? ??
          json['t2'] as String? ??
          '';

      final score1 = json['score1'] as String? ??
          json['t1s'] as String? ??
          _getTeamScore(json, team1) ??
          '-';

      final score2 = json['score2'] as String? ??
          json['t2s'] as String? ??
          _getTeamScore(json, team2) ??
          '-';

      final league =
          json['league'] as String? ?? json['type'] as String? ?? 'Cricket Match';

      final matchType =
          json['match_type'] as String? ?? json['format'] as String? ?? 'T20';

      final overs = json['overs'] as String? ??
          json['current_overs'] as String? ??
          json['over'] as String?;

      final inning =
          json['inning'] as String? ?? json['current_inning'] as String?;

      final venue = json['venue'] as String? ??
          json['ground'] as String? ??
          json['stadium'] as String?;

      final startTime = DateTime.tryParse(json['date_start'] as String? ??
              json['dateStart'] as String? ??
              json['start_date'] as String? ??
              '') ??
          DateTime.now();

      final team1Logo = json['team1_img'] as String? ??
          json['team1_flag'] as String? ??
          _getFlagEmoji(team1) ??
          '🏏';

      final team2Logo = json['team2_img'] as String? ??
          json['team2_flag'] as String? ??
          _getFlagEmoji(team2) ??
          '🏏';

      final runRate =
          (json['run_rate'] as num? ?? json['runRate'] as num? ?? 0).toInt();

      final summary =
          json['summary'] as String? ?? json['description'] as String?;

      return LiveMatch(
        id: matchId,
        title: '$team1 vs $team2',
        sport: 'Cricket',
        status: status,
        statusShort: statusShort,
        score1: score1,
        score2: score2,
        team1: team1,
        team2: team2,
        overs: overs,
        inning: inning,
        league: league,
        venue: venue,
        matchType: matchType,
        startTime: startTime,
        team1Logo: team1Logo,
        team2Logo: team2Logo,
        sportIcon: '🏏',
        runRate: runRate,
        summary: summary,
      );
    }
  }

  /// Get flag emoji for country
  String? _getFlagEmoji(String country) {
    final countryEmojis = {
      'India': '🇮🇳',
      'Australia': '🇦🇺',
      'Pakistan': '🇵🇰',
      'England': '🇬🇧',
      'West Indies': '🇧🇧',
      'Afghanistan': '🇦🇫',
      'South Africa': '🇿🇦',
      'Sri Lanka': '🇱🇰',
      'Bangladesh': '🇧🇩',
      'New Zealand': '🇳🇿',
      'Ireland': '🇮🇪',
      'Zimbabwe': '🇿🇼',
      'Nepal': '🇳🇵',
      'Kenya': '🇰🇪',
      'Canada': '🇨🇦',
      'uae': '🇦🇪',
      'USA': '🇺🇸',
      'Netherlands': '🇳🇱',
      'Oman': '🇴🇲',
      'Namibia': '🇳🇦',
      'Scotland': '🇬🇧',
      'China': '🇨🇳',
      'Hong Kong': '🇭🇰',
      'Japan': '🇯🇵',
      'Thailand': '🇹🇭',
      'Malaysia': '🇲🇾',
      'Singapore': '🇸🇬',
      'Mexico': '🇲🇽',
    };

    // Try exact match
    if (countryEmojis.containsKey(country)) {
      return countryEmojis[country];
    }

    // Try case-insensitive match
    for (final entry in countryEmojis.entries) {
      if (entry.key.toLowerCase() == country.toLowerCase()) {
        return entry.value;
      }
    }

    return null;
  }

  /// Get team score from teams map
  String? _getTeamScore(Map<String, dynamic> json, String teamName) {
    try {
      final teams = json['teams'] as Map?;
      if (teams != null && teams.containsKey(teamName)) {
        final teamData = teams[teamName];
        if (teamData is Map && teamData.containsKey('score')) {
          return teamData['score'] as String?;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Map cricket API status code to display status
  String _mapCricketStatusToStatus(String ms) {
    switch (ms.toLowerCase()) {
      case 'live':
        return 'Live';
      case 'fixture':
        return 'Upcoming';
      case 'result':
        return 'Completed';
      default:
        return 'Upcoming';
    }
  }

  /// Map cricket API status code to short status
  String _mapCricketStatusToShort(String ms) {
    switch (ms.toLowerCase()) {
      case 'live':
        return 'Live';
      case 'fixture':
        return 'Upcoming';
      case 'result':
        return 'Finished';
      default:
        return 'Upcoming';
    }
  }

  /// Validate API key
  Future<bool> validateApiKey() async {
    try {
      _logger.i('Validating JustCricket API key');

      final response = await _httpClient
          .get(
            Uri.parse('$baseUrl/v1/auth').replace(
              queryParameters: {
                'apikey': apiKey,
              },
            ),
          )
          .timeout(
            const Duration(seconds: 10),
          );

      if (response.statusCode == 200) {
        _logger.i('JustCricket API key is valid');
        return true;
      } else {
        _logger
            .w('JustCricket API key validation failed: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      _logger.e('Error validating API key', error: e);
      return false;
    }
  }
}
