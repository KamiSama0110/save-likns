import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:save_links/data/database/app_database.dart';
import 'package:save_links/data/database/database_provider.dart';
import 'package:save_links/features/quick_save/quick_save_sheet.dart';

import '../../helpers/test_database.dart';

Finder _fieldByHint(String hint) {
  return find.byWidgetPredicate(
    (w) => w is TextField && w.decoration?.hintText == hint,
  );
}

Widget _testApp(AppDatabase db) {
  return ProviderScope(
    overrides: [appDatabaseProvider.overrideWithValue(db)],
    child: MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => QuickSaveSheet.show(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  setupSqliteForTests();

  testWidgets('saves a pasted link and shows it in db', (tester) async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON'),
      ),
    );
    addTearDown(db.close);

    await tester.pumpWidget(_testApp(db));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Guardado rápido'), findsOneWidget);

    await tester.enterText(
      _fieldByHint('https://...'),
      'Mira esto https://www.instagram.com/p/abc123/?utm_source=ig',
    );
    await tester.enterText(_fieldByHint('Se rellena después'), 'Mi post');
    await tester.enterText(_fieldByHint('Añade una nota'), 'Nota 1');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    final links = await db.select(db.links).get();
    expect(links, hasLength(1));
    expect(links.single.normalizedUrl, 'instagram.com/p/abc123');
    expect(links.single.network, 'instagram');
    expect(links.single.title, 'Mi post');
    expect(links.single.note, 'Nota 1');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('shows duplicate warning and can open existing', (tester) async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON'),
      ),
    );
    addTearDown(db.close);
    final now = DateTime.utc(2026, 11, 21);
    await db.into(db.links).insert(
          LinksCompanion.insert(
            url: 'https://instagram.com/p/abc123',
            normalizedUrl: 'instagram.com/p/abc123',
            title: const Value('Existente'),
            network: 'instagram',
            createdAt: now,
            updatedAt: now,
          ),
        );

    await tester.pumpWidget(_testApp(db));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(
      _fieldByHint('https://...'),
      'https://www.instagram.com/p/abc123/',
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Guardar'));
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Ya lo tenías guardado'), findsOneWidget);
    await tester.tap(find.text('Abrir existente'));
    await tester.pumpAndSettle();

    final links = await db.select(db.links).get();
    expect(links, hasLength(1));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
