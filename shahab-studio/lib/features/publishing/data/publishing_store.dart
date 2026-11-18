import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/publishing_destination.dart';

class PublishingStore extends ChangeNotifier {
  List<PublishingDestination> _destinations = [];
  List<PublishingDestination> get destinations => List.unmodifiable(_destinations);

  Future<File> _file() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/shahab_studio_destinations.json');
  }

  Future<void> initialize() async {
    try {
      final file = await _file();
      if (await file.exists()) {
        final decoded = jsonDecode(await file.readAsString()) as List<dynamic>;
        _destinations = decoded
            .whereType<Map<String, dynamic>>()
            .map(PublishingDestination.fromJson)
            .toList();
      }
    } catch (_) {
      _destinations = [];
    }
    notifyListeners();
  }

  Future<void> save(PublishingDestination destination) async {
    _destinations = [
      destination,
      ..._destinations.where((item) => item.id != destination.id),
    ];
    await _write();
    notifyListeners();
  }

  Future<void> delete(String id) async {
    _destinations = _destinations.where((item) => item.id != id).toList();
    await _write();
    notifyListeners();
  }

  Future<void> _write() async {
    final file = await _file();
    await file.writeAsString(
      jsonEncode(_destinations.map((item) => item.toJson()).toList()),
      flush: true,
    );
  }
}
