import '../models/item.dart';
import 'synonyms.dart';

/// "Glorified ctrl+F": tokenizes the query, expands each token via the
/// synonym dictionary, then keeps items where every token (AND semantics,
/// so multi-word queries narrow the results) matches the name or location
/// via substring on at least one expanded term.
List<Item> searchItems(List<Item> items, String query) {
  final trimmed = query.trim().toLowerCase();
  if (trimmed.isEmpty) return items;

  final tokens = trimmed.split(RegExp(r'\s+'));
  final expansions = tokens.map(expandTerm).toList();

  return items.where((item) {
    final haystack = '${item.name} ${item.location}'.toLowerCase();
    return expansions.every((terms) => terms.any(haystack.contains));
  }).toList();
}
