// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Gift _$GiftFromJson(Map<String, dynamic> json) => _Gift(
  id: json['id'] as String,
  name: json['name'] as String,
  emoji: json['emoji'] as String,
  priceCoins: (json['priceCoins'] as num).toInt(),
  tier: $enumDecode(_$GiftTierEnumMap, json['tier']),
  odds: json['odds'] as String?,
);

Map<String, dynamic> _$GiftToJson(_Gift instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'emoji': instance.emoji,
  'priceCoins': instance.priceCoins,
  'tier': _$GiftTierEnumMap[instance.tier]!,
  'odds': instance.odds,
};

const _$GiftTierEnumMap = {
  GiftTier.normal: 'normal',
  GiftTier.luxury: 'luxury',
  GiftTier.cp: 'cp',
  GiftTier.lucky: 'lucky',
};
