import 'dart:async';
import 'dart:convert';

import 'package:dataghar/data/connect/peer_link.dart';
import 'package:dataghar/data/data_repository.dart';
import 'package:dataghar/data/db/database.dart';
import 'package:dataghar/data/spreadsheet/workbook_parser.dart';
import 'package:dataghar/features/connect/connect_cubit.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// A link whose messages go straight to its partner.
class PairedLink extends PeerLink {
  final _in = StreamController<Object>();
  final _open = Completer<void>();
  final _gone = Completer<void>();
  late PairedLink other;

  @override
  Stream<Object> get messages => _in.stream;
  @override
  Future<void> get opened => _open.future;
  @override
  Future<void> get closed => _gone.future;
  @override
  String? get confirmation => '123456';

  @override
  Future<String> createOffer() async => 'DG1:offer';
  @override
  Future<String> acceptOffer(String code) async => 'DG1:answer';
  @override
  Future<void> acceptAnswer(String code) async {
    _open.complete();
    other._open.complete();
  }

  @override
  Future<void> send(Object message) async => other._in.add(message);

  @override
  Future<void> close() async {}
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late DataRepository from, to;
  late ConnectCubit sender, receiver;
  late String id;

  Future<ConnectConnected> wait(
    ConnectCubit cubit,
    bool Function(TransferStatus) test,
  ) async {
    bool matches(ConnectState s) => s is ConnectConnected && test(s.transfer);
    return (matches(cubit.state)
            ? cubit.state
            : await cubit.stream.firstWhere(matches))
        as ConnectConnected;
  }

  Future<void> send({required bool data}) async {
    final dataset = (await from.watchDatasets().first).single;
    await sender.send(dataset, data: data);
    await wait(receiver, (t) => t is TransferIncoming);
    await receiver.answerOffer(true);
  }

  setUp(() async {
    from = DataRepository(AppDatabase(NativeDatabase.memory()));
    to = DataRepository(AppDatabase(NativeDatabase.memory()));
    // All data here is made up.
    id = await from.importWorkbook(
      parseWorkbook(('fleet.csv', utf8.encode('Vehicle,Driver\nXX1,Ottilie'))),
      'fleet',
    );
    final a = PairedLink(), b = PairedLink();
    a.other = b;
    b.other = a;
    sender = ConnectCubit(from, createLink: () => a);
    receiver = ConnectCubit(to, createLink: () => b);
    await sender.start();
    receiver.join();
    await receiver.submitOffer('DG1:offer');
    await sender.submitReply('DG1:answer');
    await wait(sender, (_) => true);
    await wait(receiver, (_) => true);
    sender.verify(true);
  });
  tearDown(() async {
    await sender.close();
    await receiver.close();
    await from.db.close();
    await to.db.close();
  });

  test('nothing is accepted before the number is confirmed', () async {
    final dataset = (await from.watchDatasets().first).single;
    await sender.send(dataset, data: true);
    await wait(receiver, (t) => t is TransferIncoming);
    await receiver.answerOffer(true);
    expect(
      (receiver.state as ConnectConnected).transfer,
      isA<TransferIncoming>(),
    );
    expect(await to.watchDatasets().first, isEmpty);
  });

  test('send, then send again and replace', () async {
    receiver.verify(true);
    await send(data: true);
    await wait(sender, (t) => t is TransferDone);
    expect((await to.watchDatasets().first).single.id, id);

    await send(data: true);
    await wait(receiver, (t) => t is TransferReplace);
    await receiver.replaceExisting(true);
    await wait(sender, (t) => t is TransferDone);
    expect(await to.watchDatasets().first, hasLength(1));
  });

  test('keeping the local copy tells the sender', () async {
    receiver.verify(true);
    await send(data: true);
    await wait(sender, (t) => t is TransferDone);
    await send(data: true);
    await wait(receiver, (t) => t is TransferReplace);
    await receiver.replaceExisting(false);
    await wait(sender, (t) => t is TransferFailed);
  });

  test('setup only asks where to put it', () async {
    receiver.verify(true);
    await send(data: false);
    await wait(receiver, (t) => t is TransferTarget);
    await receiver.addTo(null);
    await wait(sender, (t) => t is TransferDone);
    final made = (await to.watchDatasets().first).single;
    expect(made.id, isNot(id));
  });
}
