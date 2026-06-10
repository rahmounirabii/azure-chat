// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'conversation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Conversation _$ConversationFromJson(Map<String, dynamic> json) =>
    _Conversation(
      id: json['id'] as String,
      peer: MiniUser.fromJson(json['peer'] as Map<String, dynamic>),
      lastMessage: json['lastMessage'] as String,
      timeLabel: json['timeLabel'] as String,
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
      isPinned: json['isPinned'] as bool? ?? false,
      isOnline: json['isOnline'] as bool? ?? false,
    );

Map<String, dynamic> _$ConversationToJson(_Conversation instance) =>
    <String, dynamic>{
      'id': instance.id,
      'peer': instance.peer,
      'lastMessage': instance.lastMessage,
      'timeLabel': instance.timeLabel,
      'unreadCount': instance.unreadCount,
      'isPinned': instance.isPinned,
      'isOnline': instance.isOnline,
    };

_DmMessage _$DmMessageFromJson(Map<String, dynamic> json) => _DmMessage(
  id: (json['id'] as num).toInt(),
  fromMe: json['fromMe'] as bool,
  type: $enumDecode(_$DmTypeEnumMap, json['type']),
  text: json['text'] as String,
  giftEmoji: json['giftEmoji'] as String?,
  voiceSeconds: (json['voiceSeconds'] as num?)?.toInt(),
  voiceUrl: json['voiceUrl'] as String?,
  imageUrl: json['imageUrl'] as String?,
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$DmMessageToJson(_DmMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'fromMe': instance.fromMe,
      'type': _$DmTypeEnumMap[instance.type]!,
      'text': instance.text,
      'giftEmoji': instance.giftEmoji,
      'voiceSeconds': instance.voiceSeconds,
      'voiceUrl': instance.voiceUrl,
      'imageUrl': instance.imageUrl,
      'createdAt': instance.createdAt?.toIso8601String(),
    };

const _$DmTypeEnumMap = {
  DmType.text: 'text',
  DmType.voice: 'voice',
  DmType.image: 'image',
  DmType.gift: 'gift',
};
