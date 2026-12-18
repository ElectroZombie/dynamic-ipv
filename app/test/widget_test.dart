import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/main.dart';
import 'package:app/models/product_entry.dart';

void main() {
  test('stock is entries minus sales and losses', () {
    const product = ProductEntry(
      name: 'Arroz',
      price: 2.5,
      cost: 1.5,
      entries: 10,
      sales: 2,
      losses: 1,
    );

    expect(product.stock, 7);
  });

  testWidgets('IPV table shows its columns even when empty', (tester) async {
    await tester.pumpWidget(const InventoryIPV());

    expect(find.text('Producto'), findsOneWidget);
    expect(find.text('Precio'), findsOneWidget);
    expect(find.text('Costo'), findsOneWidget);
    expect(find.text('Entradas'), findsOneWidget);
    expect(find.text('Ventas'), findsOneWidget);
    expect(find.text('Bajas'), findsOneWidget);
    expect(find.text('Existencia'), findsOneWidget);
    expect(find.textContaining('cantidad de botones'), findsNothing);
  });

  testWidgets('Settings tab explains money and product settings', (
    tester,
  ) async {
    await tester.pumpWidget(const InventoryIPV());

    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();

    expect(find.text('Ajustes de dinero y productos'), findsOneWidget);
    expect(find.text('Dinero'), findsOneWidget);
    expect(find.text('Productos'), findsOneWidget);
    expect(find.text('Moneda'), findsOneWidget);
  });

  testWidgets('adds a product and shows it in the table', (tester) async {
    await tester.pumpWidget(const InventoryIPV());

    await tester.tap(find.text('Añadir producto'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Nombre del producto'),
      'Arroz',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Precio unitario'),
      '2.50',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Costo unitario'),
      '1.50',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Entradas'), '10');
    await tester.enterText(find.widgetWithText(TextField, 'Ventas'), '2');
    await tester.enterText(find.widgetWithText(TextField, 'Bajas'), '1');

    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Arroz'), findsOneWidget);
    expect(find.text('€ 2.50'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
  });
}
