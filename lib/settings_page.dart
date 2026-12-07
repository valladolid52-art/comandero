import 'package:flutter/material.dart';

import 'menu_editor_page.dart';
import 'menu_store.dart';
import 'models.dart';
import 'printer.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _mesero = TextEditingController();
  final _ip = TextEditingController();
  final _port = TextEditingController(text: '9100');
  int _cols = 42;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await Settings.load();
    if (!mounted) return;
    setState(() {
      _mesero.text = s.mesero;
      _ip.text = s.ip;
      _port.text = '${s.port}';
      _cols = s.cols;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _mesero.dispose();
    _ip.dispose();
    _port.dispose();
    super.dispose();
  }

  Settings _current() => Settings(
        ip: _ip.text.trim(),
        port: int.tryParse(_port.text.trim()) ?? 9100,
        cols: _cols,
        mesero: _mesero.text.trim(),
      );

  Future<void> _save() async {
    await _current().save();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Guardado')));
  }

  Future<void> _openMenuEditor() async {
    final pin = await menuStore.getPin();
    if (!mounted) return;
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('PIN para editar el menú'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'PIN (al inicio es 1234)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim() == pin),
            child: const Text('Entrar'),
          ),
        ],
      ),
    );
    if (!mounted || ok == null) return;
    if (ok) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MenuEditorPage()),
      );
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('PIN incorrecto')));
    }
  }

  Future<void> _test() async {
    final s = _current();
    await s.save();
    if (!mounted) return;
    if (s.ip.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe primero la IP de la impresora')),
      );
      return;
    }
    try {
      await TicketPrinter.send(s.ip, s.port, TicketBuilder.test(s));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Prueba enviada')),
      );
    } catch (e) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('No se pudo conectar'),
          content: Text(
              'Revisa que la impresora esté encendida, en la misma red WiFi '
              'que este celular y que la IP sea correcta.\n\n($e)'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cerrar'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _mesero,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del mesero (de este celular)',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _ip,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'IP de la impresora',
                    hintText: 'Ejemplo: 192.168.1.100',
                    prefixIcon: Icon(Icons.print),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _port,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Puerto (normalmente 9100)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Ancho del papel'),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 42, label: Text('80 mm')),
                    ButtonSegment(value: 32, label: Text('58 mm')),
                  ],
                  selected: {_cols},
                  onSelectionChanged: (v) => setState(() => _cols = v.first),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: _test,
                  icon: const Icon(Icons.print_outlined),
                  label: const Text('Imprimir prueba'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                  onPressed: _openMenuEditor,
                  icon: const Icon(Icons.restaurant_menu),
                  label: const Text('Editar menú y precios'),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Para saber la IP de la impresora: apágala, mantén '
                  'presionado el botón FEED y enciéndela sin soltarlo. '
                  'Imprime una hoja de autoprueba con su IP. El celular debe '
                  'estar en el mismo WiFi que la impresora.',
                  style: TextStyle(color: Colors.black54),
                ),
              ],
            ),
    );
  }
}
