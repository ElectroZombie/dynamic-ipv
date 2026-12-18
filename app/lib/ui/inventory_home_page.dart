import 'package:flutter/material.dart';

import '../../view_models/inventory_view_model.dart';
import 'tabs/ipv_tab.dart';
import 'tabs/settings_tab.dart';
import 'themes/app_themes.dart';

class InventoryHomePage extends StatefulWidget {
  const InventoryHomePage({super.key, required this.viewModel});

  final InventoryViewModel viewModel;

  @override
  State<InventoryHomePage> createState() => _InventoryHomePageState();
}

class _InventoryHomePageState extends State<InventoryHomePage> {
  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('IPV de tienda'),
          actions: [
            IconButton(
              tooltip: 'Modo nocturno / diurno',
              icon: Icon(
                vm.materialThemeMode == ThemeMode.dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
              onPressed: () => vm.setThemeMode(
                vm.materialThemeMode == ThemeMode.dark
                    ? AppThemeMode.light
                    : AppThemeMode.dark,
              ),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.inventory_2_outlined), text: 'IPV'),
              Tab(icon: Icon(Icons.tune), text: 'Ajustes'),
            ],
          ),
        ),
        body: ListenableBuilder(
          listenable: vm,
          builder: (context, _) {
            if (vm.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (vm.error != null) {
              return _ErrorView(message: vm.error!, onRetry: vm.load);
            }
            return TabBarView(
              children: [
                IpvTab(viewModel: vm),
                SettingsTab(viewModel: vm),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Convenience wrapper so the app can be themed from the view model.
class InventoryApp extends StatelessWidget {
  const InventoryApp({super.key, required this.viewModel});

  final InventoryViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return MaterialApp(
          title: 'IPV de tienda',
          debugShowCheckedModeBanner: false,
          theme: AppThemes.light(),
          darkTheme: AppThemes.dark(),
          themeMode: viewModel.materialThemeMode,
          home: InventoryHomePage(viewModel: viewModel),
        );
      },
    );
  }
}
