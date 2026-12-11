import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'history_item.dart';

class HistoryRepository {
  static const _key = 'watch_history';
  static const _maxItems = 50;

  /// Newest first.
  Future<List<HistoryItem>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final items = list
          .map((e) => HistoryItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList()
        ..sort((a, b) => b.viewedAt.compareTo(a.viewedAt));
      return items;
    } catch (_) {
      return [];
    }
  }

  Future<void> add(HistoryItem item) async {
    final items = await getAll();
    items.removeWhere((e) => e.movieId == item.movieId);
    items.insert(0, item);
    await _save(items.take(_maxItems).toList());
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  Future<void> _save(List<HistoryItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }
}