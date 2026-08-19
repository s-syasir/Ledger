import 'package:flutter_riverpod/flutter_riverpod.dart';

/// When the item list was last successfully pulled from ledger-backend.
/// A separate provider (not part of the repository's own state) so the
/// AppBar label can watch it without depending on the full item list.
final lastSyncedProvider = StateProvider<DateTime?>((ref) => null);
