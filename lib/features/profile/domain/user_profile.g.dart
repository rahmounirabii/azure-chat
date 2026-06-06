// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GiftWallEntry _$GiftWallEntryFromJson(Map<String, dynamic> json) =>
    _GiftWallEntry(
      emoji: json['emoji'] as String,
      count: (json['count'] as num).toInt(),
    );

Map<String, dynamic> _$GiftWallEntryToJson(_GiftWallEntry instance) =>
    <String, dynamic>{'emoji': instance.emoji, 'count': instance.count};

_Medal _$MedalFromJson(Map<String, dynamic> json) => _Medal(
  emoji: json['emoji'] as String,
  name: json['name'] as String,
  unlocked: json['unlocked'] as bool,
);

Map<String, dynamic> _$MedalToJson(_Medal instance) => <String, dynamic>{
  'emoji': instance.emoji,
  'name': instance.name,
  'unlocked': instance.unlocked,
};

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  id: json['id'] as String,
  name: json['name'] as String,
  initials: json['initials'] as String,
  bio: json['bio'] as String,
  countryFlag: json['countryFlag'] as String,
  isMale: json['isMale'] as bool,
  age: (json['age'] as num).toInt(),
  vipLevel: (json['vipLevel'] as num).toInt(),
  wealthLevel: (json['wealthLevel'] as num).toInt(),
  charmLevel: (json['charmLevel'] as num).toInt(),
  fansCount: (json['fansCount'] as num).toInt(),
  followingCount: (json['followingCount'] as num).toInt(),
  friendsCount: (json['friendsCount'] as num).toInt(),
  visitorsCount: (json['visitorsCount'] as num).toInt(),
  avatarUrl: json['avatarUrl'] as String?,
  cpPartner: json['cpPartner'] == null
      ? null
      : MiniUser.fromJson(json['cpPartner'] as Map<String, dynamic>),
  cpLevel: (json['cpLevel'] as num?)?.toInt() ?? 0,
  giftWall:
      (json['giftWall'] as List<dynamic>?)
          ?.map((e) => GiftWallEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <GiftWallEntry>[],
  medals:
      (json['medals'] as List<dynamic>?)
          ?.map((e) => Medal.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Medal>[],
);

Map<String, dynamic> _$UserProfileToJson(_UserProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'initials': instance.initials,
      'bio': instance.bio,
      'countryFlag': instance.countryFlag,
      'isMale': instance.isMale,
      'age': instance.age,
      'vipLevel': instance.vipLevel,
      'wealthLevel': instance.wealthLevel,
      'charmLevel': instance.charmLevel,
      'fansCount': instance.fansCount,
      'followingCount': instance.followingCount,
      'friendsCount': instance.friendsCount,
      'visitorsCount': instance.visitorsCount,
      'avatarUrl': instance.avatarUrl,
      'cpPartner': instance.cpPartner,
      'cpLevel': instance.cpLevel,
      'giftWall': instance.giftWall,
      'medals': instance.medals,
    };
