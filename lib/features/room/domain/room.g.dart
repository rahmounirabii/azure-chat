// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Room _$RoomFromJson(Map<String, dynamic> json) => _Room(
  id: json['id'] as String,
  name: json['name'] as String,
  coverUrl: json['coverUrl'] as String,
  ownerId: json['ownerId'] as String,
  countryCode: json['countryCode'] as String,
  countryFlag: json['countryFlag'] as String,
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  category:
      $enumDecodeNullable(_$RoomCategoryEnumMap, json['category']) ??
      RoomCategory.friends,
  rankBadge: (json['rankBadge'] as num?)?.toInt(),
  tier: $enumDecodeNullable(_$RoomTierEnumMap, json['tier']) ?? RoomTier.none,
  participantCount: (json['participantCount'] as num?)?.toInt() ?? 0,
  topListeners:
      (json['topListeners'] as List<dynamic>?)
          ?.map((e) => MiniUser.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <MiniUser>[],
  isLocked: json['isLocked'] as bool? ?? false,
);

Map<String, dynamic> _$RoomToJson(_Room instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'coverUrl': instance.coverUrl,
  'ownerId': instance.ownerId,
  'countryCode': instance.countryCode,
  'countryFlag': instance.countryFlag,
  'tags': instance.tags,
  'category': _$RoomCategoryEnumMap[instance.category]!,
  'rankBadge': instance.rankBadge,
  'tier': _$RoomTierEnumMap[instance.tier]!,
  'participantCount': instance.participantCount,
  'topListeners': instance.topListeners,
  'isLocked': instance.isLocked,
};

const _$RoomCategoryEnumMap = {
  RoomCategory.friends: 'friends',
  RoomCategory.party: 'party',
  RoomCategory.music: 'music',
  RoomCategory.games: 'games',
};

const _$RoomTierEnumMap = {
  RoomTier.none: 'none',
  RoomTier.bronze: 'bronze',
  RoomTier.silver: 'silver',
  RoomTier.gold: 'gold',
  RoomTier.diamond: 'diamond',
};
