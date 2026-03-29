// Main Response Model
class CricketResponse {
  final String apikey;
  final List<CricketMatch> data;
  final String status;
  final ApiInfo info;

  CricketResponse({
    required this.apikey,
    required this.data,
    required this.status,
    required this.info,
  });

  factory CricketResponse.fromJson(Map<String, dynamic> json) {
    return CricketResponse(
      apikey: json['apikey'] ?? '',
      data: (json['data'] as List?)
              ?.map((i) => CricketMatch.fromJson(i as Map<String, dynamic>))
              .toList() ??
          [],
      status: json['status'] ?? '',
      info: ApiInfo.fromJson(json['info'] as Map<String, dynamic>? ?? {}),
    );
  }

  Map<String, dynamic> toJson() => {
        'apikey': apikey,
        'data': data.map((e) => e.toJson()).toList(),
        'status': status,
        'info': info.toJson(),
      };
}

// Individual Match Model
class CricketMatch {
  final String id;
  final String dateTimeGMT;
  final String matchType;
  final String status;
  final String ms; // fixture, live, result
  final String t1; // Team 1 Name
  final String t2; // Team 2 Name
  final String t1s; // Team 1 Score
  final String t2s; // Team 2 Score
  final String? t1img; // Team 1 Logo
  final String? t2img; // Team 2 Logo
  final String series;

  CricketMatch({
    required this.id,
    required this.dateTimeGMT,
    required this.matchType,
    required this.status,
    required this.ms,
    required this.t1,
    required this.t2,
    required this.t1s,
    required this.t2s,
    this.t1img,
    this.t2img,
    required this.series,
  });

  factory CricketMatch.fromJson(Map<String, dynamic> json) {
    return CricketMatch(
      id: json['id'] ?? '',
      dateTimeGMT: json['dateTimeGMT'] ?? '',
      matchType: json['matchType'] ?? '',
      status: json['status'] ?? '',
      ms: json['ms'] ?? '', // fixture, live, result
      t1: json['t1'] ?? '',
      t2: json['t2'] ?? '',
      t1s: json['t1s'] ?? '',
      t2s: json['t2s'] ?? '',
      t1img: json['t1img'],
      t2img: json['t2img'],
      series: json['series'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'dateTimeGMT': dateTimeGMT,
        'matchType': matchType,
        'status': status,
        'ms': ms,
        't1': t1,
        't2': t2,
        't1s': t1s,
        't2s': t2s,
        't1img': t1img,
        't2img': t2img,
        'series': series,
      };

  // Helper getters for UI
  bool get isLive => ms.toLowerCase() == 'live';
  bool get isFixture => ms.toLowerCase() == 'fixture';
  bool get isResult => ms.toLowerCase() == 'result';

  /// Format dateTimeGMT to readable format
  String get formattedDateTime {
    try {
      final dateTime = DateTime.parse(dateTimeGMT);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeGMT;
    }
  }
}

// API Info Model (Limit Tracking)
class ApiInfo {
  final int hitsToday;
  final int hitsUsed;
  final int hitsLimit;

  ApiInfo({
    required this.hitsToday,
    required this.hitsUsed,
    required this.hitsLimit,
  });

  factory ApiInfo.fromJson(Map<String, dynamic> json) {
    return ApiInfo(
      hitsToday: json['hitsToday'] ?? 0,
      hitsUsed: json['hitsUsed'] ?? 0,
      hitsLimit: json['hitsLimit'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'hitsToday': hitsToday,
        'hitsUsed': hitsUsed,
        'hitsLimit': hitsLimit,
      };

  /// Check if API limit is approaching
  bool get isLimitApproaching => hitsUsed > (hitsLimit * 0.8);

  /// Remaining hits
  int get remainingHits => hitsLimit - hitsUsed;
}
