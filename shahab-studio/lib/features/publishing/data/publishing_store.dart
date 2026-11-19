import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/publishing_destination.dart';

class PublishingStore extends ChangeNotifier {
  List<PublishingDestination> _destinations = [];
  bool _isReady = false;
  String? _storageError;
  Future<void> _writeQueue = Future<void>.value();

  List<PublishingDestination> get destinations => List.unmodifiable(_destinations);
  bool get isReady => _isReady;
  String? get storageError => _storageError;

  Future<Directory> _dataDirectory() async {
    final directory = await getApplicationSupportDirectory();
    final data = Directory('${directory.path}/data');
    await data.create(recursive: true);
    return data;
  }

  Future<File> _file() async {
    final directory = await _dataDirectory();
    return File('${directory.path}/shahab_studio_destinations.json');
  }

  Future<File> _backup() async {
    final directory = await _dataDirectory();
    return File('${directory.path}/shahab_studio_destinations.json.bak');
  }

  Future<List<PublishingDestination>> _decode(File file) async {
    final value = jsonDecode(await file.readAsString());
    if (value is! List) throw const FormatException('ساختار مقصدها نامعتبر است.');
    return value.whereType<Map>().map((entry) =>
      PublishingDestination.fromJson(Map<String, dynamic>.from(entry))).toList();
  }

  Future<void> initialize() async {
    _storageError = null;
    try {
      final file = await _file();
      final backup = await _backup();
      if (await file.exists()) {
        try {
          _destinations = await _decode(file);
        } catch (_) {
          if (await backup.exists()) {
            _destinations = await _decode(backup);
          } else {
            rethrow;
          }
        }
      } else if (await backup.exists()) {
        _destinations = await _decode(backup);
      } else {
        final legacyDirectory = await getApplicationDocumentsDirectory();
        final legacy = File('${legacyDirectory.path}/shahab_studio_destinations.json');
        _destinations = await legacy.exists() ? await _decode(legacy) : [];
        if (await legacy.exists()) await _writeSnapshot(_destinations);
      }
    } catch (error) {
      _storageError = 'خواندن مقصدهای انتشار ناموفق بود؛ داده‌ها پاک نشده‌اند. جزئیات: $error';
    } finally {
      _isReady = true;
      notifyListeners();
    }
  }

  Future<void> save(PublishingDestination destination) => _serialize(() async {
        final next = [
          destination,
          ..._destinations.where((item) => item.id != destination.id),
        ];
        await _writeSnapshot(next);
        _destinations = next;
        _storageError = null;
        notifyListeners();
      });

  Future<void> delete(String id) => _serialize(() async {
        final next = _destinations.where((item) => item.id != id).toList();
        await _writeSnapshot(next);
        _destinations = next;
        _storageError = null;
        notifyListeners();
      });

  Future<void> _serialize(Future<void> Function() operation) {
    final result = _writeQueue.then((_) => operation());
    _writeQueue = result.catchError((Object _) {});
    return result;
  }

  Future<void> _writeSnapshot(List<PublishingDestination> items) async {
    final file = await _file();
    final backup = await _backup();
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(
      jsonEncode(items.map((item) => item.toJson()).toList()),
      flush: true,
    );
    final verified = jsonDecode(await temporary.readAsString());
    if (verified is! List || verified.length != items.length) {
      await temporary.delete();
      throw const FormatException('اعتبارسنجی فایل مقصدها ناموفق بود.');
    }
    if (await file.exists()) await file.copy(backup.path);
    try {
      await temporary.rename(file.path);
    } catch (_) {
      if (await temporary.exists()) await temporary.delete();
      rethrow;
    }
  }
}
