// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WidgetSpec _$WidgetSpecFromJson(Map<String, dynamic> json) => _WidgetSpec(
  title: json['title'] as String,
  type: $enumDecode(_$WidgetTypeEnumMap, json['type']),
  sheet: json['sheet'] as String,
  groupBy: json['groupBy'] as String?,
  splitBy: json['splitBy'] as String?,
  measure:
      $enumDecodeNullable(_$MeasureEnumMap, json['measure']) ?? Measure.count,
  measureColumn: json['measureColumn'] as String?,
  filters:
      (json['filters'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
      ) ??
      const <String, List<String>>{},
);

Map<String, dynamic> _$WidgetSpecToJson(_WidgetSpec instance) =>
    <String, dynamic>{
      'title': instance.title,
      'type': _$WidgetTypeEnumMap[instance.type]!,
      'sheet': instance.sheet,
      'groupBy': instance.groupBy,
      'splitBy': instance.splitBy,
      'measure': _$MeasureEnumMap[instance.measure]!,
      'measureColumn': instance.measureColumn,
      'filters': instance.filters,
    };

const _$WidgetTypeEnumMap = {
  WidgetType.tile: 'tile',
  WidgetType.bar: 'bar',
  WidgetType.pie: 'pie',
  WidgetType.table: 'table',
};

const _$MeasureEnumMap = {
  Measure.count: 'count',
  Measure.sum: 'sum',
  Measure.average: 'average',
};

_DashboardConfig _$DashboardConfigFromJson(Map<String, dynamic> json) =>
    _DashboardConfig(
      widgets:
          (json['widgets'] as List<dynamic>?)
              ?.map((e) => WidgetSpec.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <WidgetSpec>[],
    );

Map<String, dynamic> _$DashboardConfigToJson(_DashboardConfig instance) =>
    <String, dynamic>{
      'widgets': instance.widgets.map((e) => e.toJson()).toList(),
    };
