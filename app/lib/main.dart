import 'package:flutter/material.dart';

import 'data/app_database.dart';
import 'data/repositories/inventory_repository.dart';
import 'ui/inventory_home_page.dart';
import 'view_models/inventory_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = await AppDatabase.open();
  final repository = InventoryRepository(database);
  final viewModel = InventoryViewModel(repository);
  await viewModel.load();

  runApp(InventoryApp(viewModel: viewModel));
}
