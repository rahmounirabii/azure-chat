// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mini_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MiniUser {

/// Identifiant unique.
 String get id;/// Pseudo affiché.
 String get name;/// Initiales de repli pour l'avatar (1-2 caractères).
 String get initials;/// URL d'avatar optionnelle (repli sur [initials] hors-ligne).
 String? get avatarUrl;
/// Create a copy of MiniUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MiniUserCopyWith<MiniUser> get copyWith => _$MiniUserCopyWithImpl<MiniUser>(this as MiniUser, _$identity);

  /// Serializes this MiniUser to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MiniUser&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,initials,avatarUrl);

@override
String toString() {
  return 'MiniUser(id: $id, name: $name, initials: $initials, avatarUrl: $avatarUrl)';
}


}

/// @nodoc
abstract mixin class $MiniUserCopyWith<$Res>  {
  factory $MiniUserCopyWith(MiniUser value, $Res Function(MiniUser) _then) = _$MiniUserCopyWithImpl;
@useResult
$Res call({
 String id, String name, String initials, String? avatarUrl
});




}
/// @nodoc
class _$MiniUserCopyWithImpl<$Res>
    implements $MiniUserCopyWith<$Res> {
  _$MiniUserCopyWithImpl(this._self, this._then);

  final MiniUser _self;
  final $Res Function(MiniUser) _then;

/// Create a copy of MiniUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? initials = null,Object? avatarUrl = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MiniUser].
extension MiniUserPatterns on MiniUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MiniUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MiniUser() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MiniUser value)  $default,){
final _that = this;
switch (_that) {
case _MiniUser():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MiniUser value)?  $default,){
final _that = this;
switch (_that) {
case _MiniUser() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String initials,  String? avatarUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MiniUser() when $default != null:
return $default(_that.id,_that.name,_that.initials,_that.avatarUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String initials,  String? avatarUrl)  $default,) {final _that = this;
switch (_that) {
case _MiniUser():
return $default(_that.id,_that.name,_that.initials,_that.avatarUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String initials,  String? avatarUrl)?  $default,) {final _that = this;
switch (_that) {
case _MiniUser() when $default != null:
return $default(_that.id,_that.name,_that.initials,_that.avatarUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MiniUser implements MiniUser {
  const _MiniUser({required this.id, required this.name, required this.initials, this.avatarUrl});
  factory _MiniUser.fromJson(Map<String, dynamic> json) => _$MiniUserFromJson(json);

/// Identifiant unique.
@override final  String id;
/// Pseudo affiché.
@override final  String name;
/// Initiales de repli pour l'avatar (1-2 caractères).
@override final  String initials;
/// URL d'avatar optionnelle (repli sur [initials] hors-ligne).
@override final  String? avatarUrl;

/// Create a copy of MiniUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MiniUserCopyWith<_MiniUser> get copyWith => __$MiniUserCopyWithImpl<_MiniUser>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MiniUserToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MiniUser&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.initials, initials) || other.initials == initials)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,initials,avatarUrl);

@override
String toString() {
  return 'MiniUser(id: $id, name: $name, initials: $initials, avatarUrl: $avatarUrl)';
}


}

/// @nodoc
abstract mixin class _$MiniUserCopyWith<$Res> implements $MiniUserCopyWith<$Res> {
  factory _$MiniUserCopyWith(_MiniUser value, $Res Function(_MiniUser) _then) = __$MiniUserCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String initials, String? avatarUrl
});




}
/// @nodoc
class __$MiniUserCopyWithImpl<$Res>
    implements _$MiniUserCopyWith<$Res> {
  __$MiniUserCopyWithImpl(this._self, this._then);

  final _MiniUser _self;
  final $Res Function(_MiniUser) _then;

/// Create a copy of MiniUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? initials = null,Object? avatarUrl = freezed,}) {
  return _then(_MiniUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,initials: null == initials ? _self.initials : initials // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: freezed == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
