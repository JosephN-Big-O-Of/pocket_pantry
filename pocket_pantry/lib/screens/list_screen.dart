import 'package:flutter/material.dart';
import '../pantry_store.dart';
import '../rules.dart';
import '../ui_helpers.dart';
import 'detail_screen.dart';
import 'form_screen.dart';

class ListScreen extends StatelessWidget {
  final PantryStore store;
  const ListScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final today = DateTime.now();
        final items = sortedByExpiry(store.items, today);
        return Scaffold(
          appBar: AppBar(title: Text('PocketPantry (${items.length})')),
          body: items.isEmpty
              ? const Center(child: Text('Your pantry is empty'))
              : ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final item = items[i];
                    final days = daysLeft(item.expiry, today);
                    final status = statusForDays(days);
                    return ListTile(
                      title: Text(item.name),
                      subtitle:
                          Text('${daysText(days)} · ${formatPrice(item.price)}'),
                      trailing: Text(
                        statusLabel(status),
                        style: TextStyle(
                          color: statusColor(status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              DetailScreen(store: store, itemId: item.id),
                        ),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => FormScreen(store: store)),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Add item'),
          ),
        );
      },
    );
  }
}
