// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mini_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_MiniUser _$MiniUserFromJson(Map<String, dynamic> json) => _MiniUser(
  id: json['id'] as String,
  name: json['name'] as String,
  initials: json['initials'] as String,
  avatarUrl: json['avatarUrl'] as String?,
);

Map<String, dynamic> _$MiniUserToJson(_MiniUser instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'initials': instance.initials,
  'avatarUrl': instance.avatarUrl,
};
