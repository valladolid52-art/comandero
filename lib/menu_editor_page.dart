import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'menu_data.dart';
import 'menu_store.dart';

class _ItemResult {
  final MenuItem? item;
  final bool delete;

  const _ItemResult.save(MenuItem i)
      : item = i,
        delete = false;

  const _ItemResult.delete()
      : item = null,
        delete = true;
}

class MenuEditorPage extends StatelessWidget {
  const MenuEditorPage({super.key});

  void _snack(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<bool> _confirm(BuildContext context, String title, String body) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
    return r == true;
  }

  Future<String?> _askText(
    BuildContext context,
    String title,
    String initial, {
    String? hint,
    bool numbers = false,
  }) {
    final ctrl = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: numbers ? TextInputType.number : TextInputType.text,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _editItem(BuildContext context, int cat, {int? index}) async {
    final existing =
        index == null ? null : menuStore.categories[cat].items[index];
    final name = TextEditingController(text: existing?.name ?? '');
    final price =
        TextEditingController(text: existing == null ? '' : '${existing.price}');
    final desc = TextEditingController(text: existing?.desc ?? '');
    final choices =
        TextEditingController(text: existing?.choices.join(', ') ?? '');

    final result = await showDialog<_ItemResult>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Nuevo producto' : 'Editar producto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: price,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Precio',
                  prefixText: '\$ ',
                  helperText: 'Solo pesos enteros',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: desc,
                decoration: const InputDecoration(
                  labelText: 'Descripción (opcional)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: choices,
                decoration: const InputDecoration(
                  labelText: 'Opciones (opcional)',
                  hintText: 'Asada, Alambre, Texano',
                  helperText:
                      'Separadas por coma. La app preguntará cuál elegir.',
                  helperMaxLines: 2,
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          if (existing != null)
            TextButton(
              onPressed: () => Navigator.pop(ctx, const _ItemResult.delete()),
              child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final n = name.text.trim();
              final pr = int.tryParse(price.text.trim());
              if (n.isEmpty || pr == null) return;
              final d = desc.text.trim();
              Navigator.pop(
                ctx,
                _ItemResult.save(
                  MenuItem(
                    n,
                    pr,
                    desc: d.isEmpty ? null : d,
                    choices: [
                      for (final c in choices.text.split(','))
                        if (c.trim().isNotEmpty) c.trim(),
                    ],
                  ),
                ),
              );
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (result == null) return;
    if (result.delete) {
      await menuStore.deleteItem(cat, index!);
    } else if (index == null) {
      await menuStore.addItem(cat, result.item!);
    } else {
      await menuStore.updateItem(cat, index, result.item!);
    }
  }

  Future<void> _menuAction(BuildContext context, String action) async {
    switch (action) {
      case 'share':
        await Clipboard.setData(ClipboardData(text: menuStore.exportJson()));
        if (!context.mounted) return;
        _snack(context,
            'Menú copiado. Pégalo en un mensaje de WhatsApp para pasarlo a los otros celulares.');
        break;
      case 'import':
        final okImport = await _confirm(
          context,
          'Importar menú',
          'Esto reemplaza el menú de este celular con el menú que tengas copiado. ¿Continuar?',
        );
        if (!okImport || !context.mounted) return;
        final data = await Clipboard.getData(Clipboard.kTextPlain);
        final text = data?.text;
        final done = text != null && await menuStore.importJson(text);
        if (!context.mounted) return;
        _snack(
          context,
          done
              ? 'Menú importado'
              : 'No se pudo importar. Copia primero el texto del menú completo.',
        );
        break;
      case 'reset':
        final okReset = await _confirm(
          context,
          'Restaurar menú original',
          'Se borran todos tus cambios de productos y precios en este celular. ¿Continuar?',
        );
        if (!okReset) return;
        await menuStore.resetToDefault();
        break;
      case 'pin':
        final pin = await _askText(context, 'Nuevo PIN (4 a 8 números)', '',
            numbers: true);
        if (pin == null || !context.mounted) return;
        if (pin.length < 4 || pin.length > 8 || int.tryParse(pin) == null) {
          _snack(context, 'El PIN debe tener de 4 a 8 números');
          return;
        }
        await menuStore.setPin(pin);
        if (!context.mounted) return;
        _snack(context, 'PIN cambiado');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar menú'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) => _menuAction(context, v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'share', child: Text('Copiar menú para compartir')),
              PopupMenuItem(value: 'import', child: Text('Importar menú copiado')),
              PopupMenuItem(value: 'pin', child: Text('Cambiar PIN')),
              PopupMenuItem(value: 'reset', child: Text('Restaurar menú original')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final n = await _askText(context, 'Nueva categoría', '',
              hint: 'Ejemplo: Postres');
          if (n != null && n.isNotEmpty) await menuStore.addCategory(n);
        },
        icon: const Icon(Icons.add),
        label: const Text('Categoría'),
      ),
      body: ListenableBuilder(
        listenable: menuStore,
        builder: (context, _) {
          final cats = menuStore.categories;
          return ListView(
            padding: const EdgeInsets.only(bottom: 90),
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Toca una categoría para ver sus productos. Toca un producto '
                  'para cambiar su nombre o precio.',
                ),
              ),
              for (var c = 0; c < cats.length; c++)
                ExpansionTile(
                  key: PageStorageKey<String>('cat-${cats[c].name}'),
                  title: Text(
                    cats[c].name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${cats[c].items.length} productos'),
                  children: [
                    for (var i = 0; i < cats[c].items.length; i++)
                      ListTile(
                        title: Text(cats[c].items[i].name),
                        subtitle: cats[c].items[i].choices.isEmpty
                            ? null
                            : Text(
                                'Opciones: ${cats[c].items[i].choices.join(', ')}'),
                        trailing: Text(
                          '\$${cats[c].items[i].price}',
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                        onTap: () => _editItem(context, c, index: i),
                      ),
                    ListTile(
                      leading: const Icon(Icons.add_circle_outline),
                      title: const Text('Agregar producto'),
                      onTap: () => _editItem(context, c),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () async {
                            final n = await _askText(
                                context, 'Renombrar categoría', cats[c].name);
                            if (n != null && n.isNotEmpty) {
                              await menuStore.renameCategory(c, n);
                            }
                          },
                          child: const Text('Renombrar categoría'),
                        ),
                        TextButton(
                          onPressed: () async {
                            if (cats.length <= 1) {
                              _snack(context,
                                  'Debe quedar al menos una categoría');
                              return;
                            }
                            final ok = await _confirm(
                              context,
                              'Eliminar categoría',
                              'Se elimina "${cats[c].name}" con todos sus productos. ¿Continuar?',
                            );
                            if (ok) await menuStore.deleteCategory(c);
                          },
                          child: const Text('Eliminar',
                              style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}
