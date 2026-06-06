// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'seat.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Seat {

/// Position (0 = hôte, 1..8 = invités).
 int get index;/// Occupant, ou `null` si vide.
 MiniUser? get user;/// Verrouillé par l'hôte (inaccessible).
 bool get isLocked;/// Micro coupé (par l'utilisateur ou l'hôte).
 bool get isMuted;/// En train de parler (anneau d'onde animé).
 bool get isSpeaking;/// Niveau de charme de l'occupant (badge sous l'avatar).
 int get charmLevel;/// Tier du cadre d'avatar de l'occupant.
 RoomTier get frameTier;
/// Create a copy of Seat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeatCopyWith<Seat> get copyWith => _$SeatCopyWithImpl<Seat>(this as Seat, _$identity);

  /// Serializes this Seat to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Seat&&(identical(other.index, index) || other.index == index)&&(identical(other.user, user) || other.user == user)&&(identical(other.isLocked, isLocked) || other.isLocked == isLocked)&&(identical(other.isMuted, isMuted) || other.isMuted == isMuted)&&(identical(other.isSpeaking, isSpeaking) || other.isSpeaking == isSpeaking)&&(identical(other.charmLevel, charmLevel) || other.charmLevel == charmLevel)&&(identical(other.frameTier, frameTier) || other.frameTier == frameTier));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,index,user,isLocked,isMuted,isSpeaking,charmLevel,frameTier);

@override
String toString() {
  return 'Seat(index: $index, user: $user, isLocked: $isLocked, isMuted: $isMuted, isSpeaking: $isSpeaking, charmLevel: $charmLevel, frameTier: $frameTier)';
}


}

/// @nodoc
abstract mixin class $SeatCopyWith<$Res>  {
  factory $SeatCopyWith(Seat value, $Res Function(Seat) _then) = _$SeatCopyWithImpl;
@useResult
$Res call({
 int index, MiniUser? user, bool isLocked, bool isMuted, bool isSpeaking, int charmLevel, RoomTier frameTier
});


$MiniUserCopyWith<$Res>? get user;

}
/// @nodoc
class _$SeatCopyWithImpl<$Res>
    implements $SeatCopyWith<$Res> {
  _$SeatCopyWithImpl(this._self, this._then);

  final Seat _self;
  final $Res Function(Seat) _then;

/// Create a copy of Seat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? index = null,Object? user = freezed,Object? isLocked = null,Object? isMuted = null,Object? isSpeaking = null,Object? charmLevel = null,Object? frameTier = null,}) {
  return _then(_self.copyWith(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as MiniUser?,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,isMuted: null == isMuted ? _self.isMuted : isMuted // ignore: cast_nullable_to_non_nullable
as bool,isSpeaking: null == isSpeaking ? _self.isSpeaking : isSpeaking // ignore: cast_nullable_to_non_nullable
as bool,charmLevel: null == charmLevel ? _self.charmLevel : charmLevel // ignore: cast_nullable_to_non_nullable
as int,frameTier: null == frameTier ? _self.frameTier : frameTier // ignore: cast_nullable_to_non_nullable
as RoomTier,
  ));
}
/// Create a copy of Seat
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MiniUserCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $MiniUserCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}


/// Adds pattern-matching-related methods to [Seat].
extension SeatPatterns on Seat {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Seat value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Seat() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Seat value)  $default,){
final _that = this;
switch (_that) {
case _Seat():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Seat value)?  $default,){
final _that = this;
switch (_that) {
case _Seat() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int index,  MiniUser? user,  bool isLocked,  bool isMuted,  bool isSpeaking,  int charmLevel,  RoomTier frameTier)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Seat() when $default != null:
return $default(_that.index,_that.user,_that.isLocked,_that.isMuted,_that.isSpeaking,_that.charmLevel,_that.frameTier);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int index,  MiniUser? user,  bool isLocked,  bool isMuted,  bool isSpeaking,  int charmLevel,  RoomTier frameTier)  $default,) {final _that = this;
switch (_that) {
case _Seat():
return $default(_that.index,_that.user,_that.isLocked,_that.isMuted,_that.isSpeaking,_that.charmLevel,_that.frameTier);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int index,  MiniUser? user,  bool isLocked,  bool isMuted,  bool isSpeaking,  int charmLevel,  RoomTier frameTier)?  $default,) {final _that = this;
switch (_that) {
case _Seat() when $default != null:
return $default(_that.index,_that.user,_that.isLocked,_that.isMuted,_that.isSpeaking,_that.charmLevel,_that.frameTier);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Seat implements Seat {
  const _Seat({required this.index, this.user, this.isLocked = false, this.isMuted = false, this.isSpeaking = false, this.charmLevel = 0, this.frameTier = RoomTier.none});
  factory _Seat.fromJson(Map<String, dynamic> json) => _$SeatFromJson(json);

/// Position (0 = hôte, 1..8 = invités).
@override final  int index;
/// Occupant, ou `null` si vide.
@override final  MiniUser? user;
/// Verrouillé par l'hôte (inaccessible).
@override@JsonKey() final  bool isLocked;
/// Micro coupé (par l'utilisateur ou l'hôte).
@override@JsonKey() final  bool isMuted;
/// En train de parler (anneau d'onde animé).
@override@JsonKey() final  bool isSpeaking;
/// Niveau de charme de l'occupant (badge sous l'avatar).
@override@JsonKey() final  int charmLevel;
/// Tier du cadre d'avatar de l'occupant.
@override@JsonKey() final  RoomTier frameTier;

/// Create a copy of Seat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeatCopyWith<_Seat> get copyWith => __$SeatCopyWithImpl<_Seat>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SeatToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Seat&&(identical(other.index, index) || other.index == index)&&(identical(other.user, user) || other.user == user)&&(identical(other.isLocked, isLocked) || other.isLocked == isLocked)&&(identical(other.isMuted, isMuted) || other.isMuted == isMuted)&&(identical(other.isSpeaking, isSpeaking) || other.isSpeaking == isSpeaking)&&(identical(other.charmLevel, charmLevel) || other.charmLevel == charmLevel)&&(identical(other.frameTier, frameTier) || other.frameTier == frameTier));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,index,user,isLocked,isMuted,isSpeaking,charmLevel,frameTier);

@override
String toString() {
  return 'Seat(index: $index, user: $user, isLocked: $isLocked, isMuted: $isMuted, isSpeaking: $isSpeaking, charmLevel: $charmLevel, frameTier: $frameTier)';
}


}

/// @nodoc
abstract mixin class _$SeatCopyWith<$Res> implements $SeatCopyWith<$Res> {
  factory _$SeatCopyWith(_Seat value, $Res Function(_Seat) _then) = __$SeatCopyWithImpl;
@override @useResult
$Res call({
 int index, MiniUser? user, bool isLocked, bool isMuted, bool isSpeaking, int charmLevel, RoomTier frameTier
});


@override $MiniUserCopyWith<$Res>? get user;

}
/// @nodoc
class __$SeatCopyWithImpl<$Res>
    implements _$SeatCopyWith<$Res> {
  __$SeatCopyWithImpl(this._self, this._then);

  final _Seat _self;
  final $Res Function(_Seat) _then;

/// Create a copy of Seat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? index = null,Object? user = freezed,Object? isLocked = null,Object? isMuted = null,Object? isSpeaking = null,Object? charmLevel = null,Object? frameTier = null,}) {
  return _then(_Seat(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,user: freezed == user ? _self.user : user // ignore: cast_nullable_to_non_nullable
as MiniUser?,isLocked: null == isLocked ? _self.isLocked : isLocked // ignore: cast_nullable_to_non_nullable
as bool,isMuted: null == isMuted ? _self.isMuted : isMuted // ignore: cast_nullable_to_non_nullable
as bool,isSpeaking: null == isSpeaking ? _self.isSpeaking : isSpeaking // ignore: cast_nullable_to_non_nullable
as bool,charmLevel: null == charmLevel ? _self.charmLevel : charmLevel // ignore: cast_nullable_to_non_nullable
as int,frameTier: null == frameTier ? _self.frameTier : frameTier // ignore: cast_nullable_to_non_nullable
as RoomTier,
  ));
}

/// Create a copy of Seat
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MiniUserCopyWith<$Res>? get user {
    if (_self.user == null) {
    return null;
  }

  return $MiniUserCopyWith<$Res>(_self.user!, (value) {
    return _then(_self.copyWith(user: value));
  });
}
}

// dart format on
