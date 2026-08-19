import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/item_repository.dart';
import '../../data/search.dart';
import '../../data/selection.dart';
import '../../models/item.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSelection(Item item) {
    final notifier = ref.read(selectedItemIdsProvider.notifier);
    final current = {...notifier.state};
    current.contains(item.id) ? current.remove(item.id) : current.add(item.id);
    notifier.state = current;
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(itemRepositoryProvider);
    final selectedIds = ref.watch(selectedItemIdsProvider);
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search items...',
              filled: true,
              fillColor: colors.surfaceContainerHighest,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
              isDense: true,
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: itemsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => _ErrorView(error: e, onRetry: () => ref.read(itemRepositoryProvider.notifier).refresh()),
            data: (items) {
              final filtered = searchItems(items, _query)..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
              if (items.isEmpty) {
                return const Center(child: Text('No items yet - tap + to add one.'));
              }
              if (filtered.isEmpty) {
                return const Center(child: Text('No matches.'));
              }
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _query.isEmpty ? '${items.length} items' : '${filtered.length} of ${items.length}',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () => ref.read(itemRepositoryProvider.notifier).refresh(),
                      child: ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => Divider(height: 1, color: colors.surfaceContainerHighest),
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          final selected = selectedIds.contains(item.id);
                          return ListTile(
                            selected: selected,
                            selectedTileColor: colors.secondaryContainer.withValues(alpha: 0.4),
                            leading: selected
                                ? CircleAvatar(
                                    backgroundColor: colors.primary,
                                    foregroundColor: colors.onPrimary,
                                    child: const Icon(Icons.check),
                                  )
                                : item.hasPhoto
                                ? CircleAvatar(
                                    backgroundColor: colors.surfaceContainerHighest,
                                    backgroundImage: NetworkImage(
                                      ref.read(itemRepositoryProvider.notifier).photoUri(item.id).toString(),
                                      headers: ref.read(itemRepositoryProvider.notifier).photoHeaders,
                                    ),
                                  )
                                : CircleAvatar(
                                    backgroundColor: colors.primaryContainer,
                                    foregroundColor: colors.onPrimaryContainer,
                                    child: Text(item.name.isNotEmpty ? item.name[0].toUpperCase() : '?'),
                                  ),
                            title: Text(item.name),
                            subtitle: item.location.isEmpty ? null : Text(item.location),
                            trailing: item.quantity > 1
                                ? Chip(
                                    label: Text('x${item.quantity}'),
                                    visualDensity: VisualDensity.compact,
                                    backgroundColor: colors.secondaryContainer,
                                    labelStyle: TextStyle(color: colors.onSecondaryContainer),
                                    side: BorderSide.none,
                                  )
                                : null,
                            onTap: () {
                              if (selectedIds.isNotEmpty) {
                                _toggleSelection(item);
                              } else {
                                _showItemSheet(context, item);
                              }
                            },
                            onLongPress: () => _toggleSelection(item),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  void _showItemSheet(BuildContext context, Item item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ItemDetailSheet(item: item),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;
  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$error', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _ItemDetailSheet extends ConsumerStatefulWidget {
  final Item item;
  const _ItemDetailSheet({required this.item});

  @override
  ConsumerState<_ItemDetailSheet> createState() => _ItemDetailSheetState();
}

class _ItemDetailSheetState extends ConsumerState<_ItemDetailSheet> {
  late final TextEditingController _nameController;
  late int _quantity;
  bool _saving = false;
  bool _photoBusy = false;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item.name);
    _quantity = widget.item.quantity;
  }

  /// The item as it currently stands in the repository, not the possibly-
  /// stale snapshot the sheet was opened with - needed so a photo change
  /// (which doesn't touch name/quantity, so doesn't warrant a Save/close)
  /// shows up immediately without leaving the sheet.
  Item _current() {
    final items = ref.watch(itemRepositoryProvider).valueOrNull ?? const <Item>[];
    return items.firstWhere((i) => i.id == widget.item.id, orElse: () => widget.item);
  }

  Future<void> _pickAndUploadPhoto(ImageSource source) async {
    final file = await _picker.pickImage(source: source, imageQuality: 85);
    if (file == null || !mounted) return;

    setState(() => _photoBusy = true);
    try {
      final bytes = await file.readAsBytes();
      await ref
          .read(itemRepositoryProvider.notifier)
          .uploadPhoto(widget.item, bytes, filename: file.name, mimeType: file.mimeType ?? 'image/jpeg');
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to upload photo: $e')));
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  Future<void> _removePhoto() async {
    setState(() => _photoBusy = true);
    try {
      await ref.read(itemRepositoryProvider.notifier).deletePhoto(widget.item);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to remove photo: $e')));
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref
          .read(itemRepositoryProvider.notifier)
          .updateItem(widget.item, name: _nameController.text.trim(), quantity: _quantity);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to save: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete item?'),
        content: Text('This removes "${widget.item.name}" from the note.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _saving = true);
    try {
      await ref.read(itemRepositoryProvider.notifier).deleteItem(widget.item);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to delete: $e')));
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _buildPhotoSection(BuildContext context) {
    final item = _current();
    final notifier = ref.read(itemRepositoryProvider.notifier);
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (item.hasPhoto)
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              notifier.photoUri(item.id).toString(),
              headers: notifier.photoHeaders,
              height: 160,
              width: double.infinity,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) => progress == null
                  ? child
                  : SizedBox(
                      height: 160,
                      child: Center(child: CircularProgressIndicator(value: progress.expectedTotalBytes != null
                          ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                          : null)),
                    ),
              errorBuilder: (context, error, stack) => Container(
                height: 160,
                color: colors.surfaceContainerHighest,
                alignment: Alignment.center,
                child: const Icon(Icons.broken_image_outlined),
              ),
            ),
          ),
        if (item.hasPhoto) const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _photoBusy ? null : () => _pickAndUploadPhoto(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(item.hasPhoto ? 'Retake' : 'Take photo'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _photoBusy ? null : () => _pickAndUploadPhoto(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Gallery'),
              ),
            ),
            if (item.hasPhoto) ...[
              const SizedBox(width: 8),
              IconButton(
                onPressed: _photoBusy ? null : _removePhoto,
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Remove photo',
              ),
            ],
          ],
        ),
        if (_photoBusy) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.item.location.isNotEmpty)
            Text(widget.item.location, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          _buildPhotoSection(context),
          const SizedBox(height: 16),
          TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Quantity'),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                onPressed: _quantity > 1 ? () => setState(() => _quantity -= 1) : null,
              ),
              Text('$_quantity', style: Theme.of(context).textTheme.titleMedium),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => setState(() => _quantity += 1),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: _saving ? null : _confirmDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Save'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
