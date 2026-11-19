import '../../publishing/domain/publishing_destination.dart';

class ContentItem {
  const ContentItem({
    required this.id,
    required this.title,
    required this.body,
    required this.description,
    required this.hashtags,
    required this.link,
    required this.createdAt,
    this.mediaPath,
    this.mediaName,
    this.compressedMediaPath,
    this.originalSizeBytes,
    this.compressedSizeBytes,
    this.publications = const {},
  });

  final String id;
  final String title;
  final String body;
  final String description;
  final String hashtags;
  final String link;
  final DateTime createdAt;
  final String? mediaPath;
  final String? mediaName;
  final String? compressedMediaPath;
  final int? originalSizeBytes;
  final int? compressedSizeBytes;
  final Map<String, PublicationRecord> publications;

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'description': description,
        'hashtags': hashtags,
        'link': link,
        'createdAt': createdAt.toIso8601String(),
        'mediaPath': mediaPath,
        'mediaName': mediaName,
        'compressedMediaPath': compressedMediaPath,
        'originalSizeBytes': originalSizeBytes,
        'compressedSizeBytes': compressedSizeBytes,
        'publications': publications.map((key, value) => MapEntry(key, value.toJson())),
      };

  factory ContentItem.fromJson(Map<String, dynamic> json) {
    final rawPublications = json['publications'];
    final publications = <String, PublicationRecord>{};
    if (rawPublications is Map) {
      for (final entry in rawPublications.entries) {
        if (entry.value is Map<String, dynamic>) {
          publications[entry.key.toString()] =
              PublicationRecord.fromJson(entry.value as Map<String, dynamic>);
        }
      }
    }
    return ContentItem(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      description: json['description'] as String? ?? '',
      hashtags: json['hashtags'] as String? ?? '',
      link: json['link'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      mediaPath: json['mediaPath'] as String?,
      mediaName: json['mediaName'] as String?,
      compressedMediaPath: json['compressedMediaPath'] as String?,
      originalSizeBytes: (json['originalSizeBytes'] as num?)?.toInt(),
      compressedSizeBytes: (json['compressedSizeBytes'] as num?)?.toInt(),
      publications: publications,
    );
  }

  ContentItem copyWith({
    String? title,
    String? body,
    String? description,
    String? hashtags,
    String? link,
    Map<String, PublicationRecord>? publications,
    String? compressedMediaPath,
    int? originalSizeBytes,
    int? compressedSizeBytes,
  }) =>
      ContentItem(
        id: id,
        title: title ?? this.title,
        body: body ?? this.body,
        description: description ?? this.description,
        hashtags: hashtags ?? this.hashtags,
        link: link ?? this.link,
        createdAt: createdAt,
        mediaPath: mediaPath,
        mediaName: mediaName,
        compressedMediaPath: compressedMediaPath ?? this.compressedMediaPath,
        originalSizeBytes: originalSizeBytes ?? this.originalSizeBytes,
        compressedSizeBytes: compressedSizeBytes ?? this.compressedSizeBytes,
        publications: publications ?? this.publications,
      );
}
