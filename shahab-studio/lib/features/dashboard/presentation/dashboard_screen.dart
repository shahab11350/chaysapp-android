import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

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
          'ساخت، نگهداری و آماده‌سازی محتوای کانال‌ها در یک محیط مستقل.',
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
                  'در مرحله بعد، ابزار نوشتن متن و افزودن رسانه به این بخش متصل می‌شود.',
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _openEditor(context),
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

  void _openEditor(BuildContext context) {
    final shell = context.findAncestorStateOfType<State<StudioShellMarker>>();
    shell?.setState(() {});
  }
}

abstract class StudioShellMarker {}
 
class _WorkspaceStatusCard extends StatelessWidget {
  const _WorkspaceStatusCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: ListTile(
        leading: Icon(Icons.phone_android),
        title: Text('ذخیره‌سازی روی همین گوشی'),
        subtitle: Text('اطلاعات استودیو در نسخه نهایی به‌صورت محلی نگهداری می‌شود.'),
      ),
    );
  }
}
