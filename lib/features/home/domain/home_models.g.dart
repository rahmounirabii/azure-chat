// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RankingSummary _$RankingSummaryFromJson(Map<String, dynamic> json) =>
    _RankingSummary(
      type: $enumDecode(_$RankingTypeEnumMap, json['type']),
      topUsers: (json['topUsers'] as List<dynamic>)
          .map((e) => MiniUser.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$RankingSummaryToJson(_RankingSummary instance) =>
    <String, dynamic>{
      'type': _$RankingTypeEnumMap[instance.type]!,
      'topUsers': instance.topUsers,
    };

const _$RankingTypeEnumMap = {
  RankingType.cp: 'cp',
  RankingType.club: 'club',
  RankingType.wealth: 'wealth',
};

_HomeBanner _$HomeBannerFromJson(Map<String, dynamic> json) => _HomeBanner(
  id: json['id'] as String,
  title: json['title'] as String,
  emoji: json['emoji'] as String,
  subtitle: json['subtitle'] as String?,
);

Map<String, dynamic> _$HomeBannerToJson(_HomeBanner instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'emoji': instance.emoji,
      'subtitle': instance.subtitle,
    };
