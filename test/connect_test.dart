import 'dart:async';

import 'package:dataghar/data/connect/peer_link.dart';
import 'package:dataghar/data/data_repository.dart';
import 'package:dataghar/data/db/database.dart';
import 'package:drift/native.dart';
import 'package:dataghar/features/connect/connect_cubit.dart';
import 'package:dataghar/features/connect/connect_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Stands in for the network, which tests do not have.
class FakeLink extends PeerLink {
  final open = Completer<void>();
  final gone = Completer<void>();
  final incoming = StreamController<Object>();
  final sent = <Object>[];

  @override
  Future<void> get opened => open.future;
  @override
  Future<void> get closed => gone.future;
  @override
  Stream<Object> get messages => incoming.stream;
  @override
  Future<String> createOffer() async => 'DG1:first';
  @override
  Future<void> acceptAnswer(String code) async {
    if (code != 'DG1:reply') throw const FormatException('Wrong code.');
    confirmation = '123456';
    open.complete();
  }

  @override
  Future<void> send(Object message) async => sent.add(message);
  @override
  Future<void> close() async {}
}

void main() {
  testWidgets(
    'start, paste the reply, confirm the number, lose the connection',
    (tester) async {
      // Tall enough that nothing below the QR code is off screen.
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final link = FakeLink();
      late AppDatabase db;
      late ConnectCubit cubit;
      // Created on the real clock, where the database's futures complete.
      await tester.runAsync(() async {
        db = AppDatabase(NativeDatabase.memory());
        cubit = ConnectCubit(DataRepository(db), createLink: () => link);
      });
      // The screen's futures run on the test clock and the database's on the
      // real one, so both have to be turned until the state arrives.
      Future<void> until(bool Function() done) async {
        for (var i = 0; i < 100 && !done(); i++) {
          await tester.pump();
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
        }
        expect(done(), isTrue, reason: '${cubit.state}');
      }

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(create: (_) => cubit, child: const ConnectPage()),
        ),
      );
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      expect(find.text('DG1:first'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'nonsense');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Wrong code.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'DG1:reply');
      await tester.tap(find.text('Continue'));
      await until(() => cubit.state is ConnectConnected);
      await tester.pumpAndSettle();
      expect(find.textContaining('123456'), findsOneWidget);
      // Nothing can be sent before the numbers are confirmed.
      expect(
        find.text('There is nothing on this device to send yet.'),
        findsNothing,
      );
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      expect(
        find.text('There is nothing on this device to send yet.'),
        findsOneWidget,
      );

      link.gone.complete();
      await until(() => cubit.state is ConnectLost);
      await tester.pumpAndSettle();
      expect(find.text('Start again'), findsOneWidget);
      await tester.runAsync(() => db.close());
    },
  );
}
