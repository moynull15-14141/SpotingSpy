import 'package:intl/intl.dart';

class Post {
  final int id;
  final String title;
  final String excerpt;
  final String content;
  final DateTime datePublished;
  final int authorId;
  final String? authorName;
  final List<int> categories;
  final int featuredMediaId;
  final String? featuredMediaUrl;
  final String link;
  final bool isBookmarked;

  Post({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.content,
    required this.datePublished,
    required this.authorId,
    this.authorName,
    required this.categories,
    required this.featuredMediaId,
    this.featuredMediaUrl,
    required this.link,
    this.isBookmarked = false,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      id: json['id'] as int? ?? 0,
      title: _extractText(json['title']),
      excerpt: _extractText(json['excerpt']),
      content: _extractText(json['content']),
      datePublished: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      authorId: json['author'] as int? ?? 0,
      authorName: json['_embedded']?['author']?[0]?['name'] as String?,
      categories: (json['categories'] as List<dynamic>?)?.cast<int>() ?? [],
      featuredMediaId: json['featured_media'] as int? ?? 0,
      featuredMediaUrl: json['_embedded']?['wp:featuredmedia']?[0]?['source_url'] as String?,
      link: json['link'] as String? ?? '',
      isBookmarked: false,
    );
  }

  static String _extractText(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is Map && value.containsKey('rendered')) {
      return (value['rendered'] as String?)?.replaceAll(RegExp(r'<[^>]*>'), '') ?? '';
    }
    return value.toString();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'excerpt': excerpt,
      'content': content,
      'date': datePublished.toIso8601String(),
      'author': authorId,
      'categories': categories,
      'featured_media': featuredMediaId,
      'featured_media_url': featuredMediaUrl,
      'link': link,
    };
  }

  Post copyWith({
    int? id,
    String? title,
    String? excerpt,
    String? content,
    DateTime? datePublished,
    int? authorId,
    String? authorName,
    List<int>? categories,
    int? featuredMediaId,
    String? featuredMediaUrl,
    String? link,
    bool? isBookmarked,
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      excerpt: excerpt ?? this.excerpt,
      content: content ?? this.content,
      datePublished: datePublished ?? this.datePublished,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      categories: categories ?? this.categories,
      featuredMediaId: featuredMediaId ?? this.featuredMediaId,
      featuredMediaUrl: featuredMediaUrl ?? this.featuredMediaUrl,
      link: link ?? this.link,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }

  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(datePublished);

    if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM d, yyyy').format(datePublished);
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Post && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
