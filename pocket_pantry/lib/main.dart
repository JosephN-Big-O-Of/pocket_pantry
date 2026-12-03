import 'package:flutter/material.dart';
import 'pantry_store.dart';
import 'screens/list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = PantryStore();
  await store.load(); // read saved items before showing the UI
  runApp(PocketPantryApp(store: store));
}

class PocketPantryApp extends StatelessWidget {
  final PantryStore store;
  const PocketPantryApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketPantry',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: ListScreen(store: store),
    );
  }
}
