class PublishingDestination {
  const PublishingDestination({
    required this.id,
    required this.name,
    required this.platform,
    required this.address,
    this.notes = '',
  });

  final String id;
  final String name;
  final String platform;
  final String address;
  final String notes;

  Map<String, Object?> toJson() => {
        'id': id, 'name': name, 'platform': platform,
        'address': address, 'notes': notes,
      };

  factory PublishingDestination.fromJson(Map<String, dynamic> json) =>
      PublishingDestination(
        id: json['id'] as String,
        name: json['name'] as String? ?? '',
        platform: json['platform'] as String? ?? 'سایر',
        address: json['address'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
      );
}

class PublicationRecord {
  const PublicationRecord({
    this.status = 'آماده‌سازی',
    this.publishedAt,
    this.publishedUrl = '',
    this.note = '',
  });

  final String status;
  final DateTime? publishedAt;
  final String publishedUrl;
  final String note;

  Map<String, Object?> toJson() => {
        'status': status,
        'publishedAt': publishedAt?.toIso8601String(),
        'publishedUrl': publishedUrl,
        'note': note,
      };

  factory PublicationRecord.fromJson(Map<String, dynamic> json) =>
      PublicationRecord(
        status: json['status'] as String? ?? 'آماده‌سازی',
        publishedAt: DateTime.tryParse(json['publishedAt'] as String? ?? ''),
        publishedUrl: json['publishedUrl'] as String? ?? '',
        note: json['note'] as String? ?? '',
      );
}
