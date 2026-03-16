class LiveMatch {
  final String id;
  final String title; // "India vs Australia"
  final String sport; // "Cricket", "Football", "Tennis"
  final String status; // "Live", "Upcoming", "Completed"
  final String statusShort; // "Live", "Upcoming", "Finished"
  final String score1; // Team 1 score
  final String score2; // Team 2 score
  final String team1; // India
  final String team2; // Australia
  final String? overs; // For cricket: "5.3"
  final String? inning; // For cricket: "Inning 1"
  final String league; // "ICC World Cup", "Premier League"
  final String? venue;
  final String? matchType; // "Test", "ODI", "T20", "T10"
  final DateTime startTime;
  final String team1Logo;
  final String team2Logo;
  final String sportIcon; // emoji or icon name
  final int runRate; // for cricket
  final String? summary;

  LiveMatch({
    required this.id,
    required this.title,
    required this.sport,
    required this.status,
    required this.statusShort,
    required this.score1,
    required this.score2,
    required this.team1,
    required this.team2,
    this.overs,
    this.inning,
    required this.league,
    this.venue,
    this.matchType,
    required this.startTime,
    required this.team1Logo,
    required this.team2Logo,
    required this.sportIcon,
    this.runRate = 0,
    this.summary,
  });

  factory LiveMatch.fromJson(Map<String, dynamic> json) {
    return LiveMatch(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      sport: json['sport'] as String? ?? 'Cricket',
      status: json['status'] as String? ?? 'Upcoming',
      statusShort: json['status_short'] as String? ??
          json['status'] as String? ??
          'Upcoming',
      score1: json['score1'] as String? ?? '-',
      score2: json['score2'] as String? ?? '-',
      team1: json['team1'] as String? ?? '',
      team2: json['team2'] as String? ?? '',
      overs: json['overs'] as String?,
      inning: json['inning'] as String?,
      league: json['league'] as String? ?? 'International',
      venue: json['venue'] as String?,
      matchType: json['type'] as String?,
      startTime:
          DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      team1Logo: json['team1_flag'] as String? ?? '',
      team2Logo: json['team2_flag'] as String? ?? '',
      sportIcon: _getSportIcon(json['sport'] as String? ?? 'Cricket'),
      runRate: (json['run_rate'] as num?)?.toInt() ?? 0,
      summary: json['summary'] as String?,
    );
  }

  static String _getSportIcon(String sport) {
    switch (sport.toLowerCase()) {
      case 'cricket':
        return '🏏';
      case 'football':
      case 'soccer':
        return '⚽';
      case 'tennis':
        return '🎾';
      case 'baseball':
        return '⚾';
      case 'basketball':
        return '🏀';
      case 'rugby':
        return '🏉';
      default:
        return '⚽';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'sport': sport,
      'status': status,
      'status_short': statusShort,
      'score1': score1,
      'score2': score2,
      'team1': team1,
      'team2': team2,
      'overs': overs,
      'inning': inning,
      'league': league,
      'venue': venue,
      'type': matchType,
      'date': startTime.toIso8601String(),
      'team1_flag': team1Logo,
      'team2_flag': team2Logo,
      'run_rate': runRate,
      'summary': summary,
    };
  }
}

class BallByBallUpdate {
  final int ball;
  final int over;
  final String bowler;
  final String batter;
  final int runs;
  final bool isWicket;
  final String? wicketType;
  final String description;

  BallByBallUpdate({
    required this.ball,
    required this.over,
    required this.bowler,
    required this.batter,
    required this.runs,
    this.isWicket = false,
    this.wicketType,
    required this.description,
  });

  factory BallByBallUpdate.fromJson(Map<String, dynamic> json) {
    return BallByBallUpdate(
      ball: json['ball'] as int? ?? 0,
      over: json['over'] as int? ?? 0,
      bowler: json['bowler'] as String? ?? '',
      batter: json['batter'] as String? ?? '',
      runs: json['runs'] as int? ?? 0,
      isWicket: json['is_wicket'] as bool? ?? false,
      wicketType: json['wicket_type'] as String?,
      description: json['description'] as String? ?? '',
    );
  }
}

class TeamLineup {
  final String teamName;
  final List<String> players;
  final String? captain;
  final String? wicketkeeper;

  TeamLineup({
    required this.teamName,
    required this.players,
    this.captain,
    this.wicketkeeper,
  });

  factory TeamLineup.fromJson(Map<String, dynamic> json) {
    return TeamLineup(
      teamName: json['team_name'] as String? ?? '',
      players: List<String>.from(json['players'] as List? ?? []),
      captain: json['captain'] as String?,
      wicketkeeper: json['wicket_keeper'] as String?,
    );
  }
}

class MatchDetail {
  final String matchId;
  final LiveMatch match;
  final List<BallByBallUpdate> ballUpdates;
  final TeamLineup? team1Lineup;
  final TeamLineup? team2Lineup;
  final String? venue;
  final String? tossInfo;
  final String? condition; // "Clear", "Overcast", etc.

  MatchDetail({
    required this.matchId,
    required this.match,
    required this.ballUpdates,
    this.team1Lineup,
    this.team2Lineup,
    this.venue,
    this.tossInfo,
    this.condition,
  });

  factory MatchDetail.fromJson(Map<String, dynamic> json) {
    return MatchDetail(
      matchId: json['id'] as String? ?? '',
      match: LiveMatch.fromJson(json['match'] as Map<String, dynamic>? ?? {}),
      ballUpdates: (json['ball_updates'] as List?)
              ?.map((item) =>
                  BallByBallUpdate.fromJson(item as Map<String, dynamic>))
              .toList() ??
          [],
      team1Lineup: json['team1_lineup'] != null
          ? TeamLineup.fromJson(json['team1_lineup'] as Map<String, dynamic>)
          : null,
      team2Lineup: json['team2_lineup'] != null
          ? TeamLineup.fromJson(json['team2_lineup'] as Map<String, dynamic>)
          : null,
      venue: json['venue'] as String?,
      tossInfo: json['toss'] as String?,
      condition: json['condition'] as String?,
    );
  }
}
