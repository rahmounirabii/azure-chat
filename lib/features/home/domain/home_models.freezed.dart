// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RankingSummary {

/// Type de classement.
 RankingType get type;/// Top 3 (ordre : 1er, 2e, 3e).
 List<MiniUser> get topUsers;
/// Create a copy of RankingSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RankingSummaryCopyWith<RankingSummary> get copyWith => _$RankingSummaryCopyWithImpl<RankingSummary>(this as RankingSummary, _$identity);

  /// Serializes this RankingSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RankingSummary&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other.topUsers, topUsers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,const DeepCollectionEquality().hash(topUsers));

@override
String toString() {
  return 'RankingSummary(type: $type, topUsers: $topUsers)';
}


}

/// @nodoc
abstract mixin class $RankingSummaryCopyWith<$Res>  {
  factory $RankingSummaryCopyWith(RankingSummary value, $Res Function(RankingSummary) _then) = _$RankingSummaryCopyWithImpl;
@useResult
$Res call({
 RankingType type, List<MiniUser> topUsers
});




}
/// @nodoc
class _$RankingSummaryCopyWithImpl<$Res>
    implements $RankingSummaryCopyWith<$Res> {
  _$RankingSummaryCopyWithImpl(this._self, this._then);

  final RankingSummary _self;
  final $Res Function(RankingSummary) _then;

/// Create a copy of RankingSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? topUsers = null,}) {
  return _then(_self.copyWith(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as RankingType,topUsers: null == topUsers ? _self.topUsers : topUsers // ignore: cast_nullable_to_non_nullable
as List<MiniUser>,
  ));
}

}


/// Adds pattern-matching-related methods to [RankingSummary].
extension RankingSummaryPatterns on RankingSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RankingSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RankingSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RankingSummary value)  $default,){
final _that = this;
switch (_that) {
case _RankingSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RankingSummary value)?  $default,){
final _that = this;
switch (_that) {
case _RankingSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RankingType type,  List<MiniUser> topUsers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RankingSummary() when $default != null:
return $default(_that.type,_that.topUsers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RankingType type,  List<MiniUser> topUsers)  $default,) {final _that = this;
switch (_that) {
case _RankingSummary():
return $default(_that.type,_that.topUsers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RankingType type,  List<MiniUser> topUsers)?  $default,) {final _that = this;
switch (_that) {
case _RankingSummary() when $default != null:
return $default(_that.type,_that.topUsers);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RankingSummary implements RankingSummary {
  const _RankingSummary({required this.type, required final  List<MiniUser> topUsers}): _topUsers = topUsers;
  factory _RankingSummary.fromJson(Map<String, dynamic> json) => _$RankingSummaryFromJson(json);

/// Type de classement.
@override final  RankingType type;
/// Top 3 (ordre : 1er, 2e, 3e).
 final  List<MiniUser> _topUsers;
/// Top 3 (ordre : 1er, 2e, 3e).
@override List<MiniUser> get topUsers {
  if (_topUsers is EqualUnmodifiableListView) return _topUsers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topUsers);
}


/// Create a copy of RankingSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RankingSummaryCopyWith<_RankingSummary> get copyWith => __$RankingSummaryCopyWithImpl<_RankingSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RankingSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RankingSummary&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other._topUsers, _topUsers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,type,const DeepCollectionEquality().hash(_topUsers));

@override
String toString() {
  return 'RankingSummary(type: $type, topUsers: $topUsers)';
}


}

/// @nodoc
abstract mixin class _$RankingSummaryCopyWith<$Res> implements $RankingSummaryCopyWith<$Res> {
  factory _$RankingSummaryCopyWith(_RankingSummary value, $Res Function(_RankingSummary) _then) = __$RankingSummaryCopyWithImpl;
@override @useResult
$Res call({
 RankingType type, List<MiniUser> topUsers
});




}
/// @nodoc
class __$RankingSummaryCopyWithImpl<$Res>
    implements _$RankingSummaryCopyWith<$Res> {
  __$RankingSummaryCopyWithImpl(this._self, this._then);

  final _RankingSummary _self;
  final $Res Function(_RankingSummary) _then;

/// Create a copy of RankingSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? topUsers = null,}) {
  return _then(_RankingSummary(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as RankingType,topUsers: null == topUsers ? _self._topUsers : topUsers // ignore: cast_nullable_to_non_nullable
as List<MiniUser>,
  ));
}


}


/// @nodoc
mixin _$HomeBanner {

/// Identifiant unique.
 String get id;/// Titre accrocheur (arabe).
 String get title;/// Emoji décoratif principal (l'illustration réelle viendra plus tard).
 String get emoji;/// Sous-titre optionnel.
 String? get subtitle;
/// Create a copy of HomeBanner
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HomeBannerCopyWith<HomeBanner> get copyWith => _$HomeBannerCopyWithImpl<HomeBanner>(this as HomeBanner, _$identity);

  /// Serializes this HomeBanner to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HomeBanner&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,emoji,subtitle);

@override
String toString() {
  return 'HomeBanner(id: $id, title: $title, emoji: $emoji, subtitle: $subtitle)';
}


}

/// @nodoc
abstract mixin class $HomeBannerCopyWith<$Res>  {
  factory $HomeBannerCopyWith(HomeBanner value, $Res Function(HomeBanner) _then) = _$HomeBannerCopyWithImpl;
@useResult
$Res call({
 String id, String title, String emoji, String? subtitle
});




}
/// @nodoc
class _$HomeBannerCopyWithImpl<$Res>
    implements $HomeBannerCopyWith<$Res> {
  _$HomeBannerCopyWithImpl(this._self, this._then);

  final HomeBanner _self;
  final $Res Function(HomeBanner) _then;

/// Create a copy of HomeBanner
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? emoji = null,Object? subtitle = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [HomeBanner].
extension HomeBannerPatterns on HomeBanner {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HomeBanner value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HomeBanner() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HomeBanner value)  $default,){
final _that = this;
switch (_that) {
case _HomeBanner():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HomeBanner value)?  $default,){
final _that = this;
switch (_that) {
case _HomeBanner() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String emoji,  String? subtitle)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HomeBanner() when $default != null:
return $default(_that.id,_that.title,_that.emoji,_that.subtitle);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String emoji,  String? subtitle)  $default,) {final _that = this;
switch (_that) {
case _HomeBanner():
return $default(_that.id,_that.title,_that.emoji,_that.subtitle);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String emoji,  String? subtitle)?  $default,) {final _that = this;
switch (_that) {
case _HomeBanner() when $default != null:
return $default(_that.id,_that.title,_that.emoji,_that.subtitle);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HomeBanner implements HomeBanner {
  const _HomeBanner({required this.id, required this.title, required this.emoji, this.subtitle});
  factory _HomeBanner.fromJson(Map<String, dynamic> json) => _$HomeBannerFromJson(json);

/// Identifiant unique.
@override final  String id;
/// Titre accrocheur (arabe).
@override final  String title;
/// Emoji décoratif principal (l'illustration réelle viendra plus tard).
@override final  String emoji;
/// Sous-titre optionnel.
@override final  String? subtitle;

/// Create a copy of HomeBanner
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HomeBannerCopyWith<_HomeBanner> get copyWith => __$HomeBannerCopyWithImpl<_HomeBanner>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HomeBannerToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HomeBanner&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.subtitle, subtitle) || other.subtitle == subtitle));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,emoji,subtitle);

@override
String toString() {
  return 'HomeBanner(id: $id, title: $title, emoji: $emoji, subtitle: $subtitle)';
}


}

/// @nodoc
abstract mixin class _$HomeBannerCopyWith<$Res> implements $HomeBannerCopyWith<$Res> {
  factory _$HomeBannerCopyWith(_HomeBanner value, $Res Function(_HomeBanner) _then) = __$HomeBannerCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String emoji, String? subtitle
});




}
/// @nodoc
class __$HomeBannerCopyWithImpl<$Res>
    implements _$HomeBannerCopyWith<$Res> {
  __$HomeBannerCopyWithImpl(this._self, this._then);

  final _HomeBanner _self;
  final $Res Function(_HomeBanner) _then;

/// Create a copy of HomeBanner
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? emoji = null,Object? subtitle = freezed,}) {
  return _then(_HomeBanner(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,subtitle: freezed == subtitle ? _self.subtitle : subtitle // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
