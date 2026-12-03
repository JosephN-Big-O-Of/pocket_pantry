import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pantry_item.dart';

/// Holds the items in memory and saves them on the phone (shared_preferences).
class PantryStore extends ChangeNotifier {
  static const _key = 'pantry_items';
  final List<PantryItem> _items = [];

  List<PantryItem> get items => List.unmodifiable(_items);

  PantryItem? byId(String id) {
    for (final i in _items) {
      if (i.id == id) return i;
    }
    return null;
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    _items.clear();
    if (raw != null) {
      try {
        for (final e in jsonDecode(raw) as List) {
          _items.add(PantryItem.fromJson(e as Map<String, dynamic>));
        }
      } catch (_) {
        _items.clear(); // corrupted data: start empty
      }
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(_items.map((i) => i.toJson()).toList()));
  }

  Future<void> add(PantryItem item) async {
    _items.add(item);
    notifyListeners();
    await _save();
  }

  Future<void> update(PantryItem item) async {
    final idx = _items.indexWhere((i) => i.id == item.id);
    if (idx == -1) return;
    _items[idx] = item;
    notifyListeners();
    await _save();
  }

  Future<void> delete(String id) async {
    _items.removeWhere((i) => i.id == id);
    notifyListeners();
    await _save();
  }
}
