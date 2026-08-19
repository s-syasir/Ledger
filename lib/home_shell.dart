import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/app_settings.dart';
import 'data/item_repository.dart';
import 'data/selection.dart';
import 'features/inventory/add_item_screen.dart';
import 'features/inventory/inventory_screen.dart';
import 'features/last_synced_label.dart';
import 'features/settings/settings_screen.dart';
import 'models/item.dart';

Future<void> _confirmDeleteSelected(BuildContext context, WidgetRef ref, List<Item> selected) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Delete ${selected.length} items?'),
      content: const Text('This removes them from the note. This cannot be undone.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
      ],
    ),
  );
  if (confirmed != true) return;
  await ref.read(itemRepositoryProvider.notifier).deleteItems(selected);
  ref.read(selectedItemIdsProvider.notifier).state = {};
}

Future<void> _showMoveDialog(BuildContext context, WidgetRef ref, List<Item> selected) async {
  final roomController = TextEditingController();
  final areaController = TextEditingController();
  final containerController = TextEditingController();

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Move ${selected.length} items to...'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: roomController,
            decoration: const InputDecoration(labelText: 'Room', hintText: 'e.g. Garage'),
            autofocus: true,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: areaController,
            decoration: const InputDecoration(labelText: 'Area (optional)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: containerController,
            decoration: const InputDecoration(labelText: 'Container (optional)'),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Move')),
      ],
    ),
  );
  if (confirmed != true || roomController.text.trim().isEmpty) return;

  await ref
      .read(itemRepositoryProvider.notifier)
      .moveItems(
        selected,
        room: roomController.text.trim(),
        area: areaController.text.trim(),
        container: containerController.text.trim(),
      );
  ref.read(selectedItemIdsProvider.notifier).state = {};
}

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    if (!settings.isConfigured) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ledger')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Point Ledger at your ledger-backend to get started.'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                  child: const Text('Open Settings'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final selectedIds = ref.watch(selectedItemIdsProvider);

    if (selectedIds.isNotEmpty) {
      final items = ref.watch(itemRepositoryProvider).valueOrNull ?? [];
      final selected = items.where((i) => selectedIds.contains(i.id)).toList();

      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Cancel selection',
            onPressed: () => ref.read(selectedItemIdsProvider.notifier).state = {},
          ),
          title: Text('${selectedIds.length} selected'),
          actions: [
            IconButton(
              icon: const Icon(Icons.drive_file_move_outline),
              tooltip: 'Move to...',
              onPressed: () => _showMoveDialog(context, ref, selected),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete',
              onPressed: () => _confirmDeleteSelected(context, ref, selected),
            ),
          ],
        ),
        body: const InventoryScreen(),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [Text('Ledger'), LastSyncedLabel()],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: const InventoryScreen(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const AddItemScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
