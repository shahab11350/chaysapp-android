import 'dart:io';

import 'package:ffmpeg_kit_flutter_new_video/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_video/return_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import '../../../app/storage/app_storage_directory.dart';
import 'package:video_player/video_player.dart';
import 'package:share_plus/share_plus.dart';

import '../../editor/data/content_store.dart';
import '../../editor/domain/content_item.dart';

class VideoWorkflowScreen extends StatefulWidget {
  const VideoWorkflowScreen({required this.store, super.key});
  final ContentStore store;

  @override
  State<VideoWorkflowScreen> createState() => _VideoWorkflowScreenState();
}

class _VideoWorkflowScreenState extends State<VideoWorkflowScreen> {
  final _picker = ImagePicker();
  final Set<String> _compressing = {};
  int _quality = 5;
  int _maxWidth = 1280;
  bool _autoCompress = true;

  bool _isVideo(String? path) {
    if (path == null) return false;
    final lower = path.toLowerCase();
    return ['.mp4','.mov','.m4v','.3gp','.mkv','.webm','.avi','.mpeg','.mpg','.wmv'].any(lower.endsWith);
  }

  Future<void> _pickVideos() async {
    try {
      final selected = await _picker.pickMultipleMedia();
      if (selected.isEmpty) return;
      var added = 0;
      for (final file in selected) {
        if (!_isVideo(file.name)) continue;
        final original = await widget.store.copyMedia(file);
        final bytes = await File(original).length();
        final now = DateTime.now();
        final item = ContentItem(
          id: now.microsecondsSinceEpoch.toString(),
          title: file.name,
          body: 'ویدئوی اصلی در حافظه داخلی استودیو نگهداری می‌شود.',
          description: 'نسخه اصلی حفظ شده است؛ فشرده‌سازی هنوز انجام نشده.',
          hashtags: '',
          link: '',
          createdAt: now,
          mediaPath: original,
          mediaName: file.name,
          originalSizeBytes: bytes,
        );
        await widget.store.save(item);
        added++;
        if (_autoCompress) await _compress(item);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(added == 0 ? 'در انتخاب انجام‌شده ویدئویی پیدا نشد.' : '$added ویدئو به آرشیو استودیو اضافه شد.'),
        ));
      }
    } catch (error) {
      if (mounted) _message('دریافت ویدئو از گالری ناموفق بود: $error');
    }
  }

  Future<void> _compress(ContentItem item) async {
    final source = item.mediaPath;
    if (source == null || !await File(source).exists()) {
      _message('فایل اصلی ویدئو در دسترس نیست؛ نسخه اصلی حذف یا جابه‌جا شده است.');
      return;
    }
    setState(() => _compressing.add(item.id));
    try {
      final directory = await AppStorageDirectory.getDocumentsDirectory();
      final outputDirectory = Directory('${directory.path}/video_exports');
      await outputDirectory.create(recursive: true);
      final output = File('${outputDirectory.path}/${item.id}_compressed.mp4');
      if (await output.exists()) await output.delete();
      final logoData = await rootBundle.load('assets/chaysa_logo.png');
      final logoFile = File('${directory.path}/chaysa_logo_watermark.png');
      await logoFile.writeAsBytes(
        logoData.buffer.asUint8List(logoData.offsetInBytes, logoData.lengthInBytes),
        flush: true,
      );
      final inputPath = source.replaceAll("'", "'\\''");
      final logoPath = logoFile.path.replaceAll("'", "'\\''");
      final outputPath = output.path.replaceAll("'", "'\\''");
      final command = "-y -i '$inputPath' -loop 1 -i '$logoPath' -filter_complex \"[0:v]scale=w='min($_maxWidth,iw)':h='min($_maxWidth,ih)':force_original_aspect_ratio=decrease:force_divisible_by=2[base];[1:v]scale=iw*0.18:-1[logo];[base][logo]overlay=W-w-24:H-h-24:format=auto[vout]\" -map '[vout]' -map '0:a?' -c:v mpeg4 -q:v $_quality -c:a aac -b:a 96k -shortest -movflags +faststart '$outputPath'";
      final session = await FFmpegKit.execute(command);
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        final logs = await session.getAllLogsAsString();
        throw StateError('فشرده‌سازی ناموفق بود. $logs');
      }
      if (!await output.exists() || await output.length() < 1024) {
        throw StateError('خروجی فشرده معتبر نیست؛ فایل اصلی دست‌نخورده باقی ماند.');
      }
      final storedCompressed = await widget.store.copyMedia(XFile(output.path));
      if (await output.exists()) await output.delete();
      final originalSize = await File(source).length();
      final compressedSize = await File(storedCompressed).length();
      await widget.store.save(item.copyWith(
        compressedMediaPath: storedCompressed,
        originalSizeBytes: originalSize,
        compressedSizeBytes: compressedSize,
      ));
      var gallerySaved = false;
      try {
        await Gal.putVideo(storedCompressed, album: 'SHAHAB STUDIO');
        gallerySaved = true;
      } catch (_) {
        // The app archive remains available even if gallery permission is denied.
      }
      if (mounted) {
        final ratio = originalSize == 0 ? 0 : (100 - compressedSize * 100 / originalSize);
        _message('فشرده‌سازی تمام شد؛ کاهش حجم: ${ratio.toStringAsFixed(1)}٪. ${gallerySaved ? 'در گالری هم ذخیره شد.' : 'ذخیره در گالری انجام نشد؛ نسخه آرشیوی موجود است.'}');
      }
    } catch (error) {
      if (mounted) _message('فشرده‌سازی انجام نشد: $error');
    } finally {
      if (mounted) setState(() => _compressing.remove(item.id));
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value), duration: const Duration(seconds: 5)),
    );
  }

  String _size(int? bytes) {
    if (bytes == null) return 'نامشخص';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مدیریت و فشرده‌سازی ویدئو'),
        actions: [
          PopupMenuButton<int>(tooltip: 'کیفیت فشرده‌سازی', icon: const Icon(Icons.tune),
            onSelected: (value) => setState(() => _quality = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 3, child: Text('کیفیت بالا')),
              PopupMenuItem(value: 5, child: Text('متعادل')),
              PopupMenuItem(value: 8, child: Text('کم‌حجم')),
            ]),
          PopupMenuButton<int>(tooltip: 'اندازه خروجی', icon: const Icon(Icons.aspect_ratio),
            onSelected: (value) => setState(() => _maxWidth = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 1920, child: Text('1080p')),
              PopupMenuItem(value: 1280, child: Text('720p')),
              PopupMenuItem(value: 854, child: Text('480p')),
            ]),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _pickVideos,
        icon: const Icon(Icons.video_library_outlined),
        label: const Text('انتخاب چند ویدئو از گالری'),
      ),
      body: AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) {
          final videos = widget.store.items.where((item) =>
            _isVideo(item.mediaPath) || _isVideo(item.compressedMediaPath)).toList();
          if (videos.isEmpty) {
            return Column(children: [
              SwitchListTile(title: const Text('فشرده‌سازی خودکار پس از انتخاب'), value: _autoCompress,
                onChanged: (value) => setState(() => _autoCompress = value)),
              const Expanded(child: Center(child: Padding(
              padding: EdgeInsets.all(28),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.video_collection_outlined, size: 54),
                SizedBox(height: 14),
                Text('ویدئویی در آرشیو نیست', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                SizedBox(height: 8),
                Text('از گالری گوشی یک یا چند ویدئو انتخاب کن. نسخه اصلی در استودیو حفظ می‌شود و در حالت خودکار فشرده‌سازی بلافاصله آغاز می‌شود.', textAlign: TextAlign.center),
              ]),
            ))),
            ]);
          }
          return Column(children: [
            SwitchListTile(title: const Text('فشرده‌سازی خودکار پس از انتخاب'), value: _autoCompress,
              onChanged: (value) => setState(() => _autoCompress = value)),
            Expanded(child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            itemCount: videos.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = videos[index];
              final originalExists = item.mediaPath != null && File(item.mediaPath!).existsSync();
              final compressedExists = item.compressedMediaPath != null && File(item.compressedMediaPath!).existsSync();
              final busy = _compressing.contains(item.id);
              return Card(
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (originalExists) _VideoPreview(path: item.mediaPath!),
                    const SizedBox(height: 8),
                    Text('نسخه اصلی: ${_size(item.originalSizeBytes)}'),
                    Text('نسخه فشرده: ${compressedExists ? _size(item.compressedSizeBytes) : 'هنوز ساخته نشده'}'),
                    if (compressedExists) ...[
                      Text('کاهش حجم: ${item.originalSizeBytes == null || item.originalSizeBytes == 0 ? '—' : (100 - item.compressedSizeBytes! * 100 / item.originalSizeBytes!).toStringAsFixed(1)}٪'),
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: const Text('پیش‌نمایش نسخه فشرده برای مقایسه'),
                        children: [_VideoPreview(path: item.compressedMediaPath!)],
                      ),
                    ],
                    if (compressedExists)
                      SizedBox(width: double.infinity, child: OutlinedButton.icon(
                        onPressed: () => SharePlus.instance.share(ShareParams(
                          files: [XFile(item.compressedMediaPath!)],
                          text: item.title,
                        )),
                        icon: const Icon(Icons.share_outlined),
                        label: const Text('اشتراک‌گذاری نسخه فشرده'),
                      )),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: DropdownButtonFormField<int>(
                        value: _quality,
                        decoration: const InputDecoration(labelText: 'کیفیت خروجی'),
                        items: const [
                          DropdownMenuItem(value: 3, child: Text('کیفیت بالا')),
                          DropdownMenuItem(value: 5, child: Text('متعادل')),
                          DropdownMenuItem(value: 8, child: Text('کم‌حجم')),
                        ],
                        onChanged: busy ? null : (v) => setState(() => _quality = v ?? 5),
                      )),
                      const SizedBox(width: 10),
                      Expanded(child: DropdownButtonFormField<int>(
                        value: _maxWidth,
                        decoration: const InputDecoration(labelText: 'حداکثر عرض'),
                        items: const [
                          DropdownMenuItem(value: 1920, child: Text('1080p')),
                          DropdownMenuItem(value: 1280, child: Text('720p')),
                          DropdownMenuItem(value: 854, child: Text('480p')),
                        ],
                        onChanged: busy ? null : (v) => setState(() => _maxWidth = v ?? 1280),
                      )),
                    ]),
                    const SizedBox(height: 10),
                    SizedBox(width: double.infinity, child: FilledButton.icon(
                      onPressed: busy || !originalExists ? null : () => _compress(item),
                      icon: busy ? const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.compress),
                      label: Text(busy ? 'در حال فشرده‌سازی...' : compressedExists ? 'ساخت دوباره نسخه فشرده' : 'فشرده‌سازی و ذخیره'),
                    )),
                    if (!originalExists)
                      const Text('فایل اصلی پیدا نشد. برای جلوگیری از جایگزینی اشتباه، فشرده‌سازی غیرفعال است.',
                        style: TextStyle(color: Colors.red)),
                  ]),
                ),
              );
            },
          )),
          ]);
        },
      ),
    );
  }
}

class _VideoPreview extends StatefulWidget {
  const _VideoPreview({required this.path});
  final String path;

  @override
  State<_VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<_VideoPreview> {
  late final VideoPlayerController _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(File(widget.path))
      ..initialize().then((_) {
        if (mounted) setState(() {});
      }).catchError((_) {
        if (mounted) setState(() => _failed = true);
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) return const Text('پیش‌نمایش این ویدئو قابل اجرا نیست.');
    if (!_controller.value.isInitialized) {
      return const SizedBox(height: 130, child: Center(child: CircularProgressIndicator()));
    }
    return Column(children: [
      AspectRatio(aspectRatio: _controller.value.aspectRatio,
        child: VideoPlayer(_controller)),
      Row(children: [
        IconButton(
          onPressed: () => setState(() {
            _controller.value.isPlaying ? _controller.pause() : _controller.play();
          }),
          icon: Icon(_controller.value.isPlaying ? Icons.pause : Icons.play_arrow),
        ),
        Text('${_controller.value.duration.inMinutes.toString().padLeft(2, '0')}:${(_controller.value.duration.inSeconds % 60).toString().padLeft(2, '0')}'),
        const Spacer(),
        Text('${_controller.value.size.width.toInt()}×${_controller.value.size.height.toInt()}'),
      ]),
    ]);
  }
}
