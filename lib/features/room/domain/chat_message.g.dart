// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChatMessage _$ChatMessageFromJson(Map<String, dynamic> json) => _ChatMessage(
  id: (json['id'] as num).toInt(),
  type: $enumDecode(_$ChatMessageTypeEnumMap, json['type']),
  text: json['text'] as String,
  senderName: json['senderName'] as String?,
  vipLevel: (json['vipLevel'] as num?)?.toInt(),
  giftEmoji: json['giftEmoji'] as String?,
  giftQty: (json['giftQty'] as num?)?.toInt(),
);

Map<String, dynamic> _$ChatMessageToJson(_ChatMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$ChatMessageTypeEnumMap[instance.type]!,
      'text': instance.text,
      'senderName': instance.senderName,
      'vipLevel': instance.vipLevel,
      'giftEmoji': instance.giftEmoji,
      'giftQty': instance.giftQty,
    };

const _$ChatMessageTypeEnumMap = {
  ChatMessageType.text: 'text',
  ChatMessageType.system: 'system',
  ChatMessageType.gift: 'gift',
};
