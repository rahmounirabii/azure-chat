// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GiftWallEntry {

/// Emoji du cadeau.
 String get emoji;/// Quantité reçue.
 int get count;
/// Create a copy of GiftWallEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GiftWallEntryCopyWith<GiftWallEntry> get copyWith => _$GiftWallEntryCopyWithImpl<GiftWallEntry>(this as GiftWallEntry, _$identity);

  /// Serializes this GiftWallEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GiftWallEntry&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,emoji,count);

@override
String toString() {
  return 'GiftWallEntry(emoji: $emoji, count: $count)';
}


}

/// @nodoc
abstract mixin class $GiftWallEntryCopyWith<$Res>  {
  factory $GiftWallEntryCopyWith(GiftWallEntry value, $Res Function(GiftWallEntry) _then) = _$GiftWallEntryCopyWithImpl;
@useResult
$Res call({
 String emoji, int count
});




}
/// @nodoc
class _$GiftWallEntryCopyWithImpl<$Res>
    implements $GiftWallEntryCopyWith<$Res> {
  _$GiftWallEntryCopyWithImpl(this._self, this._then);

  final GiftWallEntry _self;
  final $Res Function(GiftWallEntry) _then;

/// Create a copy of GiftWallEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? emoji = null,Object? count = null,}) {
  return _then(_self.copyWith(
emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [GiftWallEntry].
extension GiftWallEntryPatterns on GiftWallEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GiftWallEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GiftWallEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GiftWallEntry value)  $default,){
final _that = this;
switch (_that) {
case _GiftWallEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GiftWallEntry value)?  $default,){
final _that = this;
switch (_that) {
case _GiftWallEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String emoji,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GiftWallEntry() when $default != null:
return $default(_that.emoji,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String emoji,  int count)  $default,) {final _that = this;
switch (_that) {
case _GiftWallEntry():
return $default(_that.emoji,_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String emoji,  int count)?  $default,) {final _that = this;
switch (_that) {
case _GiftWallEntry() when $default != null:
return $default(_that.emoji,_that.count);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GiftWallEntry implements GiftWallEntry {
  const _GiftWallEntry({required this.emoji, required this.count});
  factory _GiftWallEntry.fromJson(Map<String, dynamic> json) => _$GiftWallEntryFromJson(json);

/// Emoji du cadeau.
@override final  String emoji;
/// Quantité reçue.
@override final  int count;

/// Create a copy of GiftWallEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GiftWallEntryCopyWith<_GiftWallEntry> get copyWith => __$GiftWallEntryCopyWithImpl<_GiftWallEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GiftWallEntryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GiftWallEntry&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,emoji,count);

@override
String toString() {
  return 'GiftWallEntry(emoji: $emoji, count: $count)';
}


}

/// @nodoc
abstract mixin class _$GiftWallEntryCopyWith<$Res> implements $GiftWallEntryCopyWith<$Res> {
  factory _$GiftWallEntryCopyWith(_GiftWallEntry value, $Res Function(_GiftWallEntry) _then) = __$GiftWallEntryCopyWithImpl;
@override @useResult
$Res call({
 String emoji, int count
});




}
/// @nodoc
class __$GiftWallEntryCopyWithImpl<$Res>
    implements _$GiftWallEntryCopyWith<$Res> {
  __$GiftWallEntryCopyWithImpl(this._self, this._then);

  final _GiftWallEntry _self;
  final $Res Function(_GiftWallEntry) _then;

/// Create a copy of GiftWallEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? emoji = null,Object? count = null,}) {
  return _then(_GiftWallEntry(
emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Medal {

/// Emoji de la médaille.
 String get emoji;/// Nom (arabe).
 String get name;/// Vrai si débloquée.
 bool get unlocked;
/// Create a copy of Medal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MedalCopyWith<Medal> get copyWith => _$MedalCopyWithImpl<Medal>(this as Medal, _$identity);

  /// Serializes this Medal to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Medal&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.name, name) || other.name == name)&&(identical(other.unlocked, unlocked) || other.unlocked == unlocked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,emoji,name,unlocked);

@override
String toString() {
  return 'Medal(emoji: $emoji, name: $name, unlocked: $unlocked)';
}


}

/// @nodoc
abstract mixin class $MedalCopyWith<$Res>  {
  factory $MedalCopyWith(Medal value, $Res Function(Medal) _then) = _$MedalCopyWithImpl;
@useResult
$Res call({
 String emoji, String name, bool unlocked
});




}
/// @nodoc
class _$MedalCopyWithImpl<$Res>
    implements $MedalCopyWith<$Res> {
  _$MedalCopyWithImpl(this._self, this._then);

  final Medal _self;
  final $Res Function(Medal) _then;

/// Create a copy of Medal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? emoji = null,Object? name = null,Object? unlocked = null,}) {
  return _then(_self.copyWith(
emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,unlocked: null == unlocked ? _self.unlocked : unlocked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Medal].
extension MedalPatterns on Medal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Medal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Medal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Medal value)  $default,){
final _that = this;
switch (_that) {
case _Medal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Medal value)?  $default,){
final _that = this;
switch (_that) {
case _Medal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String emoji,  String name,  bool unlocked)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Medal() when $default != null:
return $default(_that.emoji,_that.name,_that.unlocked);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String emoji,  String name,  bool unlocked)  $default,) {final _that = this;
switch (_that) {
case _Medal():
return $default(_that.emoji,_that.name,_that.unlocked);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String emoji,  String name,  bool unlocked)?  $default,) {final _that = this;
switch (_that) {
case _Medal() when $default != null:
return $default(_that.emoji,_that.name,_that.unlocked);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Medal implements Medal {
  const _Medal({required this.emoji, required this.name, required this.unlocked});
  factory _Medal.fromJson(Map<String, dynamic> json) => _$MedalFromJson(json);

/// Emoji de la médaille.
@override final  String emoji;
/// Nom (arabe).
@override final  String name;
/// Vrai si débloquée.
@override final  bool unlocked;

/// Create a copy of Medal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MedalCopyWith<_Medal> get copyWith => __$MedalCopyWithImpl<_Medal>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MedalToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Medal&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.name, name) || other.name == name)&&(identical(other.unlocked, unlocked) || other.unlocked == unlocked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,emoji,name,unlocked);

@override
String toString() {
  return 'Medal(emoji: $emoji, name: $name, unlocked: $unlocked)';
}


}

/// @nodoc
abstract mixin class _$MedalCopyWith<$Res> implements $MedalCopyWith<$Res> {
  factory _$MedalCopyWith(_Medal value, $Res Function(_Medal) _then) = __$MedalCopyWithImpl;
@override @useResult
$Res call({
 String emoji, String name, bool unlocked
});




}
/// @nodoc
class __$MedalCopyWithImpl<$Res>
    implements _$MedalCopyWith<$Res> {
  __$MedalCopyWithImpl(this._self, this._then);

  final _Medal _self;
  final $Res Function(_Medal) _then;

/// Create a copy of Medal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? emoji = null,Object? name = null,Object? unlocked = null,}) {
  return _then(_Medal(
emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,unlocked: null == unlocked ? _self.unlocked : unlocked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$UserProfile {

/// Identifiant affiché (« ID »).
 String get id;/// Pseudo.
 String get name;/// Initiales de repli.
 String get initials;/// Bio courte.
 String get bio;/// Drapeau emoji.
 String get countryFlag;/// Homme (vrai) / femme (faux).
 bool get isMale;/// Âge affiché.
 int get age;/// Palier VIP (0 = aucun).
 int get vipLevel;/// Niveau de richesse.
 int get wealthLevel;/// Niveau de charme.
 int get charmLevel;/// Compteurs sociaux.
 int get fansCount;/// Suivis.
 int get followingCount;/// Amis.
 int get friendsCount;/// Visiteurs du profil.
 int get visitorsCount;/// URL d'avatar optionnelle.
 String? get avatarUrl;/// Partenaire CP (`null` = célibataire).
 MiniUser? get cpPartner;/// Niveau du couple CP.
 int get cpLevel;/// Mur de cadeaux reçus.
 List<GiftWallEntry> get giftWall;/// Médailles (débloquées ou non).
 List<Medal> get medals;
/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileCopyWith<UserProfile> get copyWith => _$UserProfileCopyWithImpl<UserProfile>(this as UserProfile, _$identity);

  /// Serializes this UserProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.countryFlag, countryFlag) || other.countryFlag == countryFlag)&&(identical(other.isMale, isMale) || other.isMale == isMale)&&(identical(other.age, age) || other.age == age)&&(identical(other.vipLevel, vipLevel) || other.vipLevel == vipLevel)&&(identical(other.wealthLevel, wealthLevel) || other.wealthLevel == wealthLevel)&&(identical(other.charmLevel, charmLevel) || other.charmLevel == charmLevel)&&(identical(other.fansCount, fansCount) || other.fansCount == fansCount)&&(identical(other.followingCount, followingCount) || other.followingCount == followingCount)&&(identical(other.friendsCount, friendsCount) || other.friendsCount == friendsCount)&&(identical(other.visitorsCount, visitorsCount) || other.visitorsCount == visitorsCount)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.cpPartner, cpPartner) || other.cpPartner == cpPartner)&&(identical(other.cpLevel, cpLevel) || other.cpLevel == cpLevel)&&const DeepCollectionEquality().equals(other.giftWall, giftWall)&&const DeepCollectionEquality().equals(other.medals, medals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,name,initials,bio,countryFlag,isMale,age,vipLevel,wealthLevel,charmLevel,fansCount,followingCount,friendsCount,visitorsCount,avatarUrl,cpPartner,cpLevel,const DeepCollectionEquality().hash(giftWall),const DeepCollectionEquality().hash(medals)]);

@override
String toString() {
  return 'UserProfile(id: $id, name: $name, initials: $initials, bio: $bio, countryFlag: $countryFlag, isMale: $isMale, age: $age, vipLevel: $vipLevel, wealthLevel: $wealthLevel, charmLevel: $charmLevel, fansCount: $fansCount, followingCount: $followingCount, friendsCount: $friendsCount, visitorsCount: $visitorsCount, avatarUrl: $avatarUrl, cpPartner: $cpPartner, cpLevel: $cpLevel, giftWall: $giftWall, medals: $medals)';
}


}

/// @nodoc
abstract mixin class $UserProfileCopyWith<$Res>  {
  factory $UserProfileCopyWith(UserProfile value, $Res Function(UserProfile) _then) = _$UserProfileCopyWithImpl;
@useResult
$Res call({
 String id, String name, String initials, String bio, String countryFlag, bool isMale, int age, int vipLevel, int wealthLevel, int charmLevel, int fansCount, int followingCount, int friendsCount, int visitorsCount, String? avatarUrl, MiniUser? cpPartner, int cpLevel, List<GiftWallEntry> giftWall, List<Medal> medals
});


$MiniUserCopyWith<$Res>? get cpPartner;

}
/// @nodoc
class _$UserProfileCopyWithImpl<$Res>
    implements $UserProfileCopyWith<$Res> {
  _$UserProfileCopyWithImpl(this._self, this._then);

  final UserProfile _self;
  final $Res Function(UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? initials = null,Object? bio = null,Object? countryFlag = null,Object? isMale = null,Object? age = null,Object? vipLevel = null,Object? wealthLevel = null,Object? charmLevel = null,Object? fansCount = null,Object? followingCount = null,Object? friendsCount = null,Object? visitorsCount = null,Object? avatarUrl = freezed,Object? cpPartner = freezed,Object? cpLevel = null,Object? giftWall = null,Object? medals = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,bio: null == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String,countryFlag: null == countryFlag ? _self.countryFlag : countryFlag // ignore: cast_nullable_to_non_nullable
as String,isMale: null == isMale ? _self.isMale : isMale // ignore: cast_nullable_to_non_nullable
as bool,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int,vipLevel: null == vipLevel ? _self.vipLevel : vipLevel // ignore: cast_nullable_to_non_nullable
as int,wealthLevel: null == wealthLevel ? _self.wealthLevel : wealthLevel // ignore: cast_nullable_to_non_nullable
as int,charmLevel: null == charmLevel ? _self.charmLevel : charmLevel // ignore: cast_nullable_to_non_nullable
as int,fansCount: null == fansCount ? _self.fansCount : fansCount // ignore: cast_nullable_to_non_nullable
as int,followingCount: null == followingCount ? _self.followingCount : followingCount // ignore: cast_nullable_to_non_nullable
as int,friendsCount: null == friendsCount ? _self.friendsCount : friendsCount // ignore: cast_nullable_to_non_nullable
as int,visitorsCount: null == visitorsCount ? _self.visitorsCount : visitorsCount // ignore: cast_nullable_to_non_nullable
as int,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,cpPartner: freezed == cpPartner ? _self.cpPartner : cpPartner // ignore: cast_nullable_to_non_nullable
as MiniUser?,cpLevel: null == cpLevel ? _self.cpLevel : cpLevel // ignore: cast_nullable_to_non_nullable
as int,giftWall: null == giftWall ? _self.giftWall : giftWall // ignore: cast_nullable_to_non_nullable
as List<GiftWallEntry>,medals: null == medals ? _self.medals : medals // ignore: cast_nullable_to_non_nullable
as List<Medal>,
  ));
}
/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MiniUserCopyWith<$Res>? get cpPartner {
    if (_self.cpPartner == null) {
    return null;
  }

  return $MiniUserCopyWith<$Res>(_self.cpPartner!, (value) {
    return _then(_self.copyWith(cpPartner: value));
  });
}
}


/// Adds pattern-matching-related methods to [UserProfile].
extension UserProfilePatterns on UserProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserProfile value)  $default,){
final _that = this;
switch (_that) {
case _UserProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserProfile value)?  $default,){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String initials,  String bio,  String countryFlag,  bool isMale,  int age,  int vipLevel,  int wealthLevel,  int charmLevel,  int fansCount,  int followingCount,  int friendsCount,  int visitorsCount,  String? avatarUrl,  MiniUser? cpPartner,  int cpLevel,  List<GiftWallEntry> giftWall,  List<Medal> medals)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.id,_that.name,_that.initials,_that.bio,_that.countryFlag,_that.isMale,_that.age,_that.vipLevel,_that.wealthLevel,_that.charmLevel,_that.fansCount,_that.followingCount,_that.friendsCount,_that.visitorsCount,_that.avatarUrl,_that.cpPartner,_that.cpLevel,_that.giftWall,_that.medals);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String initials,  String bio,  String countryFlag,  bool isMale,  int age,  int vipLevel,  int wealthLevel,  int charmLevel,  int fansCount,  int followingCount,  int friendsCount,  int visitorsCount,  String? avatarUrl,  MiniUser? cpPartner,  int cpLevel,  List<GiftWallEntry> giftWall,  List<Medal> medals)  $default,) {final _that = this;
switch (_that) {
case _UserProfile():
return $default(_that.id,_that.name,_that.initials,_that.bio,_that.countryFlag,_that.isMale,_that.age,_that.vipLevel,_that.wealthLevel,_that.charmLevel,_that.fansCount,_that.followingCount,_that.friendsCount,_that.visitorsCount,_that.avatarUrl,_that.cpPartner,_that.cpLevel,_that.giftWall,_that.medals);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String initials,  String bio,  String countryFlag,  bool isMale,  int age,  int vipLevel,  int wealthLevel,  int charmLevel,  int fansCount,  int followingCount,  int friendsCount,  int visitorsCount,  String? avatarUrl,  MiniUser? cpPartner,  int cpLevel,  List<GiftWallEntry> giftWall,  List<Medal> medals)?  $default,) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.id,_that.name,_that.initials,_that.bio,_that.countryFlag,_that.isMale,_that.age,_that.vipLevel,_that.wealthLevel,_that.charmLevel,_that.fansCount,_that.followingCount,_that.friendsCount,_that.visitorsCount,_that.avatarUrl,_that.cpPartner,_that.cpLevel,_that.giftWall,_that.medals);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserProfile implements UserProfile {
  const _UserProfile({required this.id, required this.name, required this.initials, required this.bio, required this.countryFlag, required this.isMale, required this.age, required this.vipLevel, required this.wealthLevel, required this.charmLevel, required this.fansCount, required this.followingCount, required this.friendsCount, required this.visitorsCount, this.avatarUrl, this.cpPartner, this.cpLevel = 0, final  List<GiftWallEntry> giftWall = const <GiftWallEntry>[], final  List<Medal> medals = const <Medal>[]}): _giftWall = giftWall,_medals = medals;
  factory _UserProfile.fromJson(Map<String, dynamic> json) => _$UserProfileFromJson(json);

/// Identifiant affiché (« ID »).
@override final  String id;
/// Pseudo.
@override final  String name;
/// Initiales de repli.
@override final  String initials;
/// Bio courte.
@override final  String bio;
/// Drapeau emoji.
@override final  String countryFlag;
/// Homme (vrai) / femme (faux).
@override final  bool isMale;
/// Âge affiché.
@override final  int age;
/// Palier VIP (0 = aucun).
@override final  int vipLevel;
/// Niveau de richesse.
@override final  int wealthLevel;
/// Niveau de charme.
@override final  int charmLevel;
/// Compteurs sociaux.
@override final  int fansCount;
/// Suivis.
@override final  int followingCount;
/// Amis.
@override final  int friendsCount;
/// Visiteurs du profil.
@override final  int visitorsCount;
/// URL d'avatar optionnelle.
@override final  String? avatarUrl;
/// Partenaire CP (`null` = célibataire).
@override final  MiniUser? cpPartner;
/// Niveau du couple CP.
@override@JsonKey() final  int cpLevel;
/// Mur de cadeaux reçus.
 final  List<GiftWallEntry> _giftWall;
/// Mur de cadeaux reçus.
@override@JsonKey() List<GiftWallEntry> get giftWall {
  if (_giftWall is EqualUnmodifiableListView) return _giftWall;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_giftWall);
}

/// Médailles (débloquées ou non).
 final  List<Medal> _medals;
/// Médailles (débloquées ou non).
@override@JsonKey() List<Medal> get medals {
  if (_medals is EqualUnmodifiableListView) return _medals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_medals);
}


/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserProfileCopyWith<_UserProfile> get copyWith => __$UserProfileCopyWithImpl<_UserProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserProfileToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.countryFlag, countryFlag) || other.countryFlag == countryFlag)&&(identical(other.isMale, isMale) || other.isMale == isMale)&&(identical(other.age, age) || other.age == age)&&(identical(other.vipLevel, vipLevel) || other.vipLevel == vipLevel)&&(identical(other.wealthLevel, wealthLevel) || other.wealthLevel == wealthLevel)&&(identical(other.charmLevel, charmLevel) || other.charmLevel == charmLevel)&&(identical(other.fansCount, fansCount) || other.fansCount == fansCount)&&(identical(other.followingCount, followingCount) || other.followingCount == followingCount)&&(identical(other.friendsCount, friendsCount) || other.friendsCount == friendsCount)&&(identical(other.visitorsCount, visitorsCount) || other.visitorsCount == visitorsCount)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.cpPartner, cpPartner) || other.cpPartner == cpPartner)&&(identical(other.cpLevel, cpLevel) || other.cpLevel == cpLevel)&&const DeepCollectionEquality().equals(other._giftWall, _giftWall)&&const DeepCollectionEquality().equals(other._medals, _medals));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,name,initials,bio,countryFlag,isMale,age,vipLevel,wealthLevel,charmLevel,fansCount,followingCount,friendsCount,visitorsCount,avatarUrl,cpPartner,cpLevel,const DeepCollectionEquality().hash(_giftWall),const DeepCollectionEquality().hash(_medals)]);

@override
String toString() {
  return 'UserProfile(id: $id, name: $name, initials: $initials, bio: $bio, countryFlag: $countryFlag, isMale: $isMale, age: $age, vipLevel: $vipLevel, wealthLevel: $wealthLevel, charmLevel: $charmLevel, fansCount: $fansCount, followingCount: $followingCount, friendsCount: $friendsCount, visitorsCount: $visitorsCount, avatarUrl: $avatarUrl, cpPartner: $cpPartner, cpLevel: $cpLevel, giftWall: $giftWall, medals: $medals)';
}


}

/// @nodoc
abstract mixin class _$UserProfileCopyWith<$Res> implements $UserProfileCopyWith<$Res> {
  factory _$UserProfileCopyWith(_UserProfile value, $Res Function(_UserProfile) _then) = __$UserProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String initials, String bio, String countryFlag, bool isMale, int age, int vipLevel, int wealthLevel, int charmLevel, int fansCount, int followingCount, int friendsCount, int visitorsCount, String? avatarUrl, MiniUser? cpPartner, int cpLevel, List<GiftWallEntry> giftWall, List<Medal> medals
});


@override $MiniUserCopyWith<$Res>? get cpPartner;

}
/// @nodoc
class __$UserProfileCopyWithImpl<$Res>
    implements _$UserProfileCopyWith<$Res> {
  __$UserProfileCopyWithImpl(this._self, this._then);

  final _UserProfile _self;
  final $Res Function(_UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? initials = null,Object? bio = null,Object? countryFlag = null,Object? isMale = null,Object? age = null,Object? vipLevel = null,Object? wealthLevel = null,Object? charmLevel = null,Object? fansCount = null,Object? followingCount = null,Object? friendsCount = null,Object? visitorsCount = null,Object? avatarUrl = freezed,Object? cpPartner = freezed,Object? cpLevel = null,Object? giftWall = null,Object? medals = null,}) {
  return _then(_UserProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,bio: null == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String,countryFlag: null == countryFlag ? _self.countryFlag : countryFlag // ignore: cast_nullable_to_non_nullable
as String,isMale: null == isMale ? _self.isMale : isMale // ignore: cast_nullable_to_non_nullable
as bool,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int,vipLevel: null == vipLevel ? _self.vipLevel : vipLevel // ignore: cast_nullable_to_non_nullable
as int,wealthLevel: null == wealthLevel ? _self.wealthLevel : wealthLevel // ignore: cast_nullable_to_non_nullable
as int,charmLevel: null == charmLevel ? _self.charmLevel : charmLevel // ignore: cast_nullable_to_non_nullable
as int,fansCount: null == fansCount ? _self.fansCount : fansCount // ignore: cast_nullable_to_non_nullable
as int,followingCount: null == followingCount ? _self.followingCount : followingCount // ignore: cast_nullable_to_non_nullable
as int,friendsCount: null == friendsCount ? _self.friendsCount : friendsCount // ignore: cast_nullable_to_non_nullable
as int,visitorsCount: null == visitorsCount ? _self.visitorsCount : visitorsCount // ignore: cast_nullable_to_non_nullable
as int,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,cpPartner: freezed == cpPartner ? _self.cpPartner : cpPartner // ignore: cast_nullable_to_non_nullable
as MiniUser?,cpLevel: null == cpLevel ? _self.cpLevel : cpLevel // ignore: cast_nullable_to_non_nullable
as int,giftWall: null == giftWall ? _self._giftWall : giftWall // ignore: cast_nullable_to_non_nullable
as List<GiftWallEntry>,medals: null == medals ? _self._medals : medals // ignore: cast_nullable_to_non_nullable
as List<Medal>,
  ));
}

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MiniUserCopyWith<$Res>? get cpPartner {
    if (_self.cpPartner == null) {
    return null;
  }

  return $MiniUserCopyWith<$Res>(_self.cpPartner!, (value) {
    return _then(_self.copyWith(cpPartner: value));
  });
}
}

// dart format on
