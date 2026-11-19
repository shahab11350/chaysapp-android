import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../../design/presentation/design_studio_screen.dart';
import '../../video/presentation/video_workflow_screen.dart';

import '../../publishing/data/publishing_store.dart';
import '../../publishing/domain/publishing_destination.dart';
import '../data/content_store.dart';
import '../domain/content_item.dart';
import 'content_preview.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({
    required this.store,
    required this.publishingStore,
    super.key,
  });

  final ContentStore store;
  final PublishingStore publishingStore;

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
  String? _storedMediaPath;
  final Set<String> _selectedDestinationIds = {};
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
      // Copy the picker cache file immediately. Android may remove the
      // temporary source before the user presses Save.
      final storedPath = await widget.store.copyMedia(file);
      if (!mounted) return;
      setState(() {
        _pickedMedia = file;
        _storedMediaPath = storedPath;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('انتخاب رسانه انجام نشد: $error')),
      );
    }
  }

  ContentItem _draftItem({String? mediaPath}) => ContentItem(
        id: 'preview',
        title: _title.text.trim(),
        body: _body.text.trim(),
        description: _description.text.trim(),
        hashtags: _hashtags.text.trim(),
        link: _link.text.trim(),
        createdAt: DateTime.now(),
        mediaPath: mediaPath ?? _storedMediaPath,
        mediaName: _pickedMedia?.name,
        publications: {
          for (final id in _selectedDestinationIds)
            id: const PublicationRecord(),
        },
      );

  void _preview() {
    if (!_formKey.currentState!.validate()) return;
    showDialog<void>(
      context: context,
      builder: (_) => ContentPreviewDialog(
        item: _draftItem(),
        publishingStore: widget.publishingStore,
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      // Media is already copied into app-owned storage during selection.
      // Never copy again from the temporary picker cache during Save.
      final mediaPath = _storedMediaPath;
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
          publications: {
            for (final id in _selectedDestinationIds)
              id: const PublicationRecord(),
          },
        ),
      );
      if (!mounted) return;
      _clearForm();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('محتوا و مقصدهای انتخاب‌شده در آرشیو ذخیره شدند.')),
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

  Future<void> _prepareShare() async {
    if (!_formKey.currentState!.validate()) return;
    final destinations = widget.publishingStore.destinations
        .where((destination) => _selectedDestinationIds.contains(destination.id))
        .map((destination) => '• ${destination.name} (${destination.platform})')
        .join('\n');
    final text = [
      _title.text.trim(),
      _body.text.trim(),
      if (_description.text.trim().isNotEmpty) _description.text.trim(),
      if (_hashtags.text.trim().isNotEmpty) _hashtags.text.trim(),
      if (_link.text.trim().isNotEmpty) _link.text.trim(),
      if (destinations.isNotEmpty) 'مقصدهای انتخاب‌شده:\n$destinations',
    ].join('\n\n');
    final mediaPath = _storedMediaPath;
    if (mediaPath != null && await File(mediaPath).exists()) {
      await SharePlus.instance.share(ShareParams(files: [XFile(mediaPath)], text: text, subject: _title.text.trim()));
    } else {
      await SharePlus.instance.share(ShareParams(text: text, subject: _title.text.trim()));
    }
  }

  void _clearForm() {
    _title.clear();
    _body.clear();
    _description.clear();
    _hashtags.clear();
    _link.clear();
    setState(() {
      _pickedMedia = null;
      _storedMediaPath = null;
      _selectedDestinationIds.clear();
    });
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
          const Text('محتوا را آماده کن، مقصدهای انتشار را مشخص کن و پیش‌نمایش را ببین.'),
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
                onPressed: () => setState(() {
                  _pickedMedia = null;
                  _storedMediaPath = null;
                }),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => DesignStudioScreen(
                contentStore: widget.store,
                projectKey: _title.text.trim().isEmpty ? 'draft' : _title.text.trim(),
              ),
            )),
            icon: const Icon(Icons.palette_outlined),
            label: const Text('ورود به استودیوی طراحی و خروجی گرافیکی'),
          ),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => VideoWorkflowScreen(store: widget.store),
            )),
            icon: const Icon(Icons.video_settings_outlined),
            label: const Text('مدیریت و فشرده‌سازی ویدئو'),
          ),
          const SizedBox(height: 18),
          Text('مسیرهای انتشار', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          const Text('یک یا چند مقصد را برای این محتوا انتخاب کن.'),
          const SizedBox(height: 8),
          AnimatedBuilder(
            animation: widget.publishingStore,
            builder: (context, _) {
              final destinations = widget.publishingStore.destinations;
              if (destinations.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Expanded(child: Text('هنوز مقصدی ثبت نشده است. ابتدا از بخش «مقصدها» مسیر انتشار را ثبت کن.')),
                        IconButton(
                          tooltip: 'تازه‌سازی فهرست مقصدها',
                          onPressed: () => setState(() {}),
                          icon: const Icon(Icons.refresh),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return Card(
                child: Column(
                  children: destinations.map((PublishingDestination destination) =>
                    CheckboxListTile(
                      value: _selectedDestinationIds.contains(destination.id),
                      title: Text(destination.name),
                      subtitle: Text('${destination.platform} • ${destination.address}'),
                      onChanged: (checked) => setState(() {
                        if (checked == true) {
                          _selectedDestinationIds.add(destination.id);
                        } else {
                          _selectedDestinationIds.remove(destination.id);
                        }
                      }),
                    )).toList(),
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: _saving ? null : _preview,
            icon: const Icon(Icons.visibility_outlined),
            label: const Text('پیش‌نمایش محتوا'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _saving ? null : _prepareShare,
            icon: const Icon(Icons.share_outlined),
            label: const Text('آماده‌سازی و اشتراک‌گذاری دستی'),
          ),
          const SizedBox(height: 10),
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
