import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.onOpenEditor,
    required this.onOpenLibrary,
    required this.onOpenDestinations,
    required this.onOpenSettings,
    super.key,
  });

  final VoidCallback onOpenEditor;
  final VoidCallback onOpenLibrary;
  final VoidCallback onOpenDestinations;
  final VoidCallback onOpenSettings;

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
        _WorkspaceSectionCard(
          title: 'ابزارهای استودیو',
          children: [
            _WorkspaceAction(icon: Icons.edit_note, title: 'ویرایشگر محتوا', subtitle: 'ساخت و آماده‌سازی محتوا', onTap: onOpenEditor),
            _WorkspaceAction(icon: Icons.folder_open, title: 'آرشیو محتوا', subtitle: 'مشاهده و مدیریت محتوای ذخیره‌شده', onTap: onOpenLibrary),
            _WorkspaceAction(icon: Icons.route, title: 'مقصدهای انتشار', subtitle: 'مدیریت کانال‌ها و مقصدها', onTap: onOpenDestinations),
            _WorkspaceAction(icon: Icons.settings, title: 'تنظیمات', subtitle: 'تنظیمات استودیو', onTap: onOpenSettings),
          ],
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

class _WorkspaceSectionCard extends StatelessWidget {
  const _WorkspaceSectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Text(title, style: Theme.of(context).textTheme.titleLarge),
              ),
              ...children,
            ],
          ),
        ),
      );
}

class _WorkspaceAction extends StatelessWidget {
  const _WorkspaceAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_left),
        onTap: onTap,
      );
}
