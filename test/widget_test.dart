import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:save_links/app.dart';
import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/database/database_provider.dart';
import 'package:save_links/features/settings/settings_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_database.dart';


Future<SharedPreferences> _prefs() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}
void main() {
  setupSqliteForTests();

  setUpAll(() async {
    await initializeDateFormatting('es');
  });

  testWidgets('Home screen shows navigation and empty state', (tester) async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON'),
      ),
    );
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(await _prefs()),
        ],
        child: const SaveLinksApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Inicio'), findsWidgets);
    expect(find.text('Colecciones'), findsOneWidget);
    expect(find.text('Buscar'), findsWidgets);
    expect(find.text('Ajustes'), findsOneWidget);
    expect(find.text('Guarda tu primer link'), findsOneWidget);
    expect(find.text('Añadir link'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('Home shows sample links and filters by network chip',
      (tester) async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON'),
      ),
    );
    addTearDown(db.close);
    final now = DateTime.utc(2026, 11, 21);
    await db.into(db.links).insert(LinksCompanion.insert(
          url: 'https://instagram.com/p/1',
          normalizedUrl: 'instagram.com/p/1',
          title: const Value('Foto IG'),
          network: 'instagram',
          createdAt: now,
          updatedAt: now,
        ));
    await db.into(db.links).insert(LinksCompanion.insert(
          url: 'https://youtube.com/watch?v=1',
          normalizedUrl: 'youtube.com/watch?v=1',
          title: const Value('Video YT'),
          network: 'youtube',
          createdAt: now,
          updatedAt: now,
        ));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(await _prefs()),
        ],
        child: const SaveLinksApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Foto IG'), findsOneWidget);
    expect(find.text('Video YT'), findsOneWidget);
    expect(find.text('Instagram'), findsWidgets);

    await tester.tap(find.text('Instagram').last);
    await tester.pumpAndSettle();

    expect(find.text('Foto IG'), findsOneWidget);
    expect(find.text('Video YT'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
