// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'room.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Room {

/// Identifiant unique (affiché comme « ID » sur les cartes).
 String get id;/// Nom du salon (arabe le plus souvent).
 String get name;/// URL de couverture (repli gradient hors-ligne).
 String get coverUrl;/// Identifiant du propriétaire.
 String get ownerId;/// Code pays ISO (ex. `SA`).
 String get countryCode;/// Emoji drapeau (ex. `🇸🇦`).
 String get countryFlag;/// Tags affichés (agence, événement…).
 List<String> get tags;/// Catégorie (filtres).
 RoomCategory get category;/// Rang au classement (1/2/3) ou `null`.
 int? get rankBadge;/// Tier de prestige (cadre orné).
 RoomTier get tier;/// Nombre de participants présents.
 int get participantCount;/// Premiers auditeurs (pile d'avatars).
 List<MiniUser> get topListeners;/// Vrai si le salon est verrouillé (mot de passe).
 bool get isLocked;
/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RoomCopyWith<Room> get copyWith => _$RoomCopyWithImpl<Room>(this as Room, _$identity);

  /// Serializes this Room to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Room&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.countryFlag, countryFlag) || other.countryFlag == countryFlag)&&const DeepCollectionEquality().equals(other.tags, tags)&&(identical(other.category, category) || other.category == category)&&(identical(other.rankBadge, rankBadge) || other.rankBadge == rankBadge)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.participantCount, participantCount) || other.participantCount == participantCount)&&const DeepCollectionEquality().equals(other.topListeners, topListeners)&&(identical(other.isLocked, isLocked) || other.isLocked == isLocked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,coverUrl,ownerId,countryCode,countryFlag,const DeepCollectionEquality().hash(tags),category,rankBadge,tier,participantCount,const DeepCollectionEquality().hash(topListeners),isLocked);

@override
String toString() {
  return 'Room(id: $id, name: $name, coverUrl: $coverUrl, ownerId: $ownerId, countryCode: $countryCode, countryFlag: $countryFlag, tags: $tags, category: $category, rankBadge: $rankBadge, tier: $tier, participantCount: $participantCount, topListeners: $topListeners, isLocked: $isLocked)';
}


}

/// @nodoc
abstract mixin class $RoomCopyWith<$Res>  {
  factory $RoomCopyWith(Room value, $Res Function(Room) _then) = _$RoomCopyWithImpl;
@useResult
$Res call({
 String id, String name, String coverUrl, String ownerId, String countryCode, String countryFlag, List<String> tags, RoomCategory category, int? rankBadge, RoomTier tier, int participantCount, List<MiniUser> topListeners, bool isLocked
});




}
/// @nodoc
class _$RoomCopyWithImpl<$Res>
    implements $RoomCopyWith<$Res> {
  _$RoomCopyWithImpl(this._self, this._then);

  final Room _self;
  final $Res Function(Room) _then;

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? coverUrl = null,Object? ownerId = null,Object? countryCode = null,Object? countryFlag = null,Object? tags = null,Object? category = null,Object? rankBadge = freezed,Object? tier = null,Object? participantCount = null,Object? topListeners = null,Object? isLocked = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,coverUrl: null == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,countryCode: null == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String,countryFlag: null == countryFlag ? _self.countryFlag : countryFlag // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as RoomCategory,rankBadge: freezed == rankBadge ? _self.rankBadge : rankBadge // ignore: cast_nullable_to_non_nullable
as int?,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as RoomTier,participantCount: null == participantCount ? _self.participantCount : participantCount // ignore: cast_nullable_to_non_nullable
as int,topListeners: null == topListeners ? _self.topListeners : topListeners // ignore: cast_nullable_to_non_nullable
as List<MiniUser>,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Room].
extension RoomPatterns on Room {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Room value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Room() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Room value)  $default,){
final _that = this;
switch (_that) {
case _Room():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Room value)?  $default,){
final _that = this;
switch (_that) {
case _Room() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String coverUrl,  String ownerId,  String countryCode,  String countryFlag,  List<String> tags,  RoomCategory category,  int? rankBadge,  RoomTier tier,  int participantCount,  List<MiniUser> topListeners,  bool isLocked)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Room() when $default != null:
return $default(_that.id,_that.name,_that.coverUrl,_that.ownerId,_that.countryCode,_that.countryFlag,_that.tags,_that.category,_that.rankBadge,_that.tier,_that.participantCount,_that.topListeners,_that.isLocked);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String coverUrl,  String ownerId,  String countryCode,  String countryFlag,  List<String> tags,  RoomCategory category,  int? rankBadge,  RoomTier tier,  int participantCount,  List<MiniUser> topListeners,  bool isLocked)  $default,) {final _that = this;
switch (_that) {
case _Room():
return $default(_that.id,_that.name,_that.coverUrl,_that.ownerId,_that.countryCode,_that.countryFlag,_that.tags,_that.category,_that.rankBadge,_that.tier,_that.participantCount,_that.topListeners,_that.isLocked);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String coverUrl,  String ownerId,  String countryCode,  String countryFlag,  List<String> tags,  RoomCategory category,  int? rankBadge,  RoomTier tier,  int participantCount,  List<MiniUser> topListeners,  bool isLocked)?  $default,) {final _that = this;
switch (_that) {
case _Room() when $default != null:
return $default(_that.id,_that.name,_that.coverUrl,_that.ownerId,_that.countryCode,_that.countryFlag,_that.tags,_that.category,_that.rankBadge,_that.tier,_that.participantCount,_that.topListeners,_that.isLocked);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Room implements Room {
  const _Room({required this.id, required this.name, required this.coverUrl, required this.ownerId, required this.countryCode, required this.countryFlag, final  List<String> tags = const <String>[], this.category = RoomCategory.friends, this.rankBadge, this.tier = RoomTier.none, this.participantCount = 0, final  List<MiniUser> topListeners = const <MiniUser>[], this.isLocked = false}): _tags = tags,_topListeners = topListeners;
  factory _Room.fromJson(Map<String, dynamic> json) => _$RoomFromJson(json);

/// Identifiant unique (affiché comme « ID » sur les cartes).
@override final  String id;
/// Nom du salon (arabe le plus souvent).
@override final  String name;
/// URL de couverture (repli gradient hors-ligne).
@override final  String coverUrl;
/// Identifiant du propriétaire.
@override final  String ownerId;
/// Code pays ISO (ex. `SA`).
@override final  String countryCode;
/// Emoji drapeau (ex. `🇸🇦`).
@override final  String countryFlag;
/// Tags affichés (agence, événement…).
 final  List<String> _tags;
/// Tags affichés (agence, événement…).
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

/// Catégorie (filtres).
@override@JsonKey() final  RoomCategory category;
/// Rang au classement (1/2/3) ou `null`.
@override final  int? rankBadge;
/// Tier de prestige (cadre orné).
@override@JsonKey() final  RoomTier tier;
/// Nombre de participants présents.
@override@JsonKey() final  int participantCount;
/// Premiers auditeurs (pile d'avatars).
 final  List<MiniUser> _topListeners;
/// Premiers auditeurs (pile d'avatars).
@override@JsonKey() List<MiniUser> get topListeners {
  if (_topListeners is EqualUnmodifiableListView) return _topListeners;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topListeners);
}

/// Vrai si le salon est verrouillé (mot de passe).
@override@JsonKey() final  bool isLocked;

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RoomCopyWith<_Room> get copyWith => __$RoomCopyWithImpl<_Room>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RoomToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Room&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.countryFlag, countryFlag) || other.countryFlag == countryFlag)&&const DeepCollectionEquality().equals(other._tags, _tags)&&(identical(other.category, category) || other.category == category)&&(identical(other.rankBadge, rankBadge) || other.rankBadge == rankBadge)&&(identical(other.tier, tier) || other.tier == tier)&&(identical(other.participantCount, participantCount) || other.participantCount == participantCount)&&const DeepCollectionEquality().equals(other._topListeners, _topListeners)&&(identical(other.isLocked, isLocked) || other.isLocked == isLocked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,coverUrl,ownerId,countryCode,countryFlag,const DeepCollectionEquality().hash(_tags),category,rankBadge,tier,participantCount,const DeepCollectionEquality().hash(_topListeners),isLocked);

@override
String toString() {
  return 'Room(id: $id, name: $name, coverUrl: $coverUrl, ownerId: $ownerId, countryCode: $countryCode, countryFlag: $countryFlag, tags: $tags, category: $category, rankBadge: $rankBadge, tier: $tier, participantCount: $participantCount, topListeners: $topListeners, isLocked: $isLocked)';
}


}

/// @nodoc
abstract mixin class _$RoomCopyWith<$Res> implements $RoomCopyWith<$Res> {
  factory _$RoomCopyWith(_Room value, $Res Function(_Room) _then) = __$RoomCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String coverUrl, String ownerId, String countryCode, String countryFlag, List<String> tags, RoomCategory category, int? rankBadge, RoomTier tier, int participantCount, List<MiniUser> topListeners, bool isLocked
});




}
/// @nodoc
class __$RoomCopyWithImpl<$Res>
    implements _$RoomCopyWith<$Res> {
  __$RoomCopyWithImpl(this._self, this._then);

  final _Room _self;
  final $Res Function(_Room) _then;

/// Create a copy of Room
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? coverUrl = null,Object? ownerId = null,Object? countryCode = null,Object? countryFlag = null,Object? tags = null,Object? category = null,Object? rankBadge = freezed,Object? tier = null,Object? participantCount = null,Object? topListeners = null,Object? isLocked = null,}) {
  return _then(_Room(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,coverUrl: null == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,countryCode: null == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String,countryFlag: null == countryFlag ? _self.countryFlag : countryFlag // ignore: cast_nullable_to_non_nullable
as String,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as RoomCategory,rankBadge: freezed == rankBadge ? _self.rankBadge : rankBadge // ignore: cast_nullable_to_non_nullable
as int?,tier: null == tier ? _self.tier : tier // ignore: cast_nullable_to_non_nullable
as RoomTier,participantCount: null == participantCount ? _self.participantCount : participantCount // ignore: cast_nullable_to_non_nullable
as int,topListeners: null == topListeners ? _self._topListeners : topListeners // ignore: cast_nullable_to_non_nullable
as List<MiniUser>,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
