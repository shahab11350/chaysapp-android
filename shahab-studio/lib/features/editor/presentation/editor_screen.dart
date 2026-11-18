import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/content_store.dart';
import '../domain/content_item.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({required this.store, super.key});

  final ContentStore store;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _description = TextEditingController();
  final _hashtags = TextEditingController();
  final _link = TextEditingController();
  final _picker = ImagePicker();

  XFile? _pickedMedia;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _description.dispose();
    _hashtags.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _pickMedia() async {
    try {
      final file = await _picker.pickMedia();
      if (!mounted || file == null) return;
      setState(() => _pickedMedia = file);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('انتخاب رسانه انجام نشد: $error')),
      );
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      String? mediaPath;
      if (_pickedMedia != null) {
        mediaPath = await widget.store.copyMedia(_pickedMedia!);
      }
      final now = DateTime.now();
      await widget.store.save(
        ContentItem(
          id: now.microsecondsSinceEpoch.toString(),
          title: _title.text.trim(),
          body: _body.text.trim(),
          description: _description.text.trim(),
          hashtags: _hashtags.text.trim(),
          link: _link.text.trim(),
          createdAt: now,
          mediaPath: mediaPath,
          mediaName: _pickedMedia?.name,
        ),
      );
      if (!mounted) return;
      _clearForm();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('محتوا روی گوشی ذخیره شد.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ذخیره‌سازی ناموفق بود: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _clearForm() {
    _title.clear();
    _body.clear();
    _description.clear();
    _hashtags.clear();
    _link.clear();
    setState(() => _pickedMedia = null);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('ساخت محتوای جدید',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          const Text('اطلاعات را وارد کن و پیش‌نویس را روی همین گوشی نگه دار.'),
          const SizedBox(height: 20),
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(
              labelText: 'عنوان محتوا',
              prefixIcon: Icon(Icons.title),
            ),
            textInputAction: TextInputAction.next,
            validator: (value) =>
                value == null || value.trim().isEmpty ? 'عنوان را وارد کن.' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _body,
            minLines: 5,
            maxLines: 10,
            decoration: const InputDecoration(
              labelText: 'متن اصلی',
              alignLabelWithHint: true,
            ),
            validator: (value) =>
                value == null || value.trim().isEmpty ? 'متن محتوا را وارد کن.' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _description,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'توضیحات تکمیلی',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _hashtags,
            decoration: const InputDecoration(
              labelText: 'هشتگ‌ها',
              hintText: '#چایسا #چای',
              prefixIcon: Icon(Icons.tag),
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _link,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'لینک مرتبط',
              prefixIcon: Icon(Icons.link),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _saving ? null : _pickMedia,
            icon: const Icon(Icons.perm_media_outlined),
            label: const Text('انتخاب تصویر یا ویدئو'),
          ),
          if (_pickedMedia != null) ...[
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.attach_file),
              title: Text(_pickedMedia!.name, maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              trailing: IconButton(
                tooltip: 'حذف رسانه انتخاب‌شده',
                onPressed: () => setState(() => _pickedMedia = null),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(_saving ? 'در حال ذخیره...' : 'ذخیره در آرشیو'),
          ),
        ],
      ),
    );
  }
}
