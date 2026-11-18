import 'dart:io';

import 'package:flutter/material.dart';

import '../../editor/data/content_store.dart';
import '../../editor/domain/content_item.dart';
import '../../publishing/data/publishing_store.dart';
import 'content_details_dialog.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({
    required this.store,
    required this.publishingStore,
    super.key,
  });

  final ContentStore store;
  final PublishingStore publishingStore;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        if (!store.isReady) {
          return const Center(child: CircularProgressIndicator());
        }
        if (store.items.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.folder_open, size: 48),
                  SizedBox(height: 16),
                  Text('آرشیو محتوا',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                  SizedBox(height: 8),
                  Text('هنوز محتوایی ذخیره نشده است.',
                      textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: store.items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) => _ContentCard(
            item: store.items[index],
            store: store,
            publishingStore: publishingStore,
          ),
        );
      },
    );
  }
}

class _ContentCard extends StatelessWidget {
  const _ContentCard({
    required this.item,
    required this.store,
    required this.publishingStore,
  });

  final ContentItem item;
  final ContentStore store;
  final PublishingStore publishingStore;

  @override
  Widget build(BuildContext context) {
    final mediaPath = item.mediaPath;
    final hasMedia = mediaPath != null && File(mediaPath).existsSync();
    final records = item.publications.values.toList();
    final published = records.where((r) => r.status == 'منتشرشده').length;
    final summary = records.isEmpty
        ? 'بدون مقصد انتشار'
        : '${records.length} مقصد • ${published} منتشرشده';
    return Card(
      child: ListTile(
        onTap: () => showDialog<void>(
          context: context,
          builder: (_) => ContentDetailsDialog(
            item: item,
            contentStore: store,
            publishingStore: publishingStore,
          ),
        ),
        leading: Icon(hasMedia ? Icons.perm_media : Icons.article_outlined),
        title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${item.createdAt.toLocal()}\n${item.body}\n$summary',
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'delete') await store.delete(item.id);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'delete', child: Text('حذف محتوا')),
          ],
        ),
      ),
    );
  }
}
