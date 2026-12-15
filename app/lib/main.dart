import 'package:flutter/material.dart';

void main() {
  runApp(const InventoryIPV());
}

class InventoryIPV extends StatelessWidget {
  const InventoryIPV({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventory IPV',
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: Colors.deepPurple,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;
  List<Map<String, dynamic>> _products = [];
  bool _loading = false;

  void _addProduct({
    required String name,
    required int quantity,
    required double price,
    required double cost,
    required int sales,
    required double loss,
  }) {
    setState(() {
      _products.add({
        'name': name,
        'quantity': quantity,
        'price': price,
        'cost': cost,
        'sales': sales,
        'loss': loss,
      });
      _counter++;
    });
  }

  void _countEntries() {
    final count = _products.length;
    ScaffoldMessenger().showSnackBar(
      SnackBar(content: Text('Total products entered: $count')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        body: Center(child: CircularProgressIndicator()),
        appBar: AppBar(title: Text('Loading...')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text('Inventory IPV'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('You have pushed the button this many times: $_counter'),
            SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _products.length,
                itemBuilder: (context, index) {
                  final product = _products[index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 8.0),
                    padding: EdgeInsets.all(16.0),
                    child: ListTile(
                      leading: Icon(Icons.check),
                      title: Text(product['name']),
                      subtitle: Text(
                        'Qty: ${product["quantity"]}, '
                        'Price: \$${product["price"]:.2f}/unit, '
                        'Cost: \$${product["cost"]:.2f}/unit, '
                        'Sales: ${product["sales"]}, '
                        'Loss: \$${product["loss"]:.2f}',
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Add Product'),
            ),
          ],
        ),
      ),
    );
  }
}
