import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'menu_data.dart';

/// El menú que usa la app. Se guarda en el celular y se puede editar.
final MenuStore menuStore = MenuStore();

class MenuStore extends ChangeNotifier {
  static const _menuKey = 'menu_json';
  static const _pinKey = 'menu_pin';

  List<MenuCategory> categories = _copyDefault();

  static List<MenuCategory> _copyDefault() => [
        for (final c in defaultMenu)
          MenuCategory(c.name, List<MenuItem>.of(c.items)),
      ];

  static List<MenuCategory> _decode(String s) {
    final j = jsonDecode(s) as Map<String, dynamic>;
    final cats = <MenuCategory>[];
    for (final c in (j['categories'] as List)) {
      final m = c as Map<String, dynamic>;
      cats.add(MenuCategory(m['name'] as String, [
        for (final i in (m['items'] as List))
          MenuItem.fromJson(i as Map<String, dynamic>),
      ]));
    }
    if (cats.isEmpty) throw const FormatException('menu vacio');
    return cats;
  }

  /// Carga el menú guardado (si no hay, usa el original).
  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(_menuKey);
    if (s != null) {
      try {
        categories = _decode(s);
      } catch (_) {
        categories = _copyDefault();
      }
    }
  }

  String exportJson() => jsonEncode({
        'v': 1,
        'categories': [
          for (final c in categories)
            {
              'name': c.name,
              'items': [for (final i in c.items) i.toJson()],
            },
        ],
      });

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_menuKey, exportJson());
    notifyListeners();
  }

  /// Reemplaza el menú con el texto copiado de otro celular.
  Future<bool> importJson(String s) async {
    try {
      categories = _decode(s.trim());
    } catch (_) {
      return false;
    }
    await _save();
    return true;
  }

  Future<void> resetToDefault() async {
    categories = _copyDefault();
    final p = await SharedPreferences.getInstance();
    await p.remove(_menuKey);
    notifyListeners();
  }

  Future<void> addItem(int cat, MenuItem item) async {
    categories[cat].items.add(item);
    await _save();
  }

  Future<void> updateItem(int cat, int index, MenuItem item) async {
    categories[cat].items[index] = item;
    await _save();
  }

  Future<void> deleteItem(int cat, int index) async {
    categories[cat].items.removeAt(index);
    await _save();
  }

  Future<void> addCategory(String name) async {
    categories.add(MenuCategory(name, <MenuItem>[]));
    await _save();
  }

  Future<void> renameCategory(int cat, String name) async {
    categories[cat] = MenuCategory(name, categories[cat].items);
    await _save();
  }

  Future<void> deleteCategory(int cat) async {
    if (categories.length <= 1) return;
    categories.removeAt(cat);
    await _save();
  }

  Future<String> getPin() async {
    final p = await SharedPreferences.getInstance();
    return p.getString(_pinKey) ?? '1234';
  }

  Future<void> setPin(String pin) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_pinKey, pin);
  }
}
