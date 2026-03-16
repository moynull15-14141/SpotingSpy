class MediaDetails {
  final int id;
  final String title;
  final String sourceUrl;
  final String? description;
  final String? caption;
  final int? width;
  final int? height;
  final String? mimeType;
  final String? altText;

  MediaDetails({
    required this.id,
    required this.title,
    required this.sourceUrl,
    this.description,
    this.caption,
    this.width,
    this.height,
    this.mimeType,
    this.altText,
  });

  factory MediaDetails.fromJson(Map<String, dynamic> json) {
    return MediaDetails(
      id: json['id'] as int? ?? 0,
      title: json['title']?['rendered'] as String? ?? 'Image',
      sourceUrl: json['source_url'] as String? ?? '',
      description: json['description']?['rendered'] as String?,
      caption: json['caption']?['rendered'] as String?,
      width: json['media_details']?['width'] as int?,
      height: json['media_details']?['height'] as int?,
      mimeType: json['mime_type'] as String?,
      altText: json['alt_text'] as String?,
    );
  }

  double get aspectRatio {
    if (width != null && height != null && height! > 0) {
      return width! / height!;
    }
    return 16 / 9;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'source_url': sourceUrl,
      'width': width,
      'height': height,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaDetails && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
