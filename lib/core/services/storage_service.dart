import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService._(this._preferences);

  static const _storageKey = 'trading_app_state_v1';
  final SharedPreferences _preferences;

  static Future<StorageService> load() async =>
      StorageService._(await SharedPreferences.getInstance());

  Map<String, dynamic>? readState() {
    final saved = _preferences.getString(_storageKey);
    if (saved == null) return null;
    return jsonDecode(saved) as Map<String, dynamic>;
  }

  Future<void> writeState(Map<String, Object?> state) async {
    final saved = await _preferences.setString(_storageKey, jsonEncode(state));
    if (!saved) throw StateError('Could not save your trading data.');
  }
}
