import 'dart:io';

import 'package:flutter/services.dart';

/// Resolves the app-private documents directory through the Android host.
/// This avoids relying on the path_provider Android plugin for persistent data.
class AppStorageDirectory {
  static const MethodChannel _channel =
      MethodChannel('com.shahab.shahab_studio/storage');

  static Future<Directory> getDocumentsDirectory() async {
    final path = await _channel.invokeMethod<String>('getDocumentsDirectory');
    if (path == null || path.isEmpty) {
      throw StateError('Android did not provide an app documents directory.');
    }
    final directory = Directory(path);
    await directory.create(recursive: true);
    return directory;
  }
}
