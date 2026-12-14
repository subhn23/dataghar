import 'dart:convert';

import 'package:dataghar/data/dashboard/dashboard.dart';
import 'package:dataghar/data/data_repository.dart';
import 'package:dataghar/data/db/database.dart';
import 'package:dataghar/data/spreadsheet/workbook.dart';
import 'package:dataghar/data/spreadsheet/workbook_parser.dart';
import 'package:dataghar/features/dashboard/dashboard_cubit.dart';
import 'package:dataghar/features/dashboard/dashboard_page.dart';
import 'package:drift/native.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// All data here is made up.
const csv = '''
Vehicle Number,Firm,Supervisor,Load
XX01AB 0001,North Co,Asha,10
XX01AB 0002,North Co,Ravi,20
XX01AB 0003,north co ,Asha,
XX01AB 0004,South Co,Ravi,5
''';

WidgetSpec bar({
  String groupBy = 'Firm',
  String? splitBy,
  Measure measure = Measure.count,
  Map<String, List<String>> filters = const {},
}) => WidgetSpec(
  title: 'w',
  type: WidgetType.bar,
  sheet: 'fleet',
  groupBy: groupBy,
  splitBy: splitBy,
  measure: measure,
  measureColumn: 'Load',
  filters: filters,
);

void main() {
  late AppDatabase db;
  late DataRepository repository;
  late String datasetId;
  late SheetData data;

  Future<void> prepare() async {
    db = AppDatabase(NativeDatabase.memory());
    repository = DataRepository(db);
    datasetId = await repository.importWorkbook(
      parseWorkbook(('fleet.csv', utf8.encode(csv))),
      'fleet',
    );
    data = (await repository.sheetData(datasetId))['fleet']!;
  }

  List<(String, double)> groups(WidgetSpec spec) => [
    for (final g in evaluate(spec, data).groups) (g.label, g.value),
  ];

  group('evaluate', () {
    setUp(prepare);
    tearDown(() => db.close());

    test('counts groups, ignoring case and outer spaces', () {
      expect(groups(bar()), [('North Co', 3), ('South Co', 1)]);
    });

    test('sums and averages only the rows that have a number', () {
      expect(groups(bar(measure: Measure.sum)), [
        ('North Co', 30),
        ('South Co', 5),
      ]);
      expect(groups(bar(measure: Measure.average)).first, ('North Co', 15));
      expect(evaluate(bar(measure: Measure.sum), data).ignored, 1);
    });

    test('splits by a second column with series that filters keep', () {
      final all = evaluate(bar(splitBy: 'Supervisor'), data);
      expect(all.series.map((s) => s.label), ['Asha', 'Ravi']);
      expect(all.groups.first.parts, [2, 1]);
      final filtered = evaluate(
        bar(
          splitBy: 'Supervisor',
          filters: {
            'Supervisor': ['RAVI'],
          },
        ),
        data,
      );
      expect(filtered.series.map((s) => s.label), ['Asha', 'Ravi']);
      expect(filtered.groups.first.parts, [0, 1]);
    });

    test('a value has the same colour in a pie as in a split bar', () {
      final series = evaluate(bar(splitBy: 'Supervisor'), data).series;
      // Ravi alone is the biggest slice once filtered, but keeps slot 1.
      final pie = evaluate(
        bar(
          groupBy: 'Supervisor',
          filters: {
            'Supervisor': ['RAVI'],
          },
        ).copyWith(type: WidgetType.pie),
        data,
      );
      expect(series[pie.groups.single.slot!].label, pie.groups.single.label);
    });

    test('folds many groups into Other without losing any', () {
      final many = SheetData('fleet', data.columns, [
        for (var i = 0; i < 40; i++) {'Firm': 'Firm $i'},
      ]);
      final result = evaluate(bar(), many);
      expect(result.groups, hasLength(16));
      expect(result.groups.last.label, otherLabel);
      expect(result.groups.fold(0.0, (sum, g) => sum + g.value), 40);
    });

    test('says what is missing when a template does not fit', () {
      expect(evaluate(bar(groupBy: 'Depot'), data).error, contains('Depot'));
      expect(evaluate(bar(), null).error, contains('fleet'));
    });

    test('a saved dashboard reads back', () async {
      final config = DashboardConfig(widgets: [bar(splitBy: 'Supervisor')]);
      await repository.createDashboard(datasetId, 'Main', config);
      final stored = (await repository.dashboards(
        datasetId,
      )).where((d) => d.name == 'Main').single;
      expect(
        DashboardConfig.fromJson(
          jsonDecode(stored.configJson) as Map<String, dynamic>,
        ),
        config,
      );
    });

    test('import creates an Overview dashboard automatically', () async {
      final overview = (await repository.dashboards(
        datasetId,
      )).where((d) => d.name == 'Overview').single;
      final config = DashboardConfig.fromJson(
        jsonDecode(overview.configJson) as Map<String, dynamic>,
      );
      expect(
        config.widgets.map((w) => w.type),
        containsAll([WidgetType.tile, WidgetType.pie, WidgetType.bar, WidgetType.table]),
      );
      for (final w in config.widgets) {
        expect(evaluate(w, data).error, isNull);
      }
    });

    test('generateDashboard skips near-unique columns', () {
      final many = SheetData(
        'fleet',
        {
          'ID': ColumnKind.code,
          'Name': ColumnKind.text,
          'Status': ColumnKind.text,
        },
        [
          for (var i = 0; i < 20; i++)
            {'ID': 'V$i', 'Name': 'Driver $i', 'Status': i.isEven ? 'Active' : 'Idle'},
        ],
      );
      final config = generateDashboard({'fleet': many});
      expect(config.widgets.any((w) => w.groupBy == 'Status'), isTrue);
      expect(config.widgets.any((w) => w.groupBy == 'ID'), isFalse);
      expect(config.widgets.any((w) => w.groupBy == 'Name'), isFalse);
    });
  });

  testWidgets('a dashboard draws every kind of widget', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late DashboardCubit cubit;
    await tester.runAsync(() async {
      await prepare();
      final dashboard = await repository.createDashboard(
        datasetId,
        'Main',
        DashboardConfig(
          widgets: [
            bar(splitBy: 'Supervisor'),
            bar().copyWith(type: WidgetType.pie),
            bar().copyWith(type: WidgetType.tile),
            bar().copyWith(type: WidgetType.table),
          ],
        ),
      );
      cubit = DashboardCubit(repository, dashboard);
      if (cubit.state == null) await cubit.stream.first;
    });
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: cubit, child: const DashboardPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('South Co: 1 (25%)'), findsOneWidget);
    expect(find.text('4 rows'), findsOneWidget);

    await tester.tap(find.byTooltip('Show numbers'));
    await tester.pumpAndSettle();
    expect(find.text('Total'), findsOneWidget);
    await tester.runAsync(() async {
      await cubit.close();
      await db.close();
    });
  });
}
