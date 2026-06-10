// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Conversation {

/// Identifiant unique.
 String get id;/// Interlocuteur.
 MiniUser get peer;/// Dernier message (aperçu).
 String get lastMessage;/// Libellé temporel mock.
 String get timeLabel;/// Messages non lus.
 int get unreadCount;/// Épinglée en haut.
 bool get isPinned;/// Interlocuteur en ligne.
 bool get isOnline;
/// Create a copy of Conversation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationCopyWith<Conversation> get copyWith => _$ConversationCopyWithImpl<Conversation>(this as Conversation, _$identity);

  /// Serializes this Conversation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Conversation&&(identical(other.id, id) || other.id == id)&&(identical(other.peer, peer) || other.peer == peer)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage)&&(identical(other.timeLabel, timeLabel) || other.timeLabel == timeLabel)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned)&&(identical(other.isOnline, isOnline) || other.isOnline == isOnline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,peer,lastMessage,timeLabel,unreadCount,isPinned,isOnline);

@override
String toString() {
  return 'Conversation(id: $id, peer: $peer, lastMessage: $lastMessage, timeLabel: $timeLabel, unreadCount: $unreadCount, isPinned: $isPinned, isOnline: $isOnline)';
}


}

/// @nodoc
abstract mixin class $ConversationCopyWith<$Res>  {
  factory $ConversationCopyWith(Conversation value, $Res Function(Conversation) _then) = _$ConversationCopyWithImpl;
@useResult
$Res call({
 String id, MiniUser peer, String lastMessage, String timeLabel, int unreadCount, bool isPinned, bool isOnline
});


$MiniUserCopyWith<$Res> get peer;

}
/// @nodoc
class _$ConversationCopyWithImpl<$Res>
    implements $ConversationCopyWith<$Res> {
  _$ConversationCopyWithImpl(this._self, this._then);

  final Conversation _self;
  final $Res Function(Conversation) _then;

/// Create a copy of Conversation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? peer = null,Object? lastMessage = null,Object? timeLabel = null,Object? unreadCount = null,Object? isPinned = null,Object? isOnline = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,peer: null == peer ? _self.peer : peer // ignore: cast_nullable_to_non_nullable
as MiniUser,lastMessage: null == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as String,timeLabel: null == timeLabel ? _self.timeLabel : timeLabel // ignore: cast_nullable_to_non_nullable
as String,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,isOnline: null == isOnline ? _self.isOnline : isOnline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of Conversation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MiniUserCopyWith<$Res> get peer {
  
  return $MiniUserCopyWith<$Res>(_self.peer, (value) {
    return _then(_self.copyWith(peer: value));
  });
}
}


/// Adds pattern-matching-related methods to [Conversation].
extension ConversationPatterns on Conversation {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Conversation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Conversation() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Conversation value)  $default,){
final _that = this;
switch (_that) {
case _Conversation():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Conversation value)?  $default,){
final _that = this;
switch (_that) {
case _Conversation() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  MiniUser peer,  String lastMessage,  String timeLabel,  int unreadCount,  bool isPinned,  bool isOnline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Conversation() when $default != null:
return $default(_that.id,_that.peer,_that.lastMessage,_that.timeLabel,_that.unreadCount,_that.isPinned,_that.isOnline);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  MiniUser peer,  String lastMessage,  String timeLabel,  int unreadCount,  bool isPinned,  bool isOnline)  $default,) {final _that = this;
switch (_that) {
case _Conversation():
return $default(_that.id,_that.peer,_that.lastMessage,_that.timeLabel,_that.unreadCount,_that.isPinned,_that.isOnline);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  MiniUser peer,  String lastMessage,  String timeLabel,  int unreadCount,  bool isPinned,  bool isOnline)?  $default,) {final _that = this;
switch (_that) {
case _Conversation() when $default != null:
return $default(_that.id,_that.peer,_that.lastMessage,_that.timeLabel,_that.unreadCount,_that.isPinned,_that.isOnline);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Conversation implements Conversation {
  const _Conversation({required this.id, required this.peer, required this.lastMessage, required this.timeLabel, this.unreadCount = 0, this.isPinned = false, this.isOnline = false});
  factory _Conversation.fromJson(Map<String, dynamic> json) => _$ConversationFromJson(json);

/// Identifiant unique.
@override final  String id;
/// Interlocuteur.
@override final  MiniUser peer;
/// Dernier message (aperçu).
@override final  String lastMessage;
/// Libellé temporel mock.
@override final  String timeLabel;
/// Messages non lus.
@override@JsonKey() final  int unreadCount;
/// Épinglée en haut.
@override@JsonKey() final  bool isPinned;
/// Interlocuteur en ligne.
@override@JsonKey() final  bool isOnline;

/// Create a copy of Conversation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationCopyWith<_Conversation> get copyWith => __$ConversationCopyWithImpl<_Conversation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConversationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Conversation&&(identical(other.id, id) || other.id == id)&&(identical(other.peer, peer) || other.peer == peer)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage)&&(identical(other.timeLabel, timeLabel) || other.timeLabel == timeLabel)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned)&&(identical(other.isOnline, isOnline) || other.isOnline == isOnline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,peer,lastMessage,timeLabel,unreadCount,isPinned,isOnline);

@override
String toString() {
  return 'Conversation(id: $id, peer: $peer, lastMessage: $lastMessage, timeLabel: $timeLabel, unreadCount: $unreadCount, isPinned: $isPinned, isOnline: $isOnline)';
}


}

/// @nodoc
abstract mixin class _$ConversationCopyWith<$Res> implements $ConversationCopyWith<$Res> {
  factory _$ConversationCopyWith(_Conversation value, $Res Function(_Conversation) _then) = __$ConversationCopyWithImpl;
@override @useResult
$Res call({
 String id, MiniUser peer, String lastMessage, String timeLabel, int unreadCount, bool isPinned, bool isOnline
});


@override $MiniUserCopyWith<$Res> get peer;

}
/// @nodoc
class __$ConversationCopyWithImpl<$Res>
    implements _$ConversationCopyWith<$Res> {
  __$ConversationCopyWithImpl(this._self, this._then);

  final _Conversation _self;
  final $Res Function(_Conversation) _then;

/// Create a copy of Conversation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? peer = null,Object? lastMessage = null,Object? timeLabel = null,Object? unreadCount = null,Object? isPinned = null,Object? isOnline = null,}) {
  return _then(_Conversation(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,peer: null == peer ? _self.peer : peer // ignore: cast_nullable_to_non_nullable
as MiniUser,lastMessage: null == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as String,timeLabel: null == timeLabel ? _self.timeLabel : timeLabel // ignore: cast_nullable_to_non_nullable
as String,unreadCount: null == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,isOnline: null == isOnline ? _self.isOnline : isOnline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Conversation
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MiniUserCopyWith<$Res> get peer {
  
  return $MiniUserCopyWith<$Res>(_self.peer, (value) {
    return _then(_self.copyWith(peer: value));
  });
}
}


/// @nodoc
mixin _$DmMessage {

/// Identifiant croissant.
 int get id;/// Envoyé par moi (vrai) ou l'interlocuteur (faux).
 bool get fromMe;/// Nature.
 DmType get type;/// Contenu texte (ou légende).
 String get text;/// Emoji du cadeau (type gift).
 String? get giftEmoji;/// Durée du vocal en secondes (type voice).
 int? get voiceSeconds;/// URL du fichier audio (type voice) — `null` en démo mock.
 String? get voiceUrl;/// URL d'image (type image).
 String? get imageUrl;/// Horodatage d'envoi (UTC). `null` en mock ancien → pas de date.
 DateTime? get createdAt;
/// Create a copy of DmMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DmMessageCopyWith<DmMessage> get copyWith => _$DmMessageCopyWithImpl<DmMessage>(this as DmMessage, _$identity);

  /// Serializes this DmMessage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DmMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.fromMe, fromMe) || other.fromMe == fromMe)&&(identical(other.type, type) || other.type == type)&&(identical(other.text, text) || other.text == text)&&(identical(other.giftEmoji, giftEmoji) || other.giftEmoji == giftEmoji)&&(identical(other.voiceSeconds, voiceSeconds) || other.voiceSeconds == voiceSeconds)&&(identical(other.voiceUrl, voiceUrl) || other.voiceUrl == voiceUrl)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,fromMe,type,text,giftEmoji,voiceSeconds,voiceUrl,imageUrl,createdAt);

@override
String toString() {
  return 'DmMessage(id: $id, fromMe: $fromMe, type: $type, text: $text, giftEmoji: $giftEmoji, voiceSeconds: $voiceSeconds, voiceUrl: $voiceUrl, imageUrl: $imageUrl, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $DmMessageCopyWith<$Res>  {
  factory $DmMessageCopyWith(DmMessage value, $Res Function(DmMessage) _then) = _$DmMessageCopyWithImpl;
@useResult
$Res call({
 int id, bool fromMe, DmType type, String text, String? giftEmoji, int? voiceSeconds, String? voiceUrl, String? imageUrl, DateTime? createdAt
});




}
/// @nodoc
class _$DmMessageCopyWithImpl<$Res>
    implements $DmMessageCopyWith<$Res> {
  _$DmMessageCopyWithImpl(this._self, this._then);

  final DmMessage _self;
  final $Res Function(DmMessage) _then;

/// Create a copy of DmMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fromMe = null,Object? type = null,Object? text = null,Object? giftEmoji = freezed,Object? voiceSeconds = freezed,Object? voiceUrl = freezed,Object? imageUrl = freezed,Object? createdAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fromMe: null == fromMe ? _self.fromMe : fromMe // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DmType,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,giftEmoji: freezed == giftEmoji ? _self.giftEmoji : giftEmoji // ignore: cast_nullable_to_non_nullable
as String?,voiceSeconds: freezed == voiceSeconds ? _self.voiceSeconds : voiceSeconds // ignore: cast_nullable_to_non_nullable
as int?,voiceUrl: freezed == voiceUrl ? _self.voiceUrl : voiceUrl // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [DmMessage].
extension DmMessagePatterns on DmMessage {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DmMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DmMessage() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DmMessage value)  $default,){
final _that = this;
switch (_that) {
case _DmMessage():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DmMessage value)?  $default,){
final _that = this;
switch (_that) {
case _DmMessage() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  bool fromMe,  DmType type,  String text,  String? giftEmoji,  int? voiceSeconds,  String? voiceUrl,  String? imageUrl,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DmMessage() when $default != null:
return $default(_that.id,_that.fromMe,_that.type,_that.text,_that.giftEmoji,_that.voiceSeconds,_that.voiceUrl,_that.imageUrl,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  bool fromMe,  DmType type,  String text,  String? giftEmoji,  int? voiceSeconds,  String? voiceUrl,  String? imageUrl,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _DmMessage():
return $default(_that.id,_that.fromMe,_that.type,_that.text,_that.giftEmoji,_that.voiceSeconds,_that.voiceUrl,_that.imageUrl,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  bool fromMe,  DmType type,  String text,  String? giftEmoji,  int? voiceSeconds,  String? voiceUrl,  String? imageUrl,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _DmMessage() when $default != null:
return $default(_that.id,_that.fromMe,_that.type,_that.text,_that.giftEmoji,_that.voiceSeconds,_that.voiceUrl,_that.imageUrl,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DmMessage implements DmMessage {
  const _DmMessage({required this.id, required this.fromMe, required this.type, required this.text, this.giftEmoji, this.voiceSeconds, this.voiceUrl, this.imageUrl, this.createdAt});
  factory _DmMessage.fromJson(Map<String, dynamic> json) => _$DmMessageFromJson(json);

/// Identifiant croissant.
@override final  int id;
/// Envoyé par moi (vrai) ou l'interlocuteur (faux).
@override final  bool fromMe;
/// Nature.
@override final  DmType type;
/// Contenu texte (ou légende).
@override final  String text;
/// Emoji du cadeau (type gift).
@override final  String? giftEmoji;
/// Durée du vocal en secondes (type voice).
@override final  int? voiceSeconds;
/// URL du fichier audio (type voice) — `null` en démo mock.
@override final  String? voiceUrl;
/// URL d'image (type image).
@override final  String? imageUrl;
/// Horodatage d'envoi (UTC). `null` en mock ancien → pas de date.
@override final  DateTime? createdAt;

/// Create a copy of DmMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DmMessageCopyWith<_DmMessage> get copyWith => __$DmMessageCopyWithImpl<_DmMessage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DmMessageToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DmMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.fromMe, fromMe) || other.fromMe == fromMe)&&(identical(other.type, type) || other.type == type)&&(identical(other.text, text) || other.text == text)&&(identical(other.giftEmoji, giftEmoji) || other.giftEmoji == giftEmoji)&&(identical(other.voiceSeconds, voiceSeconds) || other.voiceSeconds == voiceSeconds)&&(identical(other.voiceUrl, voiceUrl) || other.voiceUrl == voiceUrl)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,fromMe,type,text,giftEmoji,voiceSeconds,voiceUrl,imageUrl,createdAt);

@override
String toString() {
  return 'DmMessage(id: $id, fromMe: $fromMe, type: $type, text: $text, giftEmoji: $giftEmoji, voiceSeconds: $voiceSeconds, voiceUrl: $voiceUrl, imageUrl: $imageUrl, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$DmMessageCopyWith<$Res> implements $DmMessageCopyWith<$Res> {
  factory _$DmMessageCopyWith(_DmMessage value, $Res Function(_DmMessage) _then) = __$DmMessageCopyWithImpl;
@override @useResult
$Res call({
 int id, bool fromMe, DmType type, String text, String? giftEmoji, int? voiceSeconds, String? voiceUrl, String? imageUrl, DateTime? createdAt
});




}
/// @nodoc
class __$DmMessageCopyWithImpl<$Res>
    implements _$DmMessageCopyWith<$Res> {
  __$DmMessageCopyWithImpl(this._self, this._then);

  final _DmMessage _self;
  final $Res Function(_DmMessage) _then;

/// Create a copy of DmMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromMe = null,Object? type = null,Object? text = null,Object? giftEmoji = freezed,Object? voiceSeconds = freezed,Object? voiceUrl = freezed,Object? imageUrl = freezed,Object? createdAt = freezed,}) {
  return _then(_DmMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,fromMe: null == fromMe ? _self.fromMe : fromMe // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as DmType,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,giftEmoji: freezed == giftEmoji ? _self.giftEmoji : giftEmoji // ignore: cast_nullable_to_non_nullable
as String?,voiceSeconds: freezed == voiceSeconds ? _self.voiceSeconds : voiceSeconds // ignore: cast_nullable_to_non_nullable
as int?,voiceUrl: freezed == voiceUrl ? _self.voiceUrl : voiceUrl // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
