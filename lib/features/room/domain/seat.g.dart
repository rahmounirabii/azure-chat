// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seat.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Seat _$SeatFromJson(Map<String, dynamic> json) => _Seat(
  index: (json['index'] as num).toInt(),
  user: json['user'] == null
      ? null
      : MiniUser.fromJson(json['user'] as Map<String, dynamic>),
  isLocked: json['isLocked'] as bool? ?? false,
  isMuted: json['isMuted'] as bool? ?? false,
  isSpeaking: json['isSpeaking'] as bool? ?? false,
  charmLevel: (json['charmLevel'] as num?)?.toInt() ?? 0,
  frameTier:
      $enumDecodeNullable(_$RoomTierEnumMap, json['frameTier']) ??
      RoomTier.none,
);

Map<String, dynamic> _$SeatToJson(_Seat instance) => <String, dynamic>{
  'index': instance.index,
  'user': instance.user,
  'isLocked': instance.isLocked,
  'isMuted': instance.isMuted,
  'isSpeaking': instance.isSpeaking,
  'charmLevel': instance.charmLevel,
  'frameTier': _$RoomTierEnumMap[instance.frameTier]!,
};

const _$RoomTierEnumMap = {
  RoomTier.none: 'none',
  RoomTier.bronze: 'bronze',
  RoomTier.silver: 'silver',
  RoomTier.gold: 'gold',
  RoomTier.diamond: 'diamond',
};
