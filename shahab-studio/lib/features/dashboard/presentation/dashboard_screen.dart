import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.onOpenEditor,
    super.key,
  });

  final VoidCallback onOpenEditor;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'فضای کاری شما',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          'ساخت محتوا، ثبت مقصدهای انتشار، پیش‌نمایش و پیگیری وضعیت انتشار در یک محیط مستقل.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.post_add_outlined, size: 36),
                const SizedBox(height: 12),
                Text(
                  'شروع یک محتوای جدید',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'محتوا را آماده کن، مقصدهای انتشار را انتخاب کن و پیش‌نمایش را پیش از ذخیره ببین.',
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onOpenEditor,
                  icon: const Icon(Icons.add),
                  label: const Text('رفتن به ویرایشگر'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const _WorkspaceStatusCard(),
      ],
    );
  }
}

class _WorkspaceStatusCard extends StatelessWidget {
  const _WorkspaceStatusCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.phone_android),
        title: Text('ذخیره‌سازی روی همین گوشی'),
        subtitle: Text(
          'محتوا، رسانه‌ها، مقصدهای انتشار و وضعیت هر مقصد به‌صورت محلی نگهداری می‌شوند.',
        ),
      ),
    );
  }
}
