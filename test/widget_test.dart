import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:akenpro_cards/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: AkenProCardsApp()));
    await tester.pump();
    expect(find.byType(AkenProCardsApp), findsOneWidget);
  });
}
