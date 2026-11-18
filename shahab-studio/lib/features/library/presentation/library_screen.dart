import 'package:flutter/material.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.folder_open, size: 48),
            SizedBox(height: 16),
            Text(
              'آرشیو محتوا',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text(
              'فهرست محتواهای ذخیره‌شده پس از پیاده‌سازی ذخیره‌سازی محلی در این بخش نمایش داده می‌شود.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
