import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_canvas_editor/flutter_canvas_editor.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/storage/app_storage_directory.dart';
import '../../editor/data/content_store.dart';
import '../../editor/domain/content_item.dart';

class CanvasEngineDesignScreen extends StatefulWidget {
  const CanvasEngineDesignScreen({
    required this.contentStore,
    this.projectKey = 'draft',
    super.key,
  });

  final ContentStore contentStore;
  final String projectKey;

  @override
  State<CanvasEngineDesignScreen> createState() =>
      _CanvasEngineDesignScreenState();
}

class _CanvasEngineDesignScreenState extends State<CanvasEngineDesignScreen> {
  late final CanvasEditorController _controller;
  final ImagePicker _picker = ImagePicker();
  Future<void> _writeQueue = Future<void>.value();
  bool _busy = false;
  String? _saveError;
  String _format = 'پست مربع';

  static const _formats = <String, Size>{
    'پست مربع': Size(1080, 1080),
    'پست عمودی': Size(1080, 1350),
    'استوری': Size(1080, 1920),
    'بنر افقی': Size(1920, 1080),
  };

  static const _palette = <Color>[
    Color(0xff171717),
    Color(0xff183b32),
    Color(0xff172c55),
    Color(0xff9c2f24),
    Color(0xfff4ead7),
    Color(0xffd4aa52),
    Color(0xffeeeeee),
  ];

  @override
  void initState() {
    super.initState();
    _controller = CanvasEditorController(
      initialDocument: _newDocument(
        const Size(1080, 1080),
        background: const Color(0xff171717),
      ),
      onDocumentChanged: _queueSave,
    );
    unawaited(_loadProject());
  }

  DesignDocument _newDocument(Size size, {required Color background}) {
    final width = size.width.round();
    final height = size.height.round();
    return DesignDocument(
      id: 'shahab-${widget.projectKey}',
      version: 1,
      width: width.toDouble(),
      height: height.toDouble(),
      nodes: [
        BackgroundNode(
          id: 'background',
          frame: Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
          zIndex: 0,
          color: encodeDocumentColor(background),
        ),
        TextNode(
          id: 'headline',
          frame: Rect.fromLTWH(
            width * .08,
            height * .36,
            width * .84,
            height * .24,
          ),
          zIndex: 1,
          text: 'عنوان محتوای شما',
        ),
      ],
    );
  }

  Future<File> _projectFile() async {
    final root = await AppStorageDirectory.getDocumentsDirectory();
    final directory = Directory('${root.path}/canvas_engine_projects');
    await directory.create(recursive: true);
    final safeKey = widget.projectKey.replaceAll(
      RegExp(r'[^a-zA-Z0-9_-]'),
      '_',
    );
    return File('${directory.path}/$safeKey.json');
  }

  void _queueSave(DesignDocument document) {
    final snapshot = jsonEncode(document.toJson());
    _writeQueue = _writeQueue.then((_) async {
      final file = await _projectFile();
      final temporary = File('${file.path}.tmp');
      await temporary.writeAsString(snapshot, flush: true);
      jsonDecode(await temporary.readAsString());
      await temporary.rename(file.path);
    }).catchError((Object error) {
      if (mounted) setState(() => _saveError = error.toString());
    });
  }

  Future<void> _loadProject() async {
    try {
      final file = await _projectFile();
      if (!await file.exists()) return;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('ساختار طرح ذخیره‌شده معتبر نیست.');
      }
      final document = DesignDocument.fromJson(decoded);
      _controller.loadDocument(document);
      if (mounted) {
        setState(() {
          _format = _formatFor(document.width, document.height);
          _saveError = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _saveError = 'بازیابی طرح قبلی انجام نشد: $error');
      }
    }
  }

  String _formatFor(double width, double height) {
    for (final entry in _formats.entries) {
      if (entry.value.width.round() == width &&
          entry.value.height.round() == height) {
        return entry.key;
      }
    }
    return 'اندازه سفارشی';
  }

  Future<void> _changeFormat(String format) async {
    final size = _formats[format];
    if (size == null) return;
    final hasContent = _controller.document.nodes
        .where((node) => node is! BackgroundNode)
        .isNotEmpty;
    if (hasContent) {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('تغییر اندازه بوم'),
          content: const Text(
            'تغییر اندازه، لایه‌های فعلی را با یک طرح تازه جایگزین می‌کند. ادامه می‌دهید؟',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('ساخت بوم تازه'),
            ),
          ],
        ),
      );
      if (accepted != true) return;
    }
    _controller.loadDocument(
      _newDocument(size, background: const Color(0xff171717)),
    );
    if (mounted) setState(() => _format = format);
  }

  Future<void> _addText() async {
    final text = await _textDialog();
    if (text == null || text.trim().isEmpty) return;
    _controller.addTextNode(text: text.trim());
  }

  Future<String?> _textDialog() async {
    final input = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('افزودن متن'),
        content: TextField(
          controller: input,
          autofocus: true,
          maxLines: 4,
          textDirection: TextDirection.rtl,
          decoration: const InputDecoration(hintText: 'متن فارسی را بنویسید'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, input.text),
            child: const Text('افزودن'),
          ),
        ],
      ),
    );
    input.dispose();
    return result;
  }

  Future<void> _addImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    try {
      final storedPath = await widget.contentStore.copyMedia(picked);
      _controller.addImageNode(localPath: storedPath);
    } catch (error) {
      _message('افزودن تصویر انجام نشد: $error');
    }
  }

  void _setBackground(Color color) {
    _controller.updateBackground(encodeDocumentColor(color));
  }

  Future<void> _saveNow() async {
    await _writeQueue;
    _queueSave(_controller.document);
    await _writeQueue;
    if (mounted && _saveError == null) _message('طرح ذخیره شد.');
  }

  Future<Uint8List> _applyChaysaBrandMark(Uint8List sourceBytes) async {
    final sourceCodec = await ui.instantiateImageCodec(sourceBytes);
    final sourceFrame = await sourceCodec.getNextFrame();
    final sourceImage = sourceFrame.image;
    final logoData = await rootBundle.load('assets/chaysa_logo.png');
    final logoCodec = await ui.instantiateImageCodec(
      logoData.buffer.asUint8List(
        logoData.offsetInBytes,
        logoData.lengthInBytes,
      ),
    );
    final logoFrame = await logoCodec.getNextFrame();
    final logoImage = logoFrame.image;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawImage(sourceImage, ui.Offset.zero, ui.Paint());

    final outputWidth = sourceImage.width.toDouble();
    final outputHeight = sourceImage.height.toDouble();
    final logoWidth = outputWidth * .18;
    final logoHeight = logoWidth * logoImage.height / logoImage.width;
    final margin = outputWidth * .035;
    final destination = ui.Rect.fromLTWH(
      outputWidth - logoWidth - margin,
      outputHeight - logoHeight - margin,
      logoWidth,
      logoHeight,
    );
    canvas.drawImageRect(
      logoImage,
      ui.Rect.fromLTWH(
        0,
        0,
        logoImage.width.toDouble(),
        logoImage.height.toDouble(),
      ),
      destination,
      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );

    final picture = recorder.endRecording();
    final composedImage = await picture.toImage(
      sourceImage.width,
      sourceImage.height,
    );
    final data = await composedImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    if (data == null) {
      throw StateError('افزودن نشان چایسا به خروجی ناموفق بود.');
    }
    final result = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );

    sourceImage.dispose();
    logoImage.dispose();
    composedImage.dispose();
    sourceCodec.dispose();
    logoCodec.dispose();
    picture.dispose();
    return result;
  }

  Future<void> _exportPng() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _saveNow();
      final canvasBytes = await _controller.exportToPng(pixelRatio: 1);
      final bytes = await _applyChaysaBrandMark(canvasBytes);
      if (bytes.length < 1000) {
        throw StateError('فایل PNG خروجی معتبر نیست.');
      }
      final root = await AppStorageDirectory.getDocumentsDirectory();
      final exports = Directory('${root.path}/exports');
      await exports.create(recursive: true);
      final stamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${exports.path}/shahab_canvas_$stamp.png');
      await file.writeAsBytes(bytes, flush: true);
      final storedPath = await widget.contentStore.copyMedia(XFile(file.path));
      await widget.contentStore.save(
        ContentItem(
          id: 'canvas-design-$stamp',
          title: 'طرح گرافیکی $stamp',
          body: 'خروجی موتور طراحی Canvas در SHAHAB STUDIO',
          description: 'بنر یا استوری آماده انتشار',
          hashtags: '',
          link: '',
          createdAt: DateTime.now(),
          mediaPath: storedPath,
          mediaName: file.uri.pathSegments.last,
        ),
      );
      try {
        await Gal.putImage(file.path, album: 'SHAHAB STUDIO');
      } catch (_) {
        // The private archive copy remains available if gallery access is denied.
      }
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'طرح آماده انتشار از SHAHAB STUDIO',
        ),
      );
      if (mounted) _message('PNG در آرشیو ذخیره و برای اشتراک‌گذاری آماده شد.');
    } catch (error) {
      if (mounted) _message('ساخت PNG انجام نشد: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _buildSelectedTools(CanvasEditorState state) {
    final selected = state.selectedNode;
    if (selected == null || selected is! TextNode) {
      return const SizedBox.shrink();
    }
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        const Text('اندازه متن'),
        IconButton(
          tooltip: 'کوچک‌تر',
          onPressed: () => _controller.updateTextStyle(
            selected.id,
            fontSize: (selected.fontSize - 2).clamp(10, 120).toDouble(),
          ),
          icon: const Icon(Icons.remove),
        ),
        Text(selected.fontSize.round().toString()),
        IconButton(
          tooltip: 'بزرگ‌تر',
          onPressed: () => _controller.updateTextStyle(
            selected.id,
            fontSize: (selected.fontSize + 2).clamp(10, 120).toDouble(),
          ),
          icon: const Icon(Icons.add),
        ),
        IconButton(
          tooltip: 'پررنگ',
          onPressed: () => _controller.updateTextStyle(
            selected.id,
            fontWeight: selected.fontWeight >= 700 ? 400 : 700,
          ),
          icon: const Icon(Icons.format_bold),
        ),
        IconButton(
          tooltip: 'حذف لایه',
          onPressed: () => _controller.deleteNode(selected.id),
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    );
  }

  Widget _buildLayers() {
    final nodes = _controller.document.nodes
        .where((node) => node is! BackgroundNode)
        .toList()
      ..sort((a, b) => b.zIndex.compareTo(a.zIndex));
    if (nodes.isEmpty) return const Text('لایه‌ای وجود ندارد.');
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final node in nodes)
          ActionChip(
            label: Text(
              node is TextNode ? node.text : 'تصویر',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onPressed: () => _controller.selectNode(node.id),
          ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<CanvasEditorState>(
      stream: _controller.stateStream,
      initialData: _controller.state,
      builder: (context, snapshot) {
        final state = snapshot.data ?? _controller.state;
        final ratio = _controller.document.width /
            _controller.document.height;
        return Scaffold(
          appBar: AppBar(
            title: const Text('استودیوی طراحی جدید'),
            actions: [
              IconButton(
                tooltip: 'بازگشت',
                onPressed: state.canUndo ? _controller.undo : null,
                icon: const Icon(Icons.undo),
              ),
              IconButton(
                tooltip: 'انجام دوباره',
                onPressed: state.canRedo ? _controller.redo : null,
                icon: const Icon(Icons.redo),
              ),
              IconButton(
                tooltip: 'ذخیره',
                onPressed: _saveNow,
                icon: const Icon(Icons.save_outlined),
              ),
              IconButton(
                tooltip: 'خروجی PNG',
                onPressed: _busy ? null : _exportPng,
                icon: const Icon(Icons.ios_share),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Row(
                    children: [
                      DropdownButton<String>(
                        value: _formats.containsKey(_format)
                            ? _format
                            : 'پست مربع',
                        items: _formats.keys
                            .map((name) => DropdownMenuItem(
                                  value: name,
                                  child: Text(name),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) _changeFormat(value);
                        },
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonalIcon(
                        onPressed: _addText,
                        icon: const Icon(Icons.text_fields),
                        label: const Text('متن'),
                      ),
                      const SizedBox(width: 6),
                      FilledButton.tonalIcon(
                        onPressed: _addImage,
                        icon: const Icon(Icons.image_outlined),
                        label: const Text('تصویر'),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: ratio,
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            color: Color(0xff252525),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Stack(
                             fit: StackFit.expand,
                             children: [
                               Directionality(
                                 textDirection: TextDirection.rtl,
                                 child: CanvasEditorWidget(
                                   controller: _controller,
                                   theme: const CanvasTheme(
                                     handleColor: Color(0xffd4aa52),
                                     selectionBorderColor: Color(0xffd4aa52),
                                     handleSize: 10,
                                     selectionBorderWidth: 2,
                                   ),
                                 ),
                               ),
                               Align(
                                 alignment: Alignment.bottomRight,
                                 child: FractionallySizedBox(
                                   widthFactor: .18,
                                   child: Padding(
                                     padding: const EdgeInsets.all(8),
                                     child: IgnorePointer(
                                       child: Image.asset(
                                         'assets/chaysa_logo.png',
                                         fit: BoxFit.contain,
                                       ),
                                     ),
                                   ),
                                 ),
                               ),
                             ],
                           ),
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    border: Border(
                      top: BorderSide(
                        color: Theme.of(context).dividerColor,
                      ),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('رنگ پس‌زمینه'),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final color in _palette)
                            InkWell(
                              onTap: () => _setBackground(color),
                              borderRadius: BorderRadius.circular(20),
                              child: CircleAvatar(
                                radius: 15,
                                backgroundColor: color,
                                child: Icon(
                                  Icons.circle,
                                  size: 10,
                                  color: color.computeLuminance() > .5
                                      ? Colors.black54
                                      : Colors.white54,
                                ),
                              ),
                            ),
                        ],
                      ),
                      _buildSelectedTools(state),
                      const SizedBox(height: 4),
                      const Text('لایه‌های طرح'),
                      _buildLayers(),
                      if (_saveError != null)
                        Text(
                          _saveError!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      if (_busy) const LinearProgressIndicator(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
