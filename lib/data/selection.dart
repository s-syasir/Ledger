import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Item ids currently selected for a bulk delete/move. Lives outside
/// InventoryScreen's own state so HomeShell's AppBar (a sibling, not a
/// parent) can show contextual "N selected" actions without threading
/// callbacks through the widget tree. Same pattern as Spine's book
/// selection.
final selectedItemIdsProvider = StateProvider<Set<String>>((ref) => {});
