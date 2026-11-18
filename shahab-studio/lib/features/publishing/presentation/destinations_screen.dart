import 'package:flutter/material.dart';

import '../data/publishing_store.dart';
import '../domain/publishing_destination.dart';

class DestinationsScreen extends StatelessWidget {
  const DestinationsScreen({required this.store, super.key});

  final PublishingStore store;

  Future<void> _edit(BuildContext context, [PublishingDestination? existing]) async {
    final name = TextEditingController(text: existing?.name ?? '');
    final address = TextEditingController(text: existing?.address ?? '');
    final notes = TextEditingController(text: existing?.notes ?? '');
    String platform = existing?.platform ?? 'تلگرام';
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'ثبت مقصد انتشار' : 'ویرایش مقصد'),
          content: SizedBox(
            width: 420,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: name,
                      decoration: const InputDecoration(labelText: 'نام کانال، صفحه یا رسانه'),
                      validator: (v) => v == null || v.trim().isEmpty ? 'نام مقصد را وارد کن.' : null,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: platform,
                      decoration: const InputDecoration(labelText: 'بستر انتشار'),
                      items: const ['تلگرام', 'روبیکا', 'اینستاگرام', 'وب‌سایت', 'سایر']
                          .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                      onChanged: (v) => setDialogState(() => platform = v ?? platform),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: address,
                      decoration: const InputDecoration(labelText: 'نشانی یا شناسه مقصد'),
                      validator: (v) => v == null || v.trim().isEmpty ? 'نشانی یا شناسه را وارد کن.' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: notes,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(labelText: 'یادداشت و روش دسترسی (اختیاری)'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('انصراف')),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) Navigator.pop(dialogContext, true);
              },
              child: const Text('ذخیره مقصد'),
            ),
          ],
        ),
      ),
    );
    if (result == true) {
      await store.save(PublishingDestination(
        id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: name.text.trim(),
        platform: platform,
        address: address.text.trim(),
        notes: notes.text.trim(),
      ));
    }
    name.dispose();
    address.dispose();
    notes.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: store,
        builder: (context, _) => Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _edit(context),
            icon: const Icon(Icons.add_link),
            label: const Text('ثبت مقصد جدید'),
          ),
          body: store.destinations.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.route_outlined, size: 52),
                        SizedBox(height: 14),
                        Text('هنوز مقصدی ثبت نشده است', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                        SizedBox(height: 8),
                        Text('کانال، صفحه، وب‌سایت یا هر مسیر انتشار را اینجا ثبت کن.', textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 92),
                  itemCount: store.destinations.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = store.destinations[index];
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.route)),
                        title: Text(item.name),
                        subtitle: Text('${item.platform} • ${item.address}${item.notes.isEmpty ? '' : '\n${item.notes}'}'),
                        isThreeLine: item.notes.isNotEmpty,
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'edit') {
                              await _edit(context, item);
                              return;
                            }
                            if (value == 'delete') {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('حذف مقصد'),
                                  content: Text('«${item.name}» از فهرست مقصدها حذف شود؟ سوابق محتوای قبلی باقی می‌مانند.'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('انصراف')),
                                    FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('حذف')),
                                  ],
                                ),
                              );
                              if (!context.mounted) return;
                              if (ok == true) await store.delete(item.id);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('ویرایش')),
                            PopupMenuItem(value: 'delete', child: Text('حذف')),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      );
}
