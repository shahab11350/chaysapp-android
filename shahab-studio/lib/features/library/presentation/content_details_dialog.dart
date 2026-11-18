import 'package:flutter/material.dart';

import '../../editor/data/content_store.dart';
import '../../editor/domain/content_item.dart';
import '../../publishing/data/publishing_store.dart';
import '../../publishing/domain/publishing_destination.dart';
import '../../editor/presentation/content_preview.dart';

class ContentDetailsDialog extends StatefulWidget {
  const ContentDetailsDialog({
    required this.item,
    required this.contentStore,
    required this.publishingStore,
    super.key,
  });

  final ContentItem item;
  final ContentStore contentStore;
  final PublishingStore publishingStore;

  @override
  State<ContentDetailsDialog> createState() => _ContentDetailsDialogState();
}

class _ContentDetailsDialogState extends State<ContentDetailsDialog> {
  late Map<String, PublicationRecord> _records;
  final Map<String, TextEditingController> _urls = {};
  static const _statuses = ['آماده‌سازی', 'در انتظار انتشار', 'منتشرشده', 'ناموفق'];

  @override
  void initState() {
    super.initState();
    _records = Map<String, PublicationRecord>.from(widget.item.publications);
    for (final entry in _records.entries) {
      _urls[entry.key] = TextEditingController(text: entry.value.publishedUrl);
    }
  }

  @override
  void dispose() {
    for (final controller in _urls.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final updated = <String, PublicationRecord>{};
    for (final entry in _records.entries) {
      final old = entry.value;
      updated[entry.key] = PublicationRecord(
        status: old.status,
        publishedAt: old.publishedAt,
        publishedUrl: _urls[entry.key]?.text.trim() ?? old.publishedUrl,
        note: old.note,
      );
    }
    await widget.contentStore.save(widget.item.copyWith(publications: updated));
    if (mounted) Navigator.pop(context);
  }

  void _updateStatus(String id, String status) {
    final old = _records[id] ?? const PublicationRecord();
    setState(() {
      _records[id] = PublicationRecord(
        status: status,
        publishedAt: status == 'منتشرشده' ? (old.publishedAt ?? DateTime.now()) : old.publishedAt,
        publishedUrl: old.publishedUrl,
        note: old.note,
      );
      _urls.putIfAbsent(id, () => TextEditingController(text: old.publishedUrl));
    });
  }

  @override
  Widget build(BuildContext context) {
    final destinations = widget.publishingStore.destinations
        .where((d) => _records.containsKey(d.id)).toList();
    return AlertDialog(
      title: Text(widget.item.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton.icon(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => ContentPreviewDialog(
                    item: widget.item,
                    publishingStore: widget.publishingStore,
                  ),
                ),
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('مشاهده پیش‌نمایش'),
              ),
              const Divider(height: 24),
              Text('پیگیری انتشار برای هر مقصد', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (destinations.isEmpty)
                const Text('برای این محتوا مقصدی انتخاب نشده است یا مقصدهای آن حذف شده‌اند.'),
              ...destinations.map((PublishingDestination destination) {
                final record = _records[destination.id]!;
                final controller = _urls.putIfAbsent(
                  destination.id,
                  () => TextEditingController(text: record.publishedUrl),
                );
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(destination.name, style: Theme.of(context).textTheme.titleSmall),
                        Text('${destination.platform} • ${destination.address}'),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: _statuses.contains(record.status) ? record.status : _statuses.first,
                          decoration: const InputDecoration(labelText: 'وضعیت انتشار'),
                          items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                          onChanged: (value) {
                            if (value != null) _updateStatus(destination.id, value);
                          },
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: controller,
                          keyboardType: TextInputType.url,
                          decoration: const InputDecoration(
                            labelText: 'لینک مطلب منتشرشده (در صورت انتشار)',
                            prefixIcon: Icon(Icons.link),
                          ),
                        ),
                        if (record.publishedAt != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text('زمان ثبت انتشار: ${record.publishedAt!.toLocal()}'),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('بستن')),
        FilledButton(onPressed: _save, child: const Text('ذخیره وضعیت‌ها')),
      ],
    );
  }
}
