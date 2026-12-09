import 'dart:io';

import 'models.dart';

/// Convierte acentos y ñ a ASCII para que cualquier impresora los imprima bien.
String toAscii(String s) {
  const from = 'áéíóúüñÁÉÍÓÚÜÑ¿¡';
  const to = 'aeiouunAEIOUUN?!';
  final sb = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    final i = from.indexOf(c);
    if (i >= 0) {
      sb.write(to[i]);
    } else if (r < 128) {
      sb.write(c);
    } else {
      sb.write('?');
    }
  }
  return sb.toString();
}

/// Constructor mínimo de comandos ESC/POS.
class EscPos {
  final List<int> bytes = [];

  EscPos() {
    bytes.addAll([0x1B, 0x40]); // inicializar
  }

  /// 0 = izquierda, 1 = centro, 2 = derecha
  void align(int a) => bytes.addAll([0x1B, 0x61, a]);

  void bold(bool on) => bytes.addAll([0x1B, 0x45, on ? 1 : 0]);

  /// Tamaño del texto: ancho 1-8, alto 1-8.
  void size(int w, int h) => bytes.addAll([0x1D, 0x21, ((w - 1) << 4) | (h - 1)]);

  void line([String s = '']) {
    bytes.addAll(toAscii(s).codeUnits);
    bytes.add(0x0A);
  }

  void feed(int n) => bytes.addAll([0x1B, 0x64, n]);

  void cut() => bytes.addAll([0x1D, 0x56, 0x42, 0x00]);
}

/// Manda los bytes a la impresora por WiFi/LAN (puerto 9100).
class TicketPrinter {
  static Future<void> send(String host, int port, List<int> data) async {
    final socket =
        await Socket.connect(host, port, timeout: const Duration(seconds: 5));
    try {
      socket.add(data);
      await socket.flush();
      await Future<void>.delayed(const Duration(milliseconds: 400));
    } finally {
      await socket.close();
      socket.destroy();
    }
  }
}

String _two(int n) => n.toString().padLeft(2, '0');

String _fecha() {
  final n = DateTime.now();
  return '${_two(n.day)}/${_two(n.month)}/${n.year} ${_two(n.hour)}:${_two(n.minute)}';
}

String _twoCols(String left, String right, int w) {
  final l = toAscii(left);
  final r = toAscii(right);
  var space = w - l.length - r.length;
  if (space < 1) {
    final maxLeft = w - r.length - 1;
    final cut = maxLeft > 0 ? l.substring(0, maxLeft) : '';
    return '$cut $r';
  }
  return l + ' ' * space + r;
}

List<String> _wrap(String text, int width, {String indent = ''}) {
  final words = toAscii(text).split(' ');
  final out = <String>[];
  var cur = '';
  for (final w in words) {
    if (cur.isEmpty) {
      cur = w;
    } else if (cur.length + 1 + w.length <= width) {
      cur = '$cur $w';
    } else {
      out.add(cur);
      cur = indent + w;
    }
  }
  if (cur.isNotEmpty) out.add(cur);
  return out;
}

class TicketBuilder {
  /// Comanda para cocina (sin precios) o cuenta para el cliente (con precios).
  static List<int> ticket(
    Order order,
    String folio,
    Settings s, {
    required bool conPrecios,
  }) {
    final w = s.cols;
    final sep = '-' * w;
    final p = EscPos();

    p.align(1);
    p.bold(true);
    p.size(2, 2);
    p.line('MASTER TACO');
    p.size(1, 1);
    p.line(conPrecios ? 'CUENTA' : 'COMANDA');
    p.bold(false);
    p.align(0);
    p.line();
    p.line(_twoCols('Folio: $folio', _fecha(), w));
    p.bold(true);
    p.size(1, 2);
    p.line('Mesa: ${order.mesa.isEmpty ? '-' : order.mesa}');
    p.size(1, 1);
    p.bold(false);
    if (s.mesero.trim().isNotEmpty) p.line('Mesero: ${s.mesero.trim()}');
    if (order.paraLlevar) {
      p.align(1);
      p.bold(true);
      p.size(1, 2);
      p.line('*** PARA LLEVAR ***');
      p.size(1, 1);
      p.bold(false);
      p.align(0);
    }
    p.line(sep);

    for (final l in order.lines) {
      if (conPrecios) {
        final right = '\$${l.total}';
        final left = '${l.qty} x ${l.title}';
        final wrapped = _wrap(left, w - right.length - 1, indent: '    ');
        for (var i = 0; i < wrapped.length; i++) {
          p.line(i == wrapped.length - 1
              ? _twoCols(wrapped[i], right, w)
              : wrapped[i]);
        }
      } else {
        p.bold(true);
        p.size(1, 2);
        for (final t in _wrap('${l.qty} x ${l.title}', w, indent: '    ')) {
          p.line(t);
        }
        p.size(1, 1);
        p.bold(false);
      }
      if (l.note.isNotEmpty) {
        p.bold(true);
        if (!conPrecios) p.size(1, 2);
        for (final t in _wrap('   >> ${l.note}', w, indent: '      ')) {
          p.line(t);
        }
        p.size(1, 1);
        p.bold(false);
      }
    }

    p.line(sep);
    if (conPrecios) {
      p.bold(true);
      p.size(1, 2);
      p.line(_twoCols('TOTAL', '\$${order.total}', w));
      p.size(1, 1);
      p.bold(false);
      p.line();
      p.align(1);
      p.line('Gracias por su visita');
    } else {
      p.align(1);
      p.line('${order.count} productos');
    }
    p.feed(4);
    p.cut();
    return p.bytes;
  }

  /// Ticket de prueba para revisar la conexión con la impresora.
  static List<int> test(Settings s) {
    final p = EscPos();
    p.align(1);
    p.bold(true);
    p.size(2, 2);
    p.line('MASTER TACO');
    p.size(1, 1);
    p.line('Prueba de impresion');
    p.bold(false);
    p.line();
    p.line('Impresora: ${s.ip}:${s.port}');
    p.line('Acentos: a e i o u n');
    p.line('1234567890' * 4);
    p.align(0);
    p.line('-' * s.cols);
    p.line(_twoCols('Si ves esto completo,', 'todo OK', s.cols));
    p.feed(4);
    p.cut();
    return p.bytes;
  }
}
