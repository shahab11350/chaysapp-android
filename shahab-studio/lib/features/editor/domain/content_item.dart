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
      publications: publications,
    );
  }

  ContentItem copyWith({Map<String, PublicationRecord>? publications}) =>
      ContentItem(
        id: id,
        title: title,
        body: body,
        description: description,
        hashtags: hashtags,
        link: link,
        createdAt: createdAt,
        mediaPath: mediaPath,
        mediaName: mediaName,
        publications: publications ?? this.publications,
      );
}
