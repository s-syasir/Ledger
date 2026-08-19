import 'package:flutter_test/flutter_test.dart';
import 'package:ledger/data/search.dart';
import 'package:ledger/models/item.dart';

void main() {
  final items = [
    const Item(id: '1', name: 'Lightning charging cable', quantity: 1, location: 'Work Bag > Electronics Pouch'),
    const Item(id: '2', name: 'Torch', quantity: 1, location: 'Garage Downstairs'),
    const Item(id: '3', name: 'Snowboard', quantity: 1, location: 'Net (Sports + Extra Stuff)'),
    const Item(id: '4', name: 'Passport', quantity: 1, location: 'Desk (On Top)'),
  ];

  test('empty query returns everything', () {
    expect(searchItems(items, ''), hasLength(4));
  });

  test('plain substring match works with no synonym involved', () {
    final results = searchItems(items, 'snowboard');
    expect(results.map((i) => i.id), ['3']);
  });

  test('synonym expansion finds items by a different word for the same thing', () {
    final results = searchItems(items, 'flashlight');
    expect(results.map((i) => i.id), ['2']);
  });

  test('charger synonym finds a cable item', () {
    final results = searchItems(items, 'charger');
    expect(results.map((i) => i.id), ['1']);
  });

  test('multi-word query applies AND semantics across tokens', () {
    final results = searchItems(items, 'lightning cable');
    expect(results.map((i) => i.id), ['1']);

    final noMatch = searchItems(items, 'lightning snowboard');
    expect(noMatch, isEmpty);
  });

  test('location text is searchable too', () {
    final results = searchItems(items, 'garage');
    expect(results.map((i) => i.id), ['2']);
  });
}
