import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'canvas_engine_design_screen.dart';
import 'package:ffmpeg_kit_flutter_new_video/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_video/return_code.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import '../../../app/storage/app_storage_directory.dart';
import 'package:share_plus/share_plus.dart';

import '../../editor/data/content_store.dart';
import '../../editor/domain/content_item.dart';

class DesignStudioScreen extends StatefulWidget {
  const DesignStudioScreen({required this.contentStore, this.projectKey = 'draft', super.key});
  final ContentStore contentStore;
  final String projectKey;

  @override
  State<DesignStudioScreen> createState() => _DesignStudioScreenState();
}

class _DesignStudioScreenState extends State<DesignStudioScreen> {
  final _canvasKey = GlobalKey();
  final _picker = ImagePicker();
  final List<_DesignLayer> _layers = [];
  int _selected = -1;
  String _preset = 'پست مربع';
  double _ratio = 1;
  int _outputWidth = 1080;
  int _outputHeight = 1080;
  Color _background = const Color(0xff171717);
  String? _backgroundImagePath;
  bool _gradient = false;
  bool _showLogo = true;
  double _logoScale = .19;
  double _logoX = .76;
  double _logoY = .88;
  bool _showFrame = true;
  bool _showShadow = true;
  double _cornerRadius = 16;
  bool _busy = false;
  double _scaleStartWidth = 0;
  double _scaleStartHeight = 0;
  List<File> _templates = [];

  static const _palette = [
    Color(0xff171717), Color(0xfff4ead7), Color(0xff183b32),
    Color(0xff9c2f24), Color(0xff172c55), Color(0xffd4aa52),
    Color(0xffe9e9e9), Color(0xff36243d),
  ];

  @override
  void initState() {
    super.initState();
    _loadTemplates();
    _layers.add(_DesignLayer(
      id: 'headline',
      text: 'عنوان محتوای شما',
      x: .08, y: .35, width: .84, height: .28,
      fontSize: 30, color: Colors.white, bold: true,
    ));
    _loadLastProject();
  }

  double get _canvasWidth => _ratio >= 1 ? 320 : 320 * _ratio;
  double get _canvasHeight => _ratio >= 1 ? 320 / _ratio : 320;

  Future<Directory> _designDirectory() async {
    final support = await AppStorageDirectory.getDocumentsDirectory();
    final directory = Directory('${support.path}/design_templates');
    await directory.create(recursive: true);
    return directory;
  }

  Future<File> _projectFile() async {
    final safeKey = widget.projectKey.replaceAll(RegExp(r'[^a-zA-Z0-9_\u0600-\u06FF-]'), '_');
    return File('${(await _designDirectory()).path}/project_$safeKey.json');
  }

  Future<void> _loadTemplates() async {
    try {
      final directory = await _designDirectory();
      final files = directory.listSync().whereType<File>()
          .where((file) => file.path.endsWith('.json') && !file.path.contains('/project_')).toList();
      if (mounted) setState(() => _templates = files);
    } catch (_) {}
  }

  Map<String, Object?> _document() => {
    'version': 1,
    'projectKey': widget.projectKey,
    'preset': _preset,
    'ratio': _ratio,
    'outputWidth': _outputWidth,
    'outputHeight': _outputHeight,
    'background': _background.value,
    'backgroundImagePath': _backgroundImagePath,
    'gradient': _gradient,
    'showLogo': _showLogo,
    'logoScale': _logoScale,
    'logoX': _logoX,
    'logoY': _logoY,
    'showFrame': _showFrame,
    'showShadow': _showShadow,
    'cornerRadius': _cornerRadius,
    'layers': _layers.map((layer) => layer.toJson()).toList(),
  };

  Future<void> _saveTemplate() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ذخیره قالب شخصی'),
        content: TextField(controller: controller, autofocus: true,
          decoration: const InputDecoration(labelText: 'نام قالب')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('ذخیره')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.isEmpty) return;
    final safe = name.replaceAll(RegExp(r'[^\w\u0600-\u06FF -]'), '_');
    final file = File('${(await _designDirectory()).path}/$safe.json');
    await file.writeAsString(jsonEncode(_document()), flush: true);
    await _loadTemplates();
    if (mounted) _message('قالب «$name» ذخیره شد.');
  }

  Future<void> _applyDocument(Map<String, dynamic> data) async {
    if (!mounted) return;
    setState(() {
      _preset = data['preset'] as String? ?? _preset;
      _ratio = (data['ratio'] as num?)?.toDouble() ?? 1;
      _outputWidth = (data['outputWidth'] as num?)?.toInt() ?? 1080;
      _outputHeight = (data['outputHeight'] as num?)?.toInt() ?? (_outputWidth / _ratio).round();
      _background = Color((data['background'] as num?)?.toInt() ?? 0xff171717);
      _backgroundImagePath = data['backgroundImagePath'] as String?;
      _gradient = data['gradient'] as bool? ?? false;
      _showLogo = data['showLogo'] as bool? ?? true;
      _logoScale = (data['logoScale'] as num?)?.toDouble() ?? .19;
      _logoX = (data['logoX'] as num?)?.toDouble() ?? .76;
      _logoY = (data['logoY'] as num?)?.toDouble() ?? .88;
      _showFrame = data['showFrame'] as bool? ?? true;
      _showShadow = data['showShadow'] as bool? ?? true;
      _cornerRadius = (data['cornerRadius'] as num?)?.toDouble() ?? 16;
      _layers
        ..clear()
        ..addAll((data['layers'] as List? ?? [])
            .whereType<Map>()
            .map((item) => _DesignLayer.fromJson(Map<String, dynamic>.from(item))));
      _selected = _layers.isEmpty ? -1 : 0;
    });
  }

  Future<void> _loadLastProject() async {
    try {
      final file = await _projectFile();
      if (await file.exists()) {
        await _applyDocument(jsonDecode(await file.readAsString()) as Map<String, dynamic>);
      }
    } catch (_) {}
  }

  Future<void> _saveProject() async {
    final file = await _projectFile();
    await file.writeAsString(jsonEncode(_document()), flush: true);
    if (mounted) _message('طرح فعلی ذخیره شد.');
  }

  Future<void> _loadTemplate(File file) async {
    try {
      await _applyDocument(jsonDecode(await file.readAsString()) as Map<String, dynamic>);
      if (mounted) _message('قالب بارگذاری شد.');
    } catch (error) {
      _message('بارگذاری قالب ناموفق بود: $error');
    }
  }

  Future<void> _customSize() async {
    final width = TextEditingController(text: '1080');
    final height = TextEditingController(text: '1350');
    final result = await showDialog<List<int>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('اندازه سفارشی بوم'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: width, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'عرض')),
          TextField(controller: height, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'ارتفاع')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
          FilledButton(onPressed: () {
            final w = int.tryParse(width.text);
            final h = int.tryParse(height.text);
            if (w != null && h != null && w >= 100 && h >= 100 && w <= 3000 && h <= 3000 && w / h >= .4 && w / h <= 2.5) {
              Navigator.pop(context, [w, h]);
            }
          }, child: const Text('اعمال اندازه')),
        ],
      ),
    );
    width.dispose();
    height.dispose();
    if (result != null) setState(() {
      _preset = 'سفارشی';
      _outputWidth = result[0];
      _outputHeight = result[1];
      _ratio = result[0] / result[1];
    });
  }

  void _applyBuiltinTemplate(String template) {
    setState(() {
      _layers.clear();
      if (template == 'استوری') {
        _preset = 'استوری'; _ratio = 9 / 16; _outputWidth = 1080; _outputHeight = 1920; _background = const Color(0xff173b33);
        _layers.add(_DesignLayer(id: 'story-title', text: 'یک پیام تازه', x: .08, y: .28, width: .84, height: .22, fontSize: 32, color: Colors.white, bold: true));
        _layers.add(_DesignLayer(id: 'story-subtitle', text: 'متن تکمیلی خود را اینجا بنویسید', x: .1, y: .55, width: .8, height: .18, fontSize: 18, color: Colors.white));
      } else if (template == 'متن و عکس') {
        _preset = 'پست عمودی'; _ratio = 4 / 5; _outputWidth = 1080; _outputHeight = 1350; _background = const Color(0xfff4ead7);
        _layers.add(_DesignLayer(id: 'photo-caption', text: 'عنوان تصویر', x: .08, y: .72, width: .84, height: .2, fontSize: 26, color: const Color(0xff171717), bold: true));
      } else if (template == 'کاور ویدئو') {
        _preset = 'کاور ویدئو'; _ratio = 16 / 9; _outputWidth = 1920; _outputHeight = 1080; _background = const Color(0xff172c55);
        _layers.add(_DesignLayer(id: 'video-title', text: 'عنوان ویدئو', x: .08, y: .35, width: .84, height: .3, fontSize: 30, color: Colors.white, bold: true));
      } else {
        _preset = 'پست مربع'; _ratio = 1; _outputWidth = 1080; _outputHeight = 1080; _background = const Color(0xff171717);
        _layers.add(_DesignLayer(id: 'poster-title', text: 'پیام اصلی شما', x: .08, y: .34, width: .84, height: .3, fontSize: 32, color: Colors.white, bold: true));
      }
      _selected = _layers.length - 1;
    });
  }
  Future<void> _addText() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('افزودن لایه متنی'),
        content: TextField(controller: controller, autofocus: true, maxLines: 4,
          textDirection: TextDirection.rtl,
          decoration: const InputDecoration(hintText: 'متن فارسی را وارد کن')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('افزودن')),
        ],
      ),
    );
    controller.dispose();
    if (text == null || text.isEmpty) return;
    setState(() {
      _layers.add(_DesignLayer(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: text, x: .1, y: .42, width: .8, height: .25,
        fontSize: 25, color: Colors.white,
      ));
      _selected = _layers.length - 1;
    });
  }

  Future<void> _editLayerText(_DesignLayer layer) async {
    final controller = TextEditingController(text: layer.text);
    final value = await showDialog<String>(context: context, builder: (context) => AlertDialog(
      title: const Text('ویرایش متن لایه'),
      content: TextField(controller: controller, autofocus: true, maxLines: 5, textDirection: TextDirection.rtl),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('انصراف')),
        FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('ثبت تغییر'))],
    ));
    controller.dispose();
    if (value != null) setState(() => layer.text = value);
  }

  void _addDecoration() {
    setState(() {
      _layers.add(_DesignLayer(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: '✦', x: .42, y: .2, width: .16, height: .16,
        fontSize: 42, color: const Color(0xffd4aa52), bold: true,
      ));
      _selected = _layers.length - 1;
    });
  }

  Future<void> _addBackgroundImage() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    try {
      final path = await widget.contentStore.copyMedia(file);
      setState(() => _backgroundImagePath = path);
    } catch (error) {
      _message('انتخاب تصویر پس‌زمینه ناموفق بود: $error');
    }
  }

  Future<void> _addImage() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    try {
      final path = await widget.contentStore.copyMedia(file);
      setState(() {
        _layers.add(_DesignLayer(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          imagePath: path, x: .12, y: .18, width: .76, height: .46,
          fontSize: 18, color: Colors.white,
        ));
        _selected = _layers.length - 1;
      });
    } catch (error) {
      _message('افزودن تصویر ناموفق بود: $error');
    }
  }

  Future<void> _export({required bool interactive}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final boundary = _canvasKey.currentContext!.findRenderObject()
          as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: _outputWidth / _canvasWidth);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw StateError('تولید تصویر خروجی ناموفق بود.');
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      final directory = await AppStorageDirectory.getDocumentsDirectory();
      final exports = Directory('${directory.path}/exports');
      await exports.create(recursive: true);
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final imageFile = File('${exports.path}/chaysa_design_$stamp.png');
      await imageFile.writeAsBytes(bytes, flush: true);
      if (await imageFile.length() < 1000) {
        throw StateError('فایل خروجی معتبر نیست.');
      }
      final archivedImagePath = await widget.contentStore.copyMedia(XFile(imageFile.path));
      await widget.contentStore.save(ContentItem(
        id: 'design-$stamp',
        title: 'خروجی طراحی $stamp',
        body: 'خروجی گرافیکی تولیدشده در استودیوی طراحی چایسا',
        description: 'تصویر آماده انتشار',
        hashtags: '',
        link: '',
        createdAt: DateTime.now(),
        mediaPath: archivedImagePath,
        mediaName: imageFile.uri.pathSegments.last,
      ));
      if (interactive) {
        final encoded = base64Encode(bytes);
        final html = '''<!doctype html><html lang="fa" dir="rtl"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>محتوای چایسا</title><body style="margin:0;background:#111;color:white;font-family:sans-serif;text-align:center"><img style="display:block;width:100%;height:auto" src="data:image/png;base64,$encoded"><a href="https://chaysa.up.railway.app/" style="display:inline-block;margin:24px;padding:14px 24px;border-radius:12px;background:#d4aa52;color:#171717;text-decoration:none;font-weight:bold">ورود به فروشگاه چایسا</a></body></html>''';
        final htmlFile = File('${exports.path}/chaysa_design_$stamp.html');
        await htmlFile.writeAsString(html, flush: true);
        await SharePlus.instance.share(ShareParams(files: [XFile(htmlFile.path)], text: 'خروجی تعاملی چایسا'));
      } else {
        var gallerySaved = false;
        try {
          await Gal.putImage(imageFile.path, album: 'CHAYSA');
          gallerySaved = true;
        } catch (_) {
          // The archive copy and share action remain available without gallery permission.
        }
        await SharePlus.instance.share(ShareParams(files: [XFile(imageFile.path)], text: 'محتوای آماده انتشار چایسا'));
        if (mounted) _message(gallerySaved
            ? 'تصویر در آرشیو و گالری ذخیره و آماده اشتراک‌گذاری شد.'
            : 'تصویر در آرشیو ذخیره شد؛ مجوز گالری داده نشد. فایل برای اشتراک‌گذاری آماده است.');
      }
      if (interactive && mounted) _message('فایل تعاملی با دکمه ورود به فروشگاه ساخته شد.');
    } catch (error) {
      if (mounted) _message('ساخت خروجی ناموفق بود: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }


  Future<void> _exportShortClip() async {
    if (_busy) return;
    setState(() => _busy = true);
    File? frameFile;
    File? outputFile;
    try {
      final boundary = _canvasKey.currentContext!.findRenderObject()
          as RenderRepaintBoundary;
      final image = await boundary.toImage(
        pixelRatio: _outputWidth / _canvasWidth,
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw StateError('ساخت تصویر پایه کلیپ ناموفق بود.');
      final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      final directory = await AppStorageDirectory.getDocumentsDirectory();
      final exports = Directory('${directory.path}/video_exports');
      await exports.create(recursive: true);
      final stamp = DateTime.now().millisecondsSinceEpoch;
      frameFile = File('${exports.path}/design_frame_$stamp.png');
      outputFile = File('${exports.path}/design_clip_$stamp.mp4');
      await frameFile.writeAsBytes(bytes, flush: true);
      final width = _outputWidth.isEven ? _outputWidth : _outputWidth - 1;
      final height = _outputHeight.isEven ? _outputHeight : _outputHeight - 1;
      final command = '-y -loop 1 -i ${frameFile.path} -t 8 -vf "scale=$width:$height:force_original_aspect_ratio=decrease,pad=$width:$height:(ow-iw)/2:(oh-ih)/2,format=yuv420p" -r 30 -c:v mpeg4 -q:v 4 -an -movflags +faststart ${outputFile.path}';
      final session = await FFmpegKit.execute(command);
      final returnCode = await session.getReturnCode();
      if (!ReturnCode.isSuccess(returnCode)) {
        final logs = await session.getAllLogsAsString() ?? '';
        final excerpt = logs.substring(0, logs.length.clamp(0, 1200).toInt());
        throw StateError('تولید کلیپ ناموفق بود: $excerpt');
      }
      if (!await outputFile.exists() || await outputFile.length() < 2048) {
        throw StateError('فایل کلیپ خروجی معتبر نیست.');
      }
      final storedPath = await widget.contentStore.copyMedia(XFile(outputFile.path));
      final size = await File(storedPath).length();
      await widget.contentStore.save(ContentItem(
        id: 'design-clip-$stamp',
        title: 'کلیپ طراحی $stamp',
        body: 'کلیپ هشت‌ثانیه‌ای تولیدشده از طرح استودیوی طراحی',
        description: 'ویدئوی آماده اشتراک‌گذاری',
        hashtags: '',
        link: '',
        createdAt: DateTime.now(),
        mediaPath: storedPath,
        mediaName: 'chaysa_design_$stamp.mp4',
        originalSizeBytes: size,
      ));
      var gallerySaved = false;
      try {
        await Gal.putVideo(storedPath, album: 'CHAYSA');
        gallerySaved = true;
      } catch (_) {
        // The archived copy remains available if gallery access is denied.
      }
      await SharePlus.instance.share(ShareParams(
        files: [XFile(storedPath)],
        text: 'کلیپ آماده انتشار چایسا',
      ));
      if (mounted) {
        _message(gallerySaved
            ? 'کلیپ ۸ ثانیه‌ای در آرشیو و گالری ذخیره و برای اشتراک‌گذاری آماده شد.'
            : 'کلیپ در آرشیو ذخیره شد؛ ذخیره گالری انجام نشد.');
      }
    } catch (error) {
      if (mounted) _message('ساخت کلیپ ناموفق بود: $error');
    } finally {
      if (frameFile != null && await frameFile.exists()) await frameFile.delete();
      if (outputFile != null && await outputFile.exists()) await outputFile.delete();
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  void _setPreset(String value) {
    final ratios = {
      'پست مربع': 1.0,
      'پست عمودی': 4 / 5,
      'پست افقی': 16 / 9,
      'استوری': 9 / 16,
      'کاور ویدئو': 16 / 9,
    };
    setState(() {
      _preset = value;
      _ratio = ratios[value] ?? 1;
      if (value == 'پست مربع') { _outputWidth = 1080; _outputHeight = 1080; }
      if (value == 'پست عمودی') { _outputWidth = 1080; _outputHeight = 1350; }
      if (value == 'پست افقی' || value == 'کاور ویدئو') { _outputWidth = 1920; _outputHeight = 1080; }
      if (value == 'استوری') { _outputWidth = 1080; _outputHeight = 1920; }
    });
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected >= 0 && _selected < _layers.length
        ? _layers[_selected] : null;
    return Scaffold(
      appBar: AppBar(
        title: const Text('استودیوی طراحی'),
        actions: [
          IconButton(
            tooltip: 'ویرایشگر آزمایشی جدید',
            icon: const Icon(Icons.auto_awesome),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CanvasEngineDesignScreen(
                  contentStore: widget.contentStore,
                  projectKey: widget.projectKey,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            DropdownButton<String>(
              value: _preset,
              items: ['پست مربع','پست عمودی','پست افقی','استوری','کاور ویدئو','سفارشی']
                  .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) { if (v == 'سفارشی') { _customSize(); } else if (v != null) _setPreset(v); },
            ),
            OutlinedButton.icon(onPressed: _addText, icon: const Icon(Icons.text_fields), label: const Text('متن')),
            OutlinedButton.icon(onPressed: _addImage, icon: const Icon(Icons.image_outlined), label: const Text('لایه تصویر')),
            OutlinedButton.icon(onPressed: _addBackgroundImage, icon: const Icon(Icons.wallpaper_outlined), label: const Text('تصویر پس‌زمینه')),
            OutlinedButton.icon(onPressed: _addDecoration, icon: const Icon(Icons.auto_awesome), label: const Text('عنصر تزئینی')),
          ]),
          const SizedBox(height: 12),
          Center(
            child: RepaintBoundary(
              key: _canvasKey,
              child: Container(
                width: _canvasWidth,
                height: _canvasHeight,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: _gradient ? null : _background,
                  gradient: _gradient ? LinearGradient(
                    colors: [_background, _background.withValues(alpha: .45)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight) : null,
                  image: _backgroundImagePath != null && File(_backgroundImagePath!).existsSync()
                      ? DecorationImage(image: FileImage(File(_backgroundImagePath!)), fit: BoxFit.cover)
                      : null,
                  borderRadius: BorderRadius.circular(_cornerRadius),
                  border: _showFrame ? Border.all(color: Colors.white24, width: 2) : null,
                  boxShadow: _showShadow ? const [BoxShadow(color: Colors.black45, blurRadius: 18, offset: Offset(0, 8))] : null,
                ),
                child: Stack(children: [
                  for (var i = 0; i < _layers.length; i++)
                    _buildLayer(_layers[i], i),
                  if (_showLogo)
                    Positioned(
                      left: _canvasWidth * _logoX,
                      top: _canvasHeight * _logoY,
                      width: _canvasWidth * _logoScale,
                      child: Image.asset('assets/chaysa_logo.png', fit: BoxFit.contain),
                    ),
                  Positioned(
                    left: 18, right: 18, bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
                      decoration: BoxDecoration(color: const Color(0xffd4aa52), borderRadius: BorderRadius.circular(10)),
                      child: const Text('ورود به فروشگاه چایسا', textAlign: TextAlign.center,
                        style: TextStyle(color: Color(0xff171717), fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('ابعاد خروجی: ${_outputWidth} × ${_outputHeight} پیکسل', textAlign: TextAlign.center),
          Text('پس‌زمینه و قالب', style: Theme.of(context).textTheme.titleMedium),
          Wrap(spacing: 8, children: [
            for (final color in _palette)
              InkWell(
                onTap: () => setState(() => _background = color),
                child: Container(width: 30, height: 30, decoration: BoxDecoration(
                  color: color, shape: BoxShape.circle,
                  border: Border.all(color: _background == color ? Colors.blue : Colors.grey))),
              ),
            FilterChip(label: const Text('گرادیان'), selected: _gradient,
              onSelected: (v) => setState(() => _gradient = v)),
            FilterChip(label: const Text('لوگوی ثابت چایسا'), selected: _showLogo,
              onSelected: (v) => setState(() => _showLogo = v)),
          ]),
          if (_showLogo) ...[
            Row(children: [const Text('اندازه لوگو'), Expanded(child: Slider(value: _logoScale, min: .1, max: .32, onChanged: (v) => setState(() => _logoScale = v)))]),
            Row(children: [const Text('جای افقی'), Expanded(child: Slider(value: _logoX, min: 0, max: .8, onChanged: (v) => setState(() => _logoX = v)))]),
            Row(children: [const Text('جای عمودی'), Expanded(child: Slider(value: _logoY, min: 0, max: .9, onChanged: (v) => setState(() => _logoY = v)))]),
          ],
          Wrap(spacing: 8, children: [
            FilterChip(label: const Text('قاب'), selected: _showFrame, onSelected: (v) => setState(() => _showFrame = v)),
            FilterChip(label: const Text('سایه'), selected: _showShadow, onSelected: (v) => setState(() => _showShadow = v)),
          ]),
          Row(children: [const Text('گردی گوشه‌ها'), Expanded(child: Slider(value: _cornerRadius, min: 0, max: 32, onChanged: (v) => setState(() => _cornerRadius = v)))]),
          Text('قالب‌های آماده', style: Theme.of(context).textTheme.titleSmall),
          Wrap(spacing: 8, children: [
            for (final template in ['پوستر متنی','متن و عکس','استوری','کاور ویدئو'])
              ActionChip(label: Text(template), onPressed: () => _applyBuiltinTemplate(template)),
          ]),
          if (selected != null && selected.imagePath != null) ...[
            Text('تنظیم قاب و برش تصویر', style: Theme.of(context).textTheme.titleSmall),
            DropdownButtonFormField<BoxFit>(
              initialValue: selected.fit,
              decoration: const InputDecoration(labelText: 'نحوه قرارگیری تصویر'),
              items: const [
                DropdownMenuItem(value: BoxFit.cover, child: Text('پرکردن قاب با برش')),
                DropdownMenuItem(value: BoxFit.contain, child: Text('نمایش کامل تصویر')),
                DropdownMenuItem(value: BoxFit.fill, child: Text('کشیدن تا پرشدن قاب')),
                DropdownMenuItem(value: BoxFit.fitWidth, child: Text('تناسب با عرض')),
                DropdownMenuItem(value: BoxFit.fitHeight, child: Text('تناسب با ارتفاع')),
              ],
              onChanged: (value) => setState(() => selected.fit = value ?? BoxFit.cover),
            ),
          ],
          const Divider(height: 28),
          Text('لایه‌ها', style: Theme.of(context).textTheme.titleMedium),
          if (_layers.isEmpty) const Text('هنوز لایه‌ای اضافه نشده است.'),
          for (var i = 0; i < _layers.length; i++)
            ListTile(
              dense: true,
              selected: _selected == i,
              leading: Icon(_layers[i].imagePath == null ? Icons.text_fields : Icons.image),
              title: Text(_layers[i].imagePath == null ? _layers[i].text : 'لایه تصویر'),
              onTap: () => setState(() => _selected = i),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(
                  tooltip: 'انتقال لایه به جلو',
                  icon: const Icon(Icons.arrow_upward),
                  onPressed: i == _layers.length - 1 ? null : () => setState(() {
                    final layer = _layers.removeAt(i);
                    _layers.insert(i + 1, layer);
                    _selected = i + 1;
                  }),
                ),
                IconButton(
                  tooltip: 'انتقال لایه به عقب',
                  icon: const Icon(Icons.arrow_downward),
                  onPressed: i == 0 ? null : () => setState(() {
                    final layer = _layers.removeAt(i);
                    _layers.insert(i - 1, layer);
                    _selected = i - 1;
                  }),
                ),
                IconButton(icon: const Icon(Icons.delete_outline),
                  onPressed: () => setState(() {
                    _layers.removeAt(i);
                    _selected = _layers.isEmpty ? -1 : _selected.clamp(0, _layers.length - 1).toInt();
                  })),
              ]),
            ),
          if (selected != null && selected.imagePath == null) ...[
            Text('تنظیم متن انتخاب‌شده', style: Theme.of(context).textTheme.titleSmall),
            Row(children: [
              const Text('اندازه'),
              Expanded(child: Slider(value: selected.fontSize.clamp(12, 64).toDouble(),
                min: 12, max: 64,
                onChanged: (v) => setState(() => selected.fontSize = v))),
              IconButton(icon: Icon(Icons.format_bold,
                color: selected.bold ? Theme.of(context).colorScheme.primary : null),
                onPressed: () => setState(() => selected.bold = !selected.bold)),
            ]),
            Row(children: [
              IconButton(icon: const Icon(Icons.format_align_right), onPressed: () => setState(() => selected.alignment = TextAlign.right)),
              IconButton(icon: const Icon(Icons.format_align_center), onPressed: () => setState(() => selected.alignment = TextAlign.center)),
              IconButton(icon: const Icon(Icons.format_align_left), onPressed: () => setState(() => selected.alignment = TextAlign.left)),
            ]),
            Row(children: [const Text('فاصله خطوط'), Expanded(child: Slider(value: selected.lineSpacing.clamp(.8, 2.0).toDouble(), min: .8, max: 2.0, onChanged: (v) => setState(() => selected.lineSpacing = v)))]),
            FilterChip(label: const Text('پس‌زمینه متن'), selected: selected.textBackground != null,
              onSelected: (v) => setState(() => selected.textBackground = v ? const Color(0x99000000) : null)),
            Wrap(spacing: 8, children: [
              for (final color in _palette)
                InkWell(onTap: () => setState(() => selected.color = color),
                  child: Container(width: 26, height: 26, decoration: BoxDecoration(
                    color: color, shape: BoxShape.circle,
                    border: Border.all(color: selected.color == color ? Colors.blue : Colors.grey)))),
              DropdownButton<String>(
                value: selected.fontFamily,
                items: const ['Noto Naskh Arabic','Noto Sans Arabic','sans-serif','serif','monospace']
                    .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                onChanged: (v) => setState(() => selected.fontFamily = v ?? 'sans-serif'),
              ),
            ]),
          ],
          const Divider(height: 28),
          if (_templates.isNotEmpty)
            DropdownButton<File>(
              isExpanded: true,
              hint: const Text('بارگذاری قالب ذخیره‌شده'),
              items: _templates.map((f) => DropdownMenuItem(
                value: f, child: Text(f.uri.pathSegments.last.replaceAll('.json','')))).toList(),
              onChanged: (f) { if (f != null) _loadTemplate(f); },
            ),
          Wrap(spacing: 8, runSpacing: 8, children: [
            OutlinedButton.icon(onPressed: _saveProject,
              icon: const Icon(Icons.save_outlined), label: const Text('ذخیره طرح فعلی')),
            OutlinedButton.icon(onPressed: _saveTemplate,
              icon: const Icon(Icons.bookmark_add_outlined), label: const Text('ذخیره قالب شخصی')),
            FilledButton.icon(onPressed: _busy ? null : () => _export(interactive: false),
              icon: const Icon(Icons.image), label: const Text('خروجی تصویر')),
            OutlinedButton.icon(onPressed: _busy ? null : () => _export(interactive: true),
              icon: const Icon(Icons.link), label: const Text('خروجی تعاملی')),
            OutlinedButton.icon(onPressed: _busy ? null : _exportShortClip,
              icon: const Icon(Icons.movie_creation_outlined),
              label: const Text('ساخت کلیپ کوتاه ۸ ثانیه‌ای')),
          ]),
          if (_busy) const Padding(
            padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
        ],
      ),
    );
  }

  Widget _buildLayer(_DesignLayer layer, int index) {
    final selected = index == _selected;
    return Positioned(
      left: layer.x * _canvasWidth, top: layer.y * _canvasHeight,
      width: layer.width * _canvasWidth, height: layer.height * _canvasHeight,
      child: GestureDetector(
        onTap: () => setState(() => _selected = index),
        onDoubleTap: layer.imagePath == null ? () => _editLayerText(layer) : null,
        onScaleStart: (_) {
          _selected = index;
          _scaleStartWidth = layer.width;
          _scaleStartHeight = layer.height;
        },
        onScaleUpdate: (details) => setState(() {
          _selected = index;
          layer.x = (layer.x + details.focalPointDelta.dx / _canvasWidth).clamp(0.0, .92).toDouble();
          layer.y = (layer.y + details.focalPointDelta.dy / _canvasHeight).clamp(0.0, .9).toDouble();
          layer.width = (_scaleStartWidth * details.scale).clamp(.12, .96).toDouble();
          layer.height = (_scaleStartHeight * details.scale).clamp(.08, .9).toDouble();
        }),
        child: Container(
          decoration: BoxDecoration(
            color: layer.textBackground,
            border: selected ? Border.all(color: Colors.amber, width: 1.5) : null,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: layer.imagePath != null
              ? Image.file(File(layer.imagePath!), fit: layer.fit, width: double.infinity, height: double.infinity)
              : Text(layer.text, textAlign: layer.alignment, textDirection: TextDirection.rtl,
                  style: TextStyle(fontFamily: layer.fontFamily, fontSize: layer.fontSize,
                    fontWeight: layer.bold ? FontWeight.bold : FontWeight.normal,
                    height: layer.lineSpacing,
                    color: layer.color, shadows: const [Shadow(color: Colors.black54, blurRadius: 4)])),
        ),
      ),
    );
  }
}

class _DesignLayer {
  _DesignLayer({
    required this.id, this.text = '', this.imagePath,
    this.fit = BoxFit.cover,
    required this.x, required this.y, required this.width, required this.height,
    required this.fontSize, required this.color, this.bold = false,
    this.fontFamily = 'sans-serif', this.alignment = TextAlign.center,
    this.lineSpacing = 1.2, this.textBackground,
  });
  final String id;
  String text;
  String? imagePath;
  BoxFit fit;
  double x, y, width, height, fontSize;
  Color color;
  bool bold;
  String fontFamily;
  TextAlign alignment;
  double lineSpacing;
  Color? textBackground;

  Map<String, Object?> toJson() => {
    'id': id, 'text': text, 'imagePath': imagePath, 'fit': fit.name, 'x': x, 'y': y,
    'width': width, 'height': height, 'fontSize': fontSize,
    'color': color.value, 'bold': bold, 'fontFamily': fontFamily, 'alignment': alignment.name, 'lineSpacing': lineSpacing, 'textBackground': textBackground?.value,
  };

  factory _DesignLayer.fromJson(Map<String, dynamic> json) => _DesignLayer(
    id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
    text: json['text'] as String? ?? '',
    imagePath: json['imagePath'] as String?,
    fit: BoxFit.values.firstWhere((value) => value.name == json['fit'], orElse: () => BoxFit.cover),
    x: (json['x'] as num?)?.toDouble() ?? .1,
    y: (json['y'] as num?)?.toDouble() ?? .2,
    width: (json['width'] as num?)?.toDouble() ?? .8,
    height: (json['height'] as num?)?.toDouble() ?? .2,
    fontSize: (json['fontSize'] as num?)?.toDouble() ?? 24,
    color: Color((json['color'] as num?)?.toInt() ?? Colors.white.value),
    bold: json['bold'] as bool? ?? false,
    fontFamily: json['fontFamily'] as String? ?? 'sans-serif',
    alignment: TextAlign.values.firstWhere((value) => value.name == json['alignment'], orElse: () => TextAlign.center),
    lineSpacing: (json['lineSpacing'] as num?)?.toDouble() ?? 1.2,
    textBackground: (json['textBackground'] as num?) == null ? null : Color((json['textBackground'] as num).toInt()),
  );
}
