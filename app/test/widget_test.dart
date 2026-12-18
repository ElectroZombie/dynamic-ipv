import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/data/app_database.dart';
import 'package:app/data/repositories/inventory_repository.dart';
import 'package:app/models/product_entry.dart';
import 'package:app/ui/inventory_home_page.dart';
import 'package:app/ui/widgets/numeric_field.dart';
import 'package:app/view_models/inventory_view_model.dart';

void main() {
  late AppDatabase database;
  late InventoryViewModel viewModel;

  setUp(() async {
    // The database is created outside the widget-test fake async zone.
    database = await AppDatabase.openForTest();
    viewModel = InventoryViewModel(InventoryRepository(database));
    await viewModel.load();
  });

  tearDown(() async {
    await database.close();
  });

  group('numeric fields', () {
    test('reject letters and accept valid numbers', () {
      expect(
        validateNumeric('12abc', label: 'Precio'),
        'Precio debe ser un número',
      );
      expect(validateNumeric('12.50', label: 'Precio'), isNull);
      expect(validateNumeric('12,50', label: 'Precio'), isNull);
      expect(
        validateNumeric('-3', label: 'Precio'),
        'Precio no puede ser negativo',
      );
      expect(
        validateNumeric('1.234', label: 'Precio'),
        'Precio admite como máximo 2 decimales',
      );
      expect(validateNumeric('10', label: 'Unidades', decimals: false), isNull);
      expect(
        validateNumeric('1.5', label: 'Unidades', decimals: false),
        'Unidades debe ser un número entero',
      );
    });

    test('parse helpers normalise the separator', () {
      expect(parseNumeric('12,50'), 12.5);
      expect(parseNumeric('12.50'), 12.5);
      expect(parseNumeric('abc'), 0);
      expect(parseNumericInt('7'), 7);
    });
  });

  group('persistence', () {
    test('products survive a new view model over the same database', () async {
      await viewModel.addProduct(
        const ProductEntry(
          name: 'Arroz',
          price: 2.5,
          cost: 1.5,
          entries: 10,
          sales: 0,
          losses: 0,
        ),
      );

      final reloaded = InventoryViewModel(InventoryRepository(database));
      await reloaded.load();

      expect(reloaded.products, hasLength(1));
      expect(reloaded.products.first.name, 'Arroz');
      expect(reloaded.products.first.price, 2.5);
      expect(reloaded.products.first.entries, 10);
    });

    test(
      'write-off takes the unit cost from the IPV row and reduces stock',
      () async {
        await viewModel.addProduct(
          const ProductEntry(
            name: 'Arroz',
            price: 2.5,
            cost: 1.5,
            entries: 10,
            sales: 0,
            losses: 0,
          ),
        );

        final product = viewModel.products.first;
        await viewModel.addWriteOff(
          product: product,
          units: 2,
          reason: 'Producto roto',
        );

        expect(viewModel.writeOffs, hasLength(1));
        expect(viewModel.writeOffs.first.unitCost, 1.5);
        expect(viewModel.writeOffs.first.total, 3.0);
        expect(viewModel.products.first.losses, 2);
        expect(viewModel.products.first.stock, 8);
      },
    );

    test('deleting a write-off gives the units back', () async {
      await viewModel.addProduct(
        const ProductEntry(
          name: 'Arroz',
          price: 2.5,
          cost: 1.5,
          entries: 10,
          sales: 0,
          losses: 0,
        ),
      );

      final product = viewModel.products.first;
      await viewModel.addWriteOff(
        product: product,
        units: 2,
        reason: 'Producto roto',
      );
      await viewModel.deleteWriteOff(viewModel.writeOffs.first);

      expect(viewModel.writeOffs, isEmpty);
      expect(viewModel.products.first.losses, 0);
      expect(viewModel.products.first.stock, 10);
    });

    test('expenses require an explanation and are stored', () async {
      await viewModel.addExpense(description: '   ', amount: 10);
      expect(viewModel.expenses, isEmpty);

      await viewModel.addExpense(description: 'Transporte', amount: 12.5);
      expect(viewModel.expenses, hasLength(1));
      expect(viewModel.totalExpenses, 12.5);
    });

    test('theme mode is persisted', () async {
      await viewModel.setThemeMode(AppThemeMode.dark);

      final reloaded = InventoryViewModel(InventoryRepository(database));
      await reloaded.load();
      expect(reloaded.themeMode, AppThemeMode.dark);
      expect(reloaded.materialThemeMode, ThemeMode.dark);
    });
  });

  group('widget tests', () {
    testWidgets('shows the IPV table with its columns and both tabs', (
      tester,
    ) async {
      await tester.pumpWidget(InventoryApp(viewModel: viewModel));
      await tester.pumpAndSettle();

      expect(find.text('Producto'), findsOneWidget);
      expect(find.text('Precio'), findsOneWidget);
      expect(find.text('Costo'), findsOneWidget);
      expect(find.text('Entradas'), findsOneWidget);
      expect(find.text('Ventas'), findsOneWidget);
      expect(find.text('Bajas'), findsOneWidget);
      expect(find.text('Existencia'), findsOneWidget);
      expect(find.text('IPV'), findsOneWidget);
      expect(find.text('Ajustes'), findsOneWidget);
      expect(find.textContaining('cantidad de botones'), findsNothing);
    });

    testWidgets('settings tab shows both tables', (tester) async {
      await tester.pumpWidget(InventoryApp(viewModel: viewModel));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ajustes'));
      await tester.pumpAndSettle();

      expect(find.text('Gastos'), findsOneWidget);
      expect(find.text('Ajustes de productos'), findsOneWidget);
      expect(find.text('Añadir gasto'), findsOneWidget);
      expect(find.text('Añadir ajuste'), findsOneWidget);
    });

    testWidgets('adds a product through the form', (tester) async {
      await tester.pumpWidget(InventoryApp(viewModel: viewModel));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Añadir producto'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nombre del producto'),
        'Arroz',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Precio unitario'),
        '2.50',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Costo unitario'),
        '1.50',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Entradas'),
        '10',
      );

      await tester.runAsync(() async {
        await tester.tap(find.text('Guardar'));
      });
      await tester.pumpAndSettle();

      expect(find.text('Arroz'), findsOneWidget);
      expect(find.text('€ 2.50'), findsOneWidget);
      // "10" appears twice: Entradas and Existencia.
      expect(find.text('10'), findsNWidgets(2));
      expect(viewModel.products, hasLength(1));
    });

    testWidgets('numeric field blocks letters and validates the value', (
      tester,
    ) async {
      await tester.pumpWidget(InventoryApp(viewModel: viewModel));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Añadir producto'));
      await tester.pumpAndSettle();

      final priceField = find.widgetWithText(TextFormField, 'Precio unitario');

      // The input formatter does not let letters reach the field.
      await tester.enterText(priceField, 'abc');
      expect(tester.widget<TextFormField>(priceField).controller?.text, '');

      // A valid number is accepted.
      await tester.enterText(priceField, '2.50');
      expect(tester.widget<TextFormField>(priceField).controller?.text, '2.50');

      // The minus sign never reaches the field: only digits are allowed.
      await tester.enterText(priceField, '-5');
      final text = tester.widget<TextFormField>(priceField).controller?.text;
      expect(text?.contains('-'), isFalse);
      expect(text?.contains(RegExp(r'[^0-9.,]')), isFalse);
    });

    testWidgets('an empty required numeric field is reported', (tester) async {
      await tester.pumpWidget(InventoryApp(viewModel: viewModel));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Añadir producto'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(find.text('Escribe el nombre del producto'), findsOneWidget);
      expect(find.text('Escribe Precio unitario'), findsOneWidget);
    });

    testWidgets('registers an expense with its explanation', (tester) async {
      await tester.pumpWidget(InventoryApp(viewModel: viewModel));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ajustes'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Añadir gasto'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Importe del gasto'),
        '15.50',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Explicación del gasto'),
        'Transporte del día',
      );

      await tester.runAsync(() async {
        await tester.tap(find.text('Guardar'));
      });
      await tester.pumpAndSettle();

      expect(find.text('Transporte del día'), findsOneWidget);
      expect(find.text('€ 15.50'), findsOneWidget);
      expect(viewModel.expenses, hasLength(1));
    });

    testWidgets('a write-off copies the cost from the IPV row', (tester) async {
      await viewModel.addProduct(
        const ProductEntry(
          name: 'Arroz',
          price: 2.5,
          cost: 1.5,
          entries: 10,
          sales: 0,
          losses: 0,
        ),
      );

      await tester.pumpWidget(InventoryApp(viewModel: viewModel));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ajustes'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Añadir ajuste'));
      await tester.pumpAndSettle();

      // Open the product dropdown and pick the IPV product.
      await tester.tap(find.byType(DropdownButtonFormField<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Arroz — € 1.50/u').last);
      await tester.pumpAndSettle();

      expect(find.text('€ 1.50'), findsOneWidget);
      expect(find.text('Total ajustado: € 1.50'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Explicación de la baja'),
        'Producto roto',
      );

      await tester.runAsync(() async {
        await tester.tap(find.text('Guardar'));
      });
      await tester.pumpAndSettle();

      expect(viewModel.writeOffs, hasLength(1));
      expect(viewModel.writeOffs.first.unitCost, 1.5);
      expect(viewModel.products.first.losses, 1);
      expect(viewModel.products.first.stock, 9);
    });
  });
}
