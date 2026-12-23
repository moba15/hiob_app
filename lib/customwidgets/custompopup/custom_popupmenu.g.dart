// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'custom_popupmenu.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CustomPopupmenu _$CustomPopupmenuFromJson(Map<String, dynamic> json) =>
    _CustomPopupmenu(
      entries: (json['entries'] as List<dynamic>)
          .map(
            (e) => const PopupmenuEntryConverter().fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    );

Map<String, dynamic> _$CustomPopupmenuToJson(_CustomPopupmenu instance) =>
    <String, dynamic>{
      'entries': instance.entries
          .map(const PopupmenuEntryConverter().toJson)
          .toList(),
    };
