// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Moment _$MomentFromJson(Map<String, dynamic> json) => _Moment(
  id: json['id'] as String,
  author: MiniUser.fromJson(json['author'] as Map<String, dynamic>),
  text: json['text'] as String,
  timeLabel: json['timeLabel'] as String,
  imageUrl: json['imageUrl'] as String?,
  likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
  commentsCount: (json['commentsCount'] as num?)?.toInt() ?? 0,
  likedByMe: json['likedByMe'] as bool? ?? false,
);

Map<String, dynamic> _$MomentToJson(_Moment instance) => <String, dynamic>{
  'id': instance.id,
  'author': instance.author,
  'text': instance.text,
  'timeLabel': instance.timeLabel,
  'imageUrl': instance.imageUrl,
  'likesCount': instance.likesCount,
  'commentsCount': instance.commentsCount,
  'likedByMe': instance.likedByMe,
};

_MomentComment _$MomentCommentFromJson(Map<String, dynamic> json) =>
    _MomentComment(
      author: MiniUser.fromJson(json['author'] as Map<String, dynamic>),
      text: json['text'] as String,
      timeLabel: json['timeLabel'] as String,
    );

Map<String, dynamic> _$MomentCommentToJson(_MomentComment instance) =>
    <String, dynamic>{
      'author': instance.author,
      'text': instance.text,
      'timeLabel': instance.timeLabel,
    };
