import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'menu_data.dart';

/// Una línea de la orden (producto + opción elegida + cantidad + nota).
class CartLine {
  final MenuItem item;
  final String? choice;
  int qty;
  String note;

  CartLine(this.item, this.choice, {this.qty = 1, this.note = ''});

  int get total => item.price * qty;

  String get title => choice == null ? item.name : '${item.name} ($choice)';
}

/// La orden que se está tomando en este momento.
class Order extends ChangeNotifier {
  final List<CartLine> lines = [];
  String mesa = '';
  bool paraLlevar = false;
  bool conCuenta = false;

  int get total => lines.fold<int>(0, (sum, l) => sum + l.total);
  int get count => lines.fold<int>(0, (sum, l) => sum + l.qty);
  bool get isEmpty => lines.isEmpty;

  void add(MenuItem item, String? choice) {
    for (final l in lines) {
      if (l.item.name == item.name &&
          l.item.price == item.price &&
          l.choice == choice &&
          l.note.isEmpty) {
        l.qty++;
        notifyListeners();
        return;
      }
    }
    lines.add(CartLine(item, choice));
    notifyListeners();
  }

  void increase(CartLine l) {
    l.qty++;
    notifyListeners();
  }

  void decrease(CartLine l) {
    l.qty--;
    if (l.qty <= 0) lines.remove(l);
    notifyListeners();
  }

  void remove(CartLine l) {
    lines.remove(l);
    notifyListeners();
  }

  void setNote(CartLine l, String note) {
    l.note = note.trim();
    notifyListeners();
  }

  void setParaLlevar(bool v) {
    paraLlevar = v;
    notifyListeners();
  }

  void setConCuenta(bool v) {
    conCuenta = v;
    notifyListeners();
  }

  void clear() {
    lines.clear();
    mesa = '';
    paraLlevar = false;
    notifyListeners();
  }
}

/// Configuración guardada en cada celular.
class Settings {
  String ip;
  int port;

  /// Columnas del ticket: 42 para papel de 80 mm, 32 para papel de 58 mm.
  int cols;
  String mesero;

  Settings({this.ip = '', this.port = 9100, this.cols = 42, this.mesero = ''});

  static Future<Settings> load() async {
    final p = await SharedPreferences.getInstance();
    return Settings(
      ip: p.getString('ip') ?? '',
      port: p.getInt('port') ?? 9100,
      cols: p.getInt('cols') ?? 42,
      mesero: p.getString('mesero') ?? '',
    );
  }

  Future<void> save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('ip', ip);
    await p.setInt('port', port);
    await p.setInt('cols', cols);
    await p.setString('mesero', mesero);
  }

  /// Folio que se reinicia cada día (por celular).
  static Future<int> nextFolio() async {
    final p = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    var n = p.getString('folioDate') == today ? (p.getInt('folio') ?? 0) : 0;
    n++;
    await p.setString('folioDate', today);
    await p.setInt('folio', n);
    return n;
  }

  /// Folio con la inicial del mesero para que no se repita entre celulares.
  String folioLabel(int n) {
    final m = mesero.trim();
    if (m.isEmpty) return '$n';
    return '${m[0].toUpperCase()}-$n';
  }
}
