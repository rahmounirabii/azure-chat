// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChatMessage {

/// Identifiant unique (ordre d'arrivée).
 int get id;/// Nature du message.
 ChatMessageType get type;/// Texte principal (contenu, ou phrase système).
 String get text;/// Pseudo de l'émetteur (`null` pour les messages système).
 String? get senderName;/// Palier VIP de l'émetteur (badge devant le pseudo).
 int? get vipLevel;/// Emoji du cadeau (messages de type [ChatMessageType.gift]).
 String? get giftEmoji;/// Quantité du cadeau.
 int? get giftQty;
/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<ChatMessage> get copyWith => _$ChatMessageCopyWithImpl<ChatMessage>(this as ChatMessage, _$identity);

  /// Serializes this ChatMessage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.text, text) || other.text == text)&&(identical(other.senderName, senderName) || other.senderName == senderName)&&(identical(other.vipLevel, vipLevel) || other.vipLevel == vipLevel)&&(identical(other.giftEmoji, giftEmoji) || other.giftEmoji == giftEmoji)&&(identical(other.giftQty, giftQty) || other.giftQty == giftQty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,text,senderName,vipLevel,giftEmoji,giftQty);

@override
String toString() {
  return 'ChatMessage(id: $id, type: $type, text: $text, senderName: $senderName, vipLevel: $vipLevel, giftEmoji: $giftEmoji, giftQty: $giftQty)';
}


}

/// @nodoc
abstract mixin class $ChatMessageCopyWith<$Res>  {
  factory $ChatMessageCopyWith(ChatMessage value, $Res Function(ChatMessage) _then) = _$ChatMessageCopyWithImpl;
@useResult
$Res call({
 int id, ChatMessageType type, String text, String? senderName, int? vipLevel, String? giftEmoji, int? giftQty
});




}
/// @nodoc
class _$ChatMessageCopyWithImpl<$Res>
    implements $ChatMessageCopyWith<$Res> {
  _$ChatMessageCopyWithImpl(this._self, this._then);

  final ChatMessage _self;
  final $Res Function(ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? type = null,Object? text = null,Object? senderName = freezed,Object? vipLevel = freezed,Object? giftEmoji = freezed,Object? giftQty = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ChatMessageType,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,senderName: freezed == senderName ? _self.senderName : senderName // ignore: cast_nullable_to_non_nullable
as String?,vipLevel: freezed == vipLevel ? _self.vipLevel : vipLevel // ignore: cast_nullable_to_non_nullable
as int?,giftEmoji: freezed == giftEmoji ? _self.giftEmoji : giftEmoji // ignore: cast_nullable_to_non_nullable
as String?,giftQty: freezed == giftQty ? _self.giftQty : giftQty // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatMessage].
extension ChatMessagePatterns on ChatMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessage value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessage value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  ChatMessageType type,  String text,  String? senderName,  int? vipLevel,  String? giftEmoji,  int? giftQty)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.id,_that.type,_that.text,_that.senderName,_that.vipLevel,_that.giftEmoji,_that.giftQty);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  ChatMessageType type,  String text,  String? senderName,  int? vipLevel,  String? giftEmoji,  int? giftQty)  $default,) {final _that = this;
switch (_that) {
case _ChatMessage():
return $default(_that.id,_that.type,_that.text,_that.senderName,_that.vipLevel,_that.giftEmoji,_that.giftQty);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  ChatMessageType type,  String text,  String? senderName,  int? vipLevel,  String? giftEmoji,  int? giftQty)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.id,_that.type,_that.text,_that.senderName,_that.vipLevel,_that.giftEmoji,_that.giftQty);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChatMessage implements ChatMessage {
  const _ChatMessage({required this.id, required this.type, required this.text, this.senderName, this.vipLevel, this.giftEmoji, this.giftQty});
  factory _ChatMessage.fromJson(Map<String, dynamic> json) => _$ChatMessageFromJson(json);

/// Identifiant unique (ordre d'arrivée).
@override final  int id;
/// Nature du message.
@override final  ChatMessageType type;
/// Texte principal (contenu, ou phrase système).
@override final  String text;
/// Pseudo de l'émetteur (`null` pour les messages système).
@override final  String? senderName;
/// Palier VIP de l'émetteur (badge devant le pseudo).
@override final  int? vipLevel;
/// Emoji du cadeau (messages de type [ChatMessageType.gift]).
@override final  String? giftEmoji;
/// Quantité du cadeau.
@override final  int? giftQty;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageCopyWith<_ChatMessage> get copyWith => __$ChatMessageCopyWithImpl<_ChatMessage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChatMessageToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.type, type) || other.type == type)&&(identical(other.text, text) || other.text == text)&&(identical(other.senderName, senderName) || other.senderName == senderName)&&(identical(other.vipLevel, vipLevel) || other.vipLevel == vipLevel)&&(identical(other.giftEmoji, giftEmoji) || other.giftEmoji == giftEmoji)&&(identical(other.giftQty, giftQty) || other.giftQty == giftQty));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,type,text,senderName,vipLevel,giftEmoji,giftQty);

@override
String toString() {
  return 'ChatMessage(id: $id, type: $type, text: $text, senderName: $senderName, vipLevel: $vipLevel, giftEmoji: $giftEmoji, giftQty: $giftQty)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageCopyWith<$Res> implements $ChatMessageCopyWith<$Res> {
  factory _$ChatMessageCopyWith(_ChatMessage value, $Res Function(_ChatMessage) _then) = __$ChatMessageCopyWithImpl;
@override @useResult
$Res call({
 int id, ChatMessageType type, String text, String? senderName, int? vipLevel, String? giftEmoji, int? giftQty
});




}
/// @nodoc
class __$ChatMessageCopyWithImpl<$Res>
    implements _$ChatMessageCopyWith<$Res> {
  __$ChatMessageCopyWithImpl(this._self, this._then);

  final _ChatMessage _self;
  final $Res Function(_ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? type = null,Object? text = null,Object? senderName = freezed,Object? vipLevel = freezed,Object? giftEmoji = freezed,Object? giftQty = freezed,}) {
  return _then(_ChatMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ChatMessageType,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,senderName: freezed == senderName ? _self.senderName : senderName // ignore: cast_nullable_to_non_nullable
as String?,vipLevel: freezed == vipLevel ? _self.vipLevel : vipLevel // ignore: cast_nullable_to_non_nullable
as int?,giftEmoji: freezed == giftEmoji ? _self.giftEmoji : giftEmoji // ignore: cast_nullable_to_non_nullable
as String?,giftQty: freezed == giftQty ? _self.giftQty : giftQty // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
