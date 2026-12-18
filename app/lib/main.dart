import 'package:flutter/material.dart';

import 'ui/inventory_home_page.dart';

void main() {
  runApp(const InventoryIPV());
}

class InventoryIPV extends StatelessWidget {
  const InventoryIPV({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IPV de tienda',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const InventoryHomePage(),
    );
  }
}
