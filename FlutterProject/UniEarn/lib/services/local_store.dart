import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

/// Thin JSON-string wrapper over Hive for the demo. Providers read once at
/// build() and write on every state change. When the real backend lands,
/// swap these calls for API calls of the same shape.
class LocalStore {
  LocalStore._();

  static const String _boxName = 'uniearn_v1';
  static Box<String>? _box;

  static bool get ready => _box != null;

  static Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox<String>(_boxName);
  }

  // ─ Keys ────────────────────────────────────────────────────────────────
  static const kOnboarding = 'onboarding_completed';
  static const kAuthUser = 'auth_user';
  static const kTasks = 'tasks';
  static const kTransactions = 'transactions';
  static const kNotifications = 'notifications';
  static const kMessages = 'messages';

  // ─ Primitives ──────────────────────────────────────────────────────────
  static bool readBool(String key, {bool fallback = false}) {
    final raw = _box?.get(key);
    if (raw == null) return fallback;
    return raw == 'true';
  }

  static Future<void> writeBool(String key, bool value) async {
    await _box?.put(key, value ? 'true' : 'false');
  }

  // ─ JSON object ─────────────────────────────────────────────────────────
  static Map<String, dynamic>? readObject(String key) {
    final raw = _box?.get(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return json.decode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> writeObject(
    String key,
    Map<String, dynamic>? value,
  ) async {
    if (value == null) {
      await _box?.delete(key);
      return;
    }
    await _box?.put(key, json.encode(value));
  }

  // ─ JSON list ───────────────────────────────────────────────────────────
  static List<Map<String, dynamic>>? readList(String key) {
    final raw = _box?.get(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = json.decode(raw);
      if (decoded is! List) return null;
      return decoded.cast<Map<String, dynamic>>();
    } catch (_) {
      return null;
    }
  }

  static Future<void> writeList(
    String key,
    List<Map<String, dynamic>> list,
  ) async {
    await _box?.put(key, json.encode(list));
  }

  static Future<void> clear() async {
    await _box?.clear();
  }
}
