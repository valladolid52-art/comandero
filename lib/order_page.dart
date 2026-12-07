import 'package:flutter/material.dart';

import 'models.dart';
import 'printer.dart';
import 'settings_page.dart';

class OrderPage extends StatefulWidget {
  final Order order;

  const OrderPage({super.key, required this.order});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  late final TextEditingController _mesa =
      TextEditingController(text: widget.order.mesa);
  bool _printing = false;

  Order get order => widget.order;

  @override
  void dispose() {
    _mesa.dispose();
    super.dispose();
  }

  Future<void> _editNote(CartLine l) async {
    const quick = [
      'Con todo',
      'Sin cebolla',
      'Sin tomate',
      'Sin chilaca',
      'Tortillas frías',
      'Tortillas calientes',
      'Sin cilantro',
      'Sin piña',
      'Sin queso',
      'Sin aguacate',
      'Poco picante',
    ];
    final ctrl = TextEditingController(text: l.note);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                children: [
                  for (final q in quick)
                    ActionChip(
                      label: Text(q),
                      onPressed: () {
                        final t = ctrl.text.trim();
                        ctrl.text = t.isEmpty ? q : '$t, $q';
                        ctrl.selection =
                            TextSelection.collapsed(offset: ctrl.text.length);
                      },
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                maxLines: 2,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nota para cocina',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (result != null) order.setNote(l, result);
  }

  Future<void> _showError(String title, String message) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _print() async {
    if (order.isEmpty || _printing) return;
    order.mesa = _mesa.text.trim();
    final s = await Settings.load();
    if (!mounted) return;

    if (s.ip.isEmpty) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Falta configurar la impresora'),
          content: const Text(
              'Escribe la IP de la impresora en Configuración antes de imprimir.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsPage()),
                );
              },
              child: const Text('Configurar'),
            ),
          ],
        ),
      );
      return;
    }

    setState(() => _printing = true);
    try {
      final n = await Settings.nextFolio();
      final folio = s.folioLabel(n);
      final data = <int>[
        ...TicketBuilder.ticket(order, folio, s, conPrecios: false),
        if (order.conCuenta)
          ...TicketBuilder.ticket(order, folio, s, conPrecios: true),
      ];
      await TicketPrinter.send(s.ip, s.port, data);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      order.clear();
      Navigator.pop(context);
      messenger.showSnackBar(
        SnackBar(content: Text('Comanda $folio enviada a cocina')),
      );
    } catch (e) {
      if (!mounted) return;
      await _showError(
        'No se pudo imprimir',
        'Revisa que la impresora esté encendida, conectada a la red y que '
            'la IP en Configuración sea la correcta.\n\n($e)',
      );
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orden')),
      body: ListenableBuilder(
        listenable: order,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              TextField(
                controller: _mesa,
                onChanged: (v) => order.mesa = v,
                decoration: const InputDecoration(
                  labelText: 'Mesa o nombre del cliente',
                  prefixIcon: Icon(Icons.table_restaurant),
                  border: OutlineInputBorder(),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Para llevar'),
                value: order.paraLlevar,
                onChanged: order.setParaLlevar,
              ),
              if (order.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('Sin productos')),
                ),
              for (final l in order.lines)
                Dismissible(
                  key: ObjectKey(l),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => order.remove(l),
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l.title,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600),
                                ),
                              ),
                              Text(
                                '\$${l.total}',
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          if (l.note.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text('» ${l.note}',
                                  style: const TextStyle(
                                      fontStyle: FontStyle.italic)),
                            ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => order.decrease(l),
                                icon: const Icon(Icons.remove_circle_outline),
                              ),
                              Text('${l.qty}',
                                  style: const TextStyle(fontSize: 18)),
                              IconButton(
                                onPressed: () => order.increase(l),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: () => _editNote(l),
                                icon: const Icon(Icons.edit_note),
                                label: Text(l.note.isEmpty ? 'Nota' : 'Editar'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: order,
        builder: (context, _) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text('Imprimir también la cuenta (con precios)'),
                    value: order.conCuenta,
                    onChanged: (v) => order.setConCuenta(v ?? false),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      Text('\$${order.total}',
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                    ),
                    onPressed: (order.isEmpty || _printing) ? null : _print,
                    icon: _printing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.print),
                    label: const Text('Imprimir comanda',
                        style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
