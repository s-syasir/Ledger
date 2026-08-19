import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/item.dart';
import 'app_settings.dart';
import 'last_synced.dart';
import 'ledger_api_client.dart';

/// No local database - the note *is* the source of truth (per design: this
/// app is deliberately "a glorified ctrl+F", not an offline-capable
/// inventory system). Every read/write goes straight to ledger-backend;
/// there's nothing to reconcile or sync, just a list in memory that gets
/// replaced wholesale on each successful fetch.
class ItemRepository extends StateNotifier<AsyncValue<List<Item>>> {
  final LedgerSettings settings;
  final Ref ref;
  late LedgerApiClient _client;

  ItemRepository(this.settings, this.ref) : super(const AsyncValue.loading()) {
    _client = LedgerApiClient(settings);
    if (settings.isConfigured) {
      refresh();
    } else {
      state = const AsyncValue.data([]);
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final items = await _client.getItems();
      state = AsyncValue.data(items);
      ref.read(lastSyncedProvider.notifier).state = DateTime.now();
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addItem({
    required String name,
    required int quantity,
    required String room,
    String area = '',
    String container = '',
  }) async {
    await _client.addItem(name: name, quantity: quantity, room: room, area: area, container: container);
    await refresh();
  }

  Future<void> updateItem(Item item, {String? name, int? quantity}) async {
    await _client.updateItem(item.id, name: name, quantity: quantity);
    await refresh();
  }

  Future<void> deleteItem(Item item) async {
    await _client.deleteItem(item.id);
    await refresh();
  }

  /// Bulk delete - one refresh at the end instead of one per item.
  Future<void> deleteItems(List<Item> items) async {
    for (final item in items) {
      await _client.deleteItem(item.id);
    }
    await refresh();
  }

  /// There's no "move" endpoint - a relocated item is a new bullet under
  /// the new heading, so this creates the new one and deletes the old,
  /// same net effect. Create-then-delete (not the other order) so a
  /// failed create never loses the original item.
  Future<void> moveItems(List<Item> items, {required String room, String area = '', String container = ''}) async {
    for (final item in items) {
      await _client.addItem(name: item.name, quantity: item.quantity, room: room, area: area, container: container);
      await _client.deleteItem(item.id);
    }
    await refresh();
  }

  Uri photoUri(String itemId) => _client.photoUri(itemId);

  Map<String, String> get photoHeaders => _client.authHeaders;

  Future<void> uploadPhoto(Item item, List<int> bytes, {required String filename, required String mimeType}) async {
    await _client.uploadPhoto(item.id, bytes, filename: filename, mimeType: mimeType);
    await refresh();
  }

  Future<void> deletePhoto(Item item) async {
    await _client.deletePhoto(item.id);
    await refresh();
  }
}

final itemRepositoryProvider = StateNotifierProvider<ItemRepository, AsyncValue<List<Item>>>((ref) {
  final settings = ref.watch(settingsProvider);
  return ItemRepository(settings, ref);
});
