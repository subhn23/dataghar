// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ViewConfig _$ViewConfigFromJson(Map<String, dynamic> json) => _ViewConfig(
  linkedSheetId: json['linkedSheetId'] as String?,
  query: json['query'] as String? ?? '',
  queryColumns:
      (json['queryColumns'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  filters:
      (json['filters'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry(k, (e as List<dynamic>).map((e) => e as String).toList()),
      ) ??
      const <String, List<String>>{},
);

Map<String, dynamic> _$ViewConfigToJson(_ViewConfig instance) =>
    <String, dynamic>{
      'linkedSheetId': instance.linkedSheetId,
      'query': instance.query,
      'queryColumns': instance.queryColumns,
      'filters': instance.filters,
    };
