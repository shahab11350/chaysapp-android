import 'dart:io';

import 'package:flutter/material.dart';

import '../../editor/domain/content_item.dart';
import '../../publishing/data/publishing_store.dart';

class ContentPreviewDialog extends StatelessWidget {
  const ContentPreviewDialog({
    required this.item,
    required this.publishingStore,
    super.key,
  });

  final ContentItem item;
  final PublishingStore publishingStore;

  @override
  Widget build(BuildContext context) {
    final mediaPath = item.mediaPath;
    final mediaFile = mediaPath == null ? null : File(mediaPath);
    final hasMedia = mediaFile != null && mediaFile.existsSync();
    final selected = publishingStore.destinations
        .where((d) => item.publications.containsKey(d.id))
        .toList();

    return AlertDialog(
      title: const Text('پیش‌نمایش محتوا'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (hasMedia) ...[
                if (_looksLikeImage(mediaPath!))
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(mediaFile!, fit: BoxFit.contain,
                        width: double.infinity, height: 220,
                        errorBuilder: (_, __, ___) => const _MediaFallback()),
                  )
                else
                  _MediaFallback(name: item.mediaName),
                const SizedBox(height: 12),
              ],
              SelectableText(item.body),
              if (item.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                SelectableText(item.description),
              ],
              if (item.hashtags.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(item.hashtags, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
              ],
              if (item.link.isNotEmpty) ...[
                const SizedBox(height: 8),
                SelectableText(item.link, style: const TextStyle(decoration: TextDecoration.underline)),
              ],
              const Divider(height: 28),
              Text('مقصدهای انتخاب‌شده', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 6),
              if (selected.isEmpty)
                const Text('برای این محتوا مقصدی انتخاب نشده است.')
              else
                ...selected.map((d) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.send_outlined),
                      title: Text(d.name),
                      subtitle: Text('${d.platform} • ${d.address}'),
                    )),
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(onPressed: () => Navigator.pop(context), child: const Text('بستن')),
      ],
    );
  }

  bool _looksLikeImage(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.jpg') || lower.endsWith('.jpeg') ||
        lower.endsWith('.png') || lower.endsWith('.webp') ||
        lower.endsWith('.gif') || lower.endsWith('.bmp');
  }
}

class _MediaFallback extends StatelessWidget {
  const _MediaFallback({this.name});

  final String? name;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        height: 110,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.video_file_outlined, size: 38),
            if (name != null) Text(name!, maxLines: 1, overflow: TextOverflow.ellipsis),
            const Text('پیش‌نمایش تصویری این رسانه در دسترس نیست'),
          ],
        ),
      );
}
