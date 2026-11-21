import 'package:flutter_test/flutter_test.dart';

import 'package:save_links/app.dart';

void main() {
  testWidgets('Showcase screen renders brutalist widgets', (tester) async {
    await tester.pumpWidget(const SaveLinksApp());

    expect(find.text('Showcase brutalista'), findsOneWidget);
    expect(find.text('Cambia los tokens y verás que todo se actualiza.'),
        findsOneWidget);
    expect(find.text('Controles de tema'), findsOneWidget);
    expect(find.text('Color de acento'), findsOneWidget);
  });
}
