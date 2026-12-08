import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class ClosetSnapshot {
  const ClosetSnapshot({
    required this.garments,
    required this.outfits,
    required this.deletedGarments,
    required this.renamedGarments,
  });

  final List<Map<String, String>> garments;
  final List<Map<String, String>> outfits;
  final List<String> deletedGarments;
  final Map<String, String> renamedGarments;
}

class ClosetStore {
  Future<File> _manifest() async {
    final root = await getApplicationDocumentsDirectory();
    return File('${root.path}/wardrobe/closet.json');
  }

  Future<ClosetSnapshot> load() async {
    final file = await _manifest();
    if (!await file.exists()) {
      return const ClosetSnapshot(
        garments: [],
        outfits: [],
        deletedGarments: [],
        renamedGarments: {},
      );
    }
    try {
      final json = jsonDecode(await file.readAsString());
      if (json is! Map<String, dynamic>) throw const FormatException();
      return ClosetSnapshot(
        garments: _records(json['garments']),
        outfits: _records(json['outfits']),
        deletedGarments: _strings(json['deletedGarments']),
        renamedGarments: _stringMap(json['renamedGarments']),
      );
    } on FormatException {
      return const ClosetSnapshot(
        garments: [],
        outfits: [],
        deletedGarments: [],
        renamedGarments: {},
      );
    }
  }

  Future<void> save({
    required List<Map<String, String>> garments,
    required List<Map<String, String>> outfits,
    required List<String> deletedGarments,
    required Map<String, String> renamedGarments,
  }) async {
    final file = await _manifest();
    await file.parent.create(recursive: true);
    final temporary = File('${file.path}.tmp');
    await temporary.writeAsString(
      jsonEncode({
        'garments': garments,
        'outfits': outfits,
        'deletedGarments': deletedGarments,
        'renamedGarments': renamedGarments,
      }),
      flush: true,
    );
    await temporary.rename(file.path);
  }

  List<Map<String, String>> _records(Object? source) {
    if (source is! List<dynamic>) return [];
    return [
      for (final value in source)
        if (value is Map<String, dynamic>)
          value.map((key, item) => MapEntry(key, item.toString())),
    ];
  }

  List<String> _strings(Object? source) {
    if (source is! List<dynamic>) return [];
    return [
      for (final value in source)
        if (value is String) value,
    ];
  }

  Map<String, String> _stringMap(Object? source) {
    if (source is! Map<String, dynamic>) return {};
    return source.map((key, value) => MapEntry(key, value.toString()));
  }
}
