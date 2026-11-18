import 'dart:io';

import 'package:flutter/material.dart';

import '../../editor/data/content_store.dart';
import '../../editor/domain/content_item.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({required this.store, super.key});

  final ContentStore store;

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
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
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
          itemBuilder: (context, index) =>
              _ContentCard(item: store.items[index], store: store),
        );
      },
    );
  }
}

class _ContentCard extends StatelessWidget {
  const _ContentCard({required this.item, required this.store});

  final ContentItem item;
  final ContentStore store;

  @override
  Widget build(BuildContext context) {
    final mediaPath = item.mediaPath;
    final hasMedia = mediaPath != null && File(mediaPath).existsSync();
    return Card(
      child: ListTile(
        leading: Icon(hasMedia ? Icons.perm_media : Icons.article_outlined),
        title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${item.createdAt.toLocal()}\n${item.body}',
          maxLines: 3,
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
