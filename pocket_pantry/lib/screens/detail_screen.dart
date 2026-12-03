import 'package:flutter/material.dart';
import '../pantry_store.dart';
import '../rules.dart';
import '../ui_helpers.dart';
import 'form_screen.dart';

class DetailScreen extends StatelessWidget {
  final PantryStore store;
  final String itemId;
  const DetailScreen({super.key, required this.store, required this.itemId});

  Future<void> _confirmDelete(BuildContext context, String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete $name?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await store.delete(id); // only "Delete" removes the item
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final item = store.byId(itemId);
        if (item == null) return const Scaffold(); // just deleted
        final days = daysLeft(item.expiry, DateTime.now());
        final status = statusForDays(days);
        Widget row(String label, Widget value) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    child: Text(label,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  Expanded(child: value),
                ],
              ),
            );
        return Scaffold(
          appBar: AppBar(title: const Text('Details')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                row('Name', Text(item.name)),
                row(
                  'Status',
                  Text(statusLabel(status),
                      style: TextStyle(
                          color: statusColor(status),
                          fontWeight: FontWeight.bold)),
                ),
                row('Days', Text(daysText(days))),
                row('Expiry date', Text(formatDate(item.expiry))),
                row('Price', Text(formatPrice(item.price))),
                row('Barcode',
                    Text(item.barcode.isEmpty ? '—' : item.barcode)),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FormScreen(store: store, item: item),
                          ),
                        ),
                        child: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            _confirmDelete(context, item.id, item.name),
                        child: const Text('Delete'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
