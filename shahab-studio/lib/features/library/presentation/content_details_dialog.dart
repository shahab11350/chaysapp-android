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
  late ContentItem _currentItem;
  late Map<String, PublicationRecord> _records;
  late TextEditingController _title;
  late TextEditingController _body;
  late TextEditingController _description;
  late TextEditingController _hashtags;
  late TextEditingController _link;
  final Map<String, TextEditingController> _urls = {};
  static const _statuses = ['آماده‌سازی', 'در انتظار انتشار', 'منتشرشده', 'ناموفق'];

  @override
  void initState() {
    super.initState();
    _currentItem = widget.item;
    _title = TextEditingController(text: _currentItem.title);
    _body = TextEditingController(text: _currentItem.body);
    _description = TextEditingController(text: _currentItem.description);
    _hashtags = TextEditingController(text: _currentItem.hashtags);
    _link = TextEditingController(text: _currentItem.link);
    _records = Map<String, PublicationRecord>.from(_currentItem.publications);
    for (final entry in _records.entries) {
      _urls[entry.key] = TextEditingController(text: entry.value.publishedUrl);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _description.dispose();
    _hashtags.dispose();
    _link.dispose();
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
    await widget.contentStore.save(_currentItem.copyWith(publications: updated));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _saveContentEdits() async {
    if (_title.text.trim().isEmpty || _body.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('عنوان و متن اصلی نباید خالی باشند.')),
      );
      return;
    }
    final updated = _currentItem.copyWith(
      title: _title.text.trim(),
      body: _body.text.trim(),
      description: _description.text.trim(),
      hashtags: _hashtags.text.trim(),
      link: _link.text.trim(),
    );
    try {
      await widget.contentStore.save(updated);
      if (!mounted) return;
      setState(() => _currentItem = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ویرایش محتوا در آرشیو ذخیره شد.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ذخیره ویرایش ناموفق بود: $error')),
      );
    }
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
      title: Text(_currentItem.title, maxLines: 2, overflow: TextOverflow.ellipsis),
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
                    item: _currentItem,
                    publishingStore: widget.publishingStore,
                  ),
                ),
                icon: const Icon(Icons.visibility_outlined),
                label: const Text('مشاهده پیش‌نمایش'),
              ),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text('ویرایش محتوای ذخیره‌شده'),
                children: [
                  TextField(
                    controller: _title,
                    decoration: const InputDecoration(labelText: 'عنوان'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _body,
                    minLines: 3,
                    maxLines: 8,
                    decoration: const InputDecoration(labelText: 'متن اصلی'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _description,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(labelText: 'توضیحات'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _hashtags,
                    decoration: const InputDecoration(labelText: 'هشتگ‌ها'),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _link,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(labelText: 'لینک مرتبط'),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FilledButton.icon(
                      onPressed: _saveContentEdits,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('ذخیره ویرایش'),
                    ),
                  ),
                ],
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
