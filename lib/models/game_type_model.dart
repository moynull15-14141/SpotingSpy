class GameType {
  final String id;
  final String name;
  final String icon;
  final String emoji;
  final String color;
  final int liveMatches;
  final int completedMatches;
  final int upcomingMatches;
  final String description;

  GameType({
    required this.id,
    required this.name,
    required this.icon,
    required this.emoji,
    required this.color,
    this.liveMatches = 0,
    this.completedMatches = 0,
    this.upcomingMatches = 0,
    this.description = '',
  });

  int get totalMatches => liveMatches + completedMatches + upcomingMatches;

  factory GameType.fromJson(Map<String, dynamic> json) {
    return GameType(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      icon: json['icon'] as String? ?? '',
      emoji: json['emoji'] as String? ?? '',
      color: json['color'] as String? ?? '',
      liveMatches: json['live_matches'] as int? ?? 0,
      completedMatches: json['completed_matches'] as int? ?? 0,
      upcomingMatches: json['upcoming_matches'] as int? ?? 0,
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'emoji': emoji,
      'color': color,
      'live_matches': liveMatches,
      'completed_matches': completedMatches,
      'upcoming_matches': upcomingMatches,
      'description': description,
    };
  }

  @override
  String toString() => 'GameType(name: $name, total: $totalMatches)';
}
