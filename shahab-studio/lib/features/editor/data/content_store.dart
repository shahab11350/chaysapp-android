import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/content_item.dart';

class ContentStore extends ChangeNotifier {
  List<ContentItem> _items = [];
  bool _isReady = false;
  String? _storageError;
  String? _recoveryNotice;
  Future<void> _writeQueue = Future<void>.value();

  List<ContentItem> get items => List.unmodifiable(_items);
  bool get isReady => _isReady;
  String? get storageError => _storageError;
  String? get recoveryNotice => _recoveryNotice;

  Future<Directory> _dataDirectory() async {
    final directory = await getApplicationSupportDirectory();
    final data = Directory('${directory.path}/data');
    await data.create(recursive: true);
    return data;
  }

  Future<File> _databaseFile() async {
    final directory = await _dataDirectory();
    return File('${directory.path}/shahab_studio_content.json');
  }

  Future<File> _backupFile() async {
    final directory = await _dataDirectory();
    return File('${directory.path}/shahab_studio_content.json.bak');
  }

  Future<void> initialize() async {
    _storageError = null;
    _recoveryNotice = null;
    try {
      final file = await _databaseFile();
      final backup = await _backupFile();
      if (await file.exists()) {
        try {
          _items = await _decodeFile(file);
        } catch (primaryError) {
          if (await backup.exists()) {
            _items = await _decodeFile(backup);
            _recoveryNotice =
                'فایل اصلی آرشیو قابل خواندن نبود؛ نسخه پشتیبان بازیابی شد. فایل معیوب حفظ شده است.';
          } else {
            rethrow;
          }
        }
      } else if (await backup.exists()) {
        _items = await _decodeFile(backup);
        _recoveryNotice = 'آرشیو از نسخه پشتیبان بازیابی شد.';
      } else {
        // One-time migration from the previous app-documents location.
        final legacyDirectory = await getApplicationDocumentsDirectory();
        final legacy = File('${legacyDirectory.path}/shahab_studio_content.json');
        if (await legacy.exists()) {
          _items = await _decodeFile(legacy);
          await _writeSnapshot(_items);
          _recoveryNotice = 'آرشیو قبلی به محل ذخیره‌سازی پایدار منتقل شد.';
        } else {
          _items = [];
        }
      }
      _items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (error) {
      _storageError = 'خواندن آرشیو ناموفق بود؛ برای جلوگیری از حذف اطلاعات، آرشیو خالی جایگزین نشد. جزئیات: $error';
    } finally {
      _isReady = true;
      notifyListeners();
    }
  }

  Future<List<ContentItem>> _decodeFile(File file) async {
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! List) {
      throw const FormatException('ساختار آرشیو باید فهرست محتوا باشد.');
    }
    return decoded
        .whereType<Map>()
        .map((value) => ContentItem.fromJson(Map<String, dynamic>.from(value)))
        .toList();
  }

  Future<String> copyMedia(XFile pickedFile) async {
    final directory = await _dataDirectory();
    final mediaDirectory = Directory('${directory.path}/media');
    await mediaDirectory.create(recursive: true);
    final safeName = pickedFile.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
    final stem = DateTime.now().microsecondsSinceEpoch;
    final destination = File('${mediaDirectory.path}/${stem}_$safeName');
    final temporary = File('${destination.path}.partial');
    try {
      await temporary.writeAsBytes(await pickedFile.readAsBytes(), flush: true);
      if (await temporary.length() == 0) {
        throw const FileSystemException('فایل رسانه خالی است.');
      }
      await temporary.rename(destination.path);
      return destination.path;
    } catch (_) {
      if (await temporary.exists()) await temporary.delete();
      rethrow;
    }
  }

  Future<void> save(ContentItem item) => _serialize(() async {
        final next = [
          item,
          ..._items.where((existing) => existing.id != item.id),
        ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        await _writeSnapshot(next);
        _items = next;
        _storageError = null;
        notifyListeners();
      });

  Future<void> delete(String id) => _serialize(() async {
        final removed = _items.where((item) => item.id == id).toList();
        final next = _items.where((item) => item.id != id).toList();
        await _writeSnapshot(next);
        _items = next;
        final stillUsed = next.map((item) => item.mediaPath).whereType<String>().toSet();
        for (final item in removed) {
          final path = item.mediaPath;
          if (path != null && !stillUsed.contains(path)) {
            final file = File(path);
            if (await file.exists()) await file.delete();
          }
        }
        _storageError = null;
        notifyListeners();
      });

  Future<void> _serialize(Future<void> Function() operation) {
    final result = _writeQueue.then((_) => operation());
    _writeQueue = result.catchError((Object _) {});
    return result;
  }

  Future<void> _writeSnapshot(List<ContentItem> items) async {
    final file = await _databaseFile();
    final backup = await _backupFile();
    final payload = jsonEncode(items.map((item) => item.toJson()).toList());
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(payload, flush: true);
    // Validate the exact bytes before replacing the last known-good archive.
    final verified = jsonDecode(await temporary.readAsString());
    if (verified is! List || verified.length != items.length) {
      await temporary.delete();
      throw const FormatException('اعتبارسنجی فایل آرشیو پس از نوشتن ناموفق بود.');
    }
    if (await file.exists()) {
      await file.copy(backup.path);
    }
    try {
      await temporary.rename(file.path);
    } catch (_) {
      if (await temporary.exists()) await temporary.delete();
      rethrow;
    }
  }
}
