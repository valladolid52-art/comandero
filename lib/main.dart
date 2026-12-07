import 'package:flutter/material.dart';

import 'menu_data.dart';
import 'menu_store.dart';
import 'models.dart';
import 'order_page.dart';
import 'settings_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await menuStore.load();
  runApp(const MasterTacoApp());
}

class MasterTacoApp extends StatelessWidget {
  const MasterTacoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Master Taco',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB71C1C)),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Order order = Order();

  Future<void> _tapItem(MenuItem item) async {
    String? choice;
    if (item.choices.isNotEmpty) {
      choice = await showDialog<String>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text(item.name),
          children: [
            for (final c in item.choices)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, c),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(c, style: const TextStyle(fontSize: 18)),
                ),
              ),
          ],
        ),
      );
      if (choice == null) return;
    }
    order.add(item, choice);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: menuStore,
      builder: (context, _) {
        final cats = menuStore.categories;
        return DefaultTabController(
          key: ValueKey(cats.map((c) => c.name).join('|')),
          length: cats.length,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              title: Image.asset('assets/logo.png', height: 40),
              actions: [
                IconButton(
                  tooltip: 'Configuración',
                  icon: const Icon(Icons.settings),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsPage()),
                  ),
                ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabs: [for (final c in cats) Tab(text: c.name)],
              ),
            ),
            body: TabBarView(
              children: [
                for (final cat in cats)
                  cat.items.isEmpty
                      ? const Center(child: Text('Sin productos'))
                      : ListView.separated(
                          itemCount: cat.items.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, i) {
                            final item = cat.items[i];
                            return ListTile(
                              title: Text(
                                item.name,
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w600),
                              ),
                              subtitle:
                                  item.desc == null ? null : Text(item.desc!),
                              trailing: Text(
                                '\$${item.price}',
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              onTap: () => _tapItem(item),
                            );
                          },
                        ),
              ],
            ),
            bottomNavigationBar: ListenableBuilder(
              listenable: order,
              builder: (context, _) {
                if (order.isEmpty) return const SizedBox.shrink();
                return SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderPage(order: order),
                        ),
                      ),
                      icon: const Icon(Icons.receipt_long),
                      label: Text(
                        'Ver orden (${order.count})  ·  \$${order.total}',
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
