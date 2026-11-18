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
      };

  factory ContentItem.fromJson(Map<String, dynamic> json) => ContentItem(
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
      );
}
