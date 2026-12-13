import 'dart:convert';

import 'package:dataghar/data/data_repository.dart';
import 'package:dataghar/data/db/database.dart';
import 'package:dataghar/features/import/import_bloc.dart';
import 'package:dataghar/features/import/import_page.dart';
import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('review a file, then import it', (tester) async {
    // Created on the real clock: the bloc's handlers run where it was made.
    late AppDatabase db;
    late ImportBloc bloc;
    await tester.runAsync(() async {
      db = AppDatabase(NativeDatabase.memory());
      bloc = ImportBloc(DataRepository(db));
    });
    Future<void> settleWork(bool Function(ImportState) until) async {
      await tester.runAsync(() async {
        if (!until(bloc.state)) await bloc.stream.firstWhere(until);
      });
      await tester.pump();
    }

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: bloc, child: const ImportPage()),
      ),
    );
    bloc.add(
      ImportEvent.filePicked(
        'fleet.csv',
        utf8.encode('Vehicle Number,Driver\nXX01AB 0001,Asha\n'),
      ),
    );
    await settleWork((s) => s is ImportReview);
    expect(find.text('fleet · 1 rows'), findsOneWidget);
    expect(find.text('Vehicle Number'), findsWidgets);

    await tester.pumpAndSettle(); // the button animates in
    await tester.tap(find.byType(FloatingActionButton));
    await settleWork((s) => s is ImportDone);
    expect(find.text('fleet: 1 rows'), findsOneWidget);
    final rows = await tester.runAsync(() => db.select(db.records).get());
    expect(rows, hasLength(1));

    await tester.runAsync(() async {
      await bloc.close();
      await db.close();
    });
  });
}
