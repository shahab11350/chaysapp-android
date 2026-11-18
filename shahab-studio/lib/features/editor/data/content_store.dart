import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/content_item.dart';

class ContentStore extends ChangeNotifier {
  List<ContentItem> _items = [];
  bool _isReady = false;

  List<ContentItem> get items => List.unmodifiable(_items);
  bool get isReady => _isReady;

  Future<File> _databaseFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/shahab_studio_content.json');
  }

  Future<void> initialize() async {
    try {
      final file = await _databaseFile();
      if (await file.exists()) {
        final decoded = jsonDecode(await file.readAsString()) as List<dynamic>;
        _items = decoded
            .whereType<Map<String, dynamic>>()
            .map(ContentItem.fromJson)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
    } catch (_) {
      // Keep the app usable if a local data file is missing or damaged.
      _items = [];
    }
    _isReady = true;
    notifyListeners();
  }

  Future<String> copyMedia(XFile pickedFile) async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final mediaDirectory = Directory('${appDirectory.path}/media');
    await mediaDirectory.create(recursive: true);
    final safeName = pickedFile.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final destination = File(
      '${mediaDirectory.path}/${DateTime.now().microsecondsSinceEpoch}_$safeName',
    );
    await File(pickedFile.path).copy(destination.path);
    return destination.path;
  }

  Future<void> save(ContentItem item) async {
    _items = [
      item,
      ..._items.where((existing) => existing.id != item.id),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await _write();
    notifyListeners();
  }

  Future<void> delete(String id) async {
    final removed = _items.where((item) => item.id == id).toList();
    _items = _items.where((item) => item.id != id).toList();
    await _write();
    for (final item in removed) {
      final path = item.mediaPath;
      if (path != null) {
        final file = File(path);
        if (await file.exists()) await file.delete();
      }
    }
    notifyListeners();
  }

  Future<void> _write() async {
    final file = await _databaseFile();
    await file.writeAsString(
      jsonEncode(_items.map((item) => item.toJson()).toList()),
      flush: true,
    );
  }
}
