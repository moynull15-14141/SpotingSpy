class Category {
  final int id;
  final String name;
  final String slug;
  final String description;
  final int count;
  final String? color;
  final String? icon;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.count,
    this.color,
    this.icon,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Unknown',
      slug: json['slug'] as String? ?? '',
      description: json['description'] as String? ?? '',
      count: json['count'] as int? ?? 0,
      color: json['meta']?['color'] as String?,
      icon: json['meta']?['icon'] as String?,
    );
  }

  static const categoryIcons = {
    'cricket': '🏏',
    'football': '⚽',
    'tennis': '🎾',
    'basketball': '🏀',
    'hockey': '🏑',
    'rugby': '🏉',
    'golf': '⛳',
    'badminton': '🏸',
    'volleyball': '🏐',
    'boxing': '🥊',
    'mma': '🥋',
    'other': '🏆',
  };

  String get displayIcon {
    final lowerSlug = slug.toLowerCase();
    final matchedEntry = categoryIcons.entries
        .firstWhere(
          (entry) => lowerSlug.contains(entry.key),
          orElse: () => const MapEntry('other', '🏆'),
        );
    return matchedEntry.value;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'count': count,
    };
  }

  Category copyWith({
    int? id,
    String? name,
    String? slug,
    String? description,
    int? count,
    String? color,
    String? icon,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      description: description ?? this.description,
      count: count ?? this.count,
      color: color ?? this.color,
      icon: icon ?? this.icon,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Category && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
