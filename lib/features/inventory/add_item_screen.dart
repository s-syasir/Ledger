import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/item_repository.dart';
import '../../models/item.dart';

class AddItemScreen extends ConsumerStatefulWidget {
  const AddItemScreen({super.key});

  @override
  ConsumerState<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends ConsumerState<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _roomController = TextEditingController();
  final _areaController = TextEditingController();
  final _containerController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _roomController.dispose();
    _areaController.dispose();
    _containerController.dispose();
    super.dispose();
  }

  List<String> get _allRooms {
    final items = ref.read(itemRepositoryProvider).asData?.value ?? const <Item>[];
    return items.map((i) => i.locationParts.isNotEmpty ? i.locationParts[0] : '').where((s) => s.isNotEmpty).toSet().toList()
      ..sort();
  }

  List<String> _areasFor(String room) {
    final items = ref.read(itemRepositoryProvider).asData?.value ?? const <Item>[];
    return items
        .where((i) => i.locationParts.length > 1 && i.locationParts[0] == room)
        .map((i) => i.locationParts[1])
        .toSet()
        .toList()
      ..sort();
  }

  List<String> _containersFor(String room, String area) {
    final items = ref.read(itemRepositoryProvider).asData?.value ?? const <Item>[];
    return items
        .where((i) => i.locationParts.length > 2 && i.locationParts[0] == room && i.locationParts[1] == area)
        .map((i) => i.locationParts[2])
        .toSet()
        .toList()
      ..sort();
  }

  /// Room has no parent field to gate on, so its suggestions only appear
  /// once the user starts typing. Area/Container are gated by [enabled]
  /// instead (Room filled -> Area suggestions show immediately; Area
  /// filled -> Container suggestions show immediately) - once shown, they
  /// still narrow as text is typed. Current exact value is excluded from
  /// its own suggestions, and the list is capped so a room with dozens of
  /// areas doesn't flood the screen with chips.
  List<String> _filteredSuggestions(List<String> all, String current, {required bool enabled}) {
    if (!enabled) return const [];
    final typed = current.trim().toLowerCase();
    return all.where((s) => s.toLowerCase() != typed && s.toLowerCase().contains(typed)).take(12).toList();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(itemRepositoryProvider.notifier)
          .addItem(
            name: _nameController.text.trim(),
            quantity: int.tryParse(_quantityController.text.trim()) ?? 1,
            room: _roomController.text.trim(),
            area: _areaController.text.trim(),
            container: _containerController.text.trim(),
          );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to add item: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _suggestionChips(List<String> options, TextEditingController controller) {
    if (options.isEmpty) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: options
            .map(
              (o) => ActionChip(
                label: Text(o),
                backgroundColor: colors.secondaryContainer,
                labelStyle: TextStyle(color: colors.onSecondaryContainer),
                side: BorderSide.none,
                onPressed: () => setState(() => controller.text = o),
              ),
            )
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final room = _roomController.text.trim();
    final area = _areaController.text.trim();
    final roomSuggestions = _filteredSuggestions(_allRooms, room, enabled: room.isNotEmpty);
    final areaSuggestions = _filteredSuggestions(_areasFor(room), area, enabled: room.isNotEmpty);
    final containerSuggestions = _filteredSuggestions(
      _containersFor(room, area),
      _containerController.text.trim(),
      enabled: area.isNotEmpty,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Add item')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              autofocus: true,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _quantityController,
              decoration: const InputDecoration(labelText: 'Quantity'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _roomController,
              decoration: const InputDecoration(labelText: 'Room', hintText: 'e.g. Garage'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              onChanged: (_) => setState(() {}),
            ),
            _suggestionChips(roomSuggestions, _roomController),
            const SizedBox(height: 16),
            TextFormField(
              controller: _areaController,
              decoration: const InputDecoration(labelText: 'Area (optional)', hintText: 'e.g. Left Drawer'),
              onChanged: (_) => setState(() {}),
            ),
            _suggestionChips(areaSuggestions, _areaController),
            const SizedBox(height: 16),
            TextFormField(
              controller: _containerController,
              decoration: const InputDecoration(labelText: 'Container (optional)', hintText: 'e.g. Small Box'),
              onChanged: (_) => setState(() {}),
            ),
            _suggestionChips(containerSuggestions, _containerController),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
