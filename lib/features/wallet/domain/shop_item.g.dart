// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shop_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ShopItem _$ShopItemFromJson(Map<String, dynamic> json) => _ShopItem(
  id: json['id'] as String,
  name: json['name'] as String,
  emoji: json['emoji'] as String,
  category: $enumDecode(_$ShopCategoryEnumMap, json['category']),
  priceCoins: (json['priceCoins'] as num).toInt(),
  durationDays: (json['durationDays'] as num?)?.toInt() ?? 30,
);

Map<String, dynamic> _$ShopItemToJson(_ShopItem instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'emoji': instance.emoji,
  'category': _$ShopCategoryEnumMap[instance.category]!,
  'priceCoins': instance.priceCoins,
  'durationDays': instance.durationDays,
};

const _$ShopCategoryEnumMap = {
  ShopCategory.frame: 'frame',
  ShopCategory.entryEffect: 'entryEffect',
  ShopCategory.vehicle: 'vehicle',
  ShopCategory.chatBubble: 'chatBubble',
  ShopCategory.roomTheme: 'roomTheme',
  ShopCategory.profileCard: 'profileCard',
  ShopCategory.specialId: 'specialId',
  ShopCategory.nameplate: 'nameplate',
};

_CoinPack _$CoinPackFromJson(Map<String, dynamic> json) => _CoinPack(
  id: json['id'] as String,
  coins: (json['coins'] as num).toInt(),
  priceLabel: json['priceLabel'] as String,
  bonusCoins: (json['bonusCoins'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$CoinPackToJson(_CoinPack instance) => <String, dynamic>{
  'id': instance.id,
  'coins': instance.coins,
  'priceLabel': instance.priceLabel,
  'bonusCoins': instance.bonusCoins,
};
