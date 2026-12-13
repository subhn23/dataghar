import 'dart:async';

import 'package:dataghar/data/connect/peer_link.dart';
import 'package:dataghar/features/connect/connect_cubit.dart';
import 'package:dataghar/features/connect/connect_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Stands in for the network, which tests do not have.
class FakeLink extends PeerLink {
  final open = Completer<void>();
  final gone = Completer<void>();
  final incoming = StreamController<String>();
  final sent = <String>[];

  @override
  Future<void> get opened => open.future;
  @override
  Future<void> get closed => gone.future;
  @override
  Stream<String> get messages => incoming.stream;
  @override
  Future<String> createOffer() async => 'DG1:first';
  @override
  Future<void> acceptAnswer(String code) async {
    if (code != 'DG1:reply') throw const FormatException('Wrong code.');
    confirmation = '123456';
    open.complete();
  }

  @override
  Future<void> send(String text) async => sent.add(text);
  @override
  Future<void> close() async {}
}

void main() {
  testWidgets('start, paste the reply, chat, lose the connection', (
    tester,
  ) async {
    final link = FakeLink();
    final cubit = ConnectCubit(createLink: () => link);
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
    await tester.pumpAndSettle();
    expect(find.textContaining('123456'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'hello');
    await tester.tap(find.text('Send'));
    link.incoming.add('hi');
    await tester.pumpAndSettle();
    expect(link.sent, ['hello']);
    expect(find.text('You: hello'), findsOneWidget);
    expect(find.text('Them: hi'), findsOneWidget);

    link.gone.complete();
    await tester.pumpAndSettle();
    expect(find.text('Start again'), findsOneWidget);
  });
}
