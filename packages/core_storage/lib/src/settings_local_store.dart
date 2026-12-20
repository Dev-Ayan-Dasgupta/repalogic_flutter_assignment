import 'package:hive/hive.dart';

import 'dart:typed_data';

class SettingsLocalStore {
  SettingsLocalStore(this._box);

  static const boxName = 'app_settings';
  final Box<dynamic> _box;

  static Future<SettingsLocalStore> initialize() async =>
      SettingsLocalStore(await Hive.openBox<dynamic>(boxName));

  String? readString(String key) => _box.get(key) as String?;
  bool? readBool(String key) => _box.get(key) as bool?;
  Uint8List? readBytes(String key) => _box.get(key) as Uint8List?;
  Future<void> write(String key, Object? value) async {
    if (value == null) {
      await _box.delete(key);
    } else {
      await _box.put(key, value);
    }
  }
}
