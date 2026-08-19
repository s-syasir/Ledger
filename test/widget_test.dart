import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ledger/main.dart';

void main() {
  testWidgets('shows the unconfigured prompt before settings are saved', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: LedgerApp()));
    await tester.pump();

    expect(find.text('Point Ledger at your ledger-backend to get started.'), findsOneWidget);
    expect(find.text('Open Settings'), findsOneWidget);
  });
}
