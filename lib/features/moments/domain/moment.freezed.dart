// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'moment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Moment {

/// Identifiant unique.
 String get id;/// Auteur.
 MiniUser get author;/// Texte de la publication.
 String get text;/// Libellé temporel mock (« منذ ساعة »).
 String get timeLabel;/// Image optionnelle.
 String? get imageUrl;/// Nombre de likes.
 int get likesCount;/// Nombre de commentaires.
 int get commentsCount;/// Vrai si j'ai liké.
 bool get likedByMe;
/// Create a copy of Moment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MomentCopyWith<Moment> get copyWith => _$MomentCopyWithImpl<Moment>(this as Moment, _$identity);

  /// Serializes this Moment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Moment&&(identical(other.id, id) || other.id == id)&&(identical(other.author, author) || other.author == author)&&(identical(other.text, text) || other.text == text)&&(identical(other.timeLabel, timeLabel) || other.timeLabel == timeLabel)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.likesCount, likesCount) || other.likesCount == likesCount)&&(identical(other.commentsCount, commentsCount) || other.commentsCount == commentsCount)&&(identical(other.likedByMe, likedByMe) || other.likedByMe == likedByMe));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,author,text,timeLabel,imageUrl,likesCount,commentsCount,likedByMe);

@override
String toString() {
  return 'Moment(id: $id, author: $author, text: $text, timeLabel: $timeLabel, imageUrl: $imageUrl, likesCount: $likesCount, commentsCount: $commentsCount, likedByMe: $likedByMe)';
}


}

/// @nodoc
abstract mixin class $MomentCopyWith<$Res>  {
  factory $MomentCopyWith(Moment value, $Res Function(Moment) _then) = _$MomentCopyWithImpl;
@useResult
$Res call({
 String id, MiniUser author, String text, String timeLabel, String? imageUrl, int likesCount, int commentsCount, bool likedByMe
});


$MiniUserCopyWith<$Res> get author;

}
/// @nodoc
class _$MomentCopyWithImpl<$Res>
    implements $MomentCopyWith<$Res> {
  _$MomentCopyWithImpl(this._self, this._then);

  final Moment _self;
  final $Res Function(Moment) _then;

/// Create a copy of Moment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? author = null,Object? text = null,Object? timeLabel = null,Object? imageUrl = freezed,Object? likesCount = null,Object? commentsCount = null,Object? likedByMe = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as MiniUser,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,timeLabel: null == timeLabel ? _self.timeLabel : timeLabel // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,likesCount: null == likesCount ? _self.likesCount : likesCount // ignore: cast_nullable_to_non_nullable
as int,commentsCount: null == commentsCount ? _self.commentsCount : commentsCount // ignore: cast_nullable_to_non_nullable
as int,likedByMe: null == likedByMe ? _self.likedByMe : likedByMe // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of Moment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MiniUserCopyWith<$Res> get author {
  
  return $MiniUserCopyWith<$Res>(_self.author, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}


/// Adds pattern-matching-related methods to [Moment].
extension MomentPatterns on Moment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Moment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Moment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Moment value)  $default,){
final _that = this;
switch (_that) {
case _Moment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Moment value)?  $default,){
final _that = this;
switch (_that) {
case _Moment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  MiniUser author,  String text,  String timeLabel,  String? imageUrl,  int likesCount,  int commentsCount,  bool likedByMe)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Moment() when $default != null:
return $default(_that.id,_that.author,_that.text,_that.timeLabel,_that.imageUrl,_that.likesCount,_that.commentsCount,_that.likedByMe);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  MiniUser author,  String text,  String timeLabel,  String? imageUrl,  int likesCount,  int commentsCount,  bool likedByMe)  $default,) {final _that = this;
switch (_that) {
case _Moment():
return $default(_that.id,_that.author,_that.text,_that.timeLabel,_that.imageUrl,_that.likesCount,_that.commentsCount,_that.likedByMe);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  MiniUser author,  String text,  String timeLabel,  String? imageUrl,  int likesCount,  int commentsCount,  bool likedByMe)?  $default,) {final _that = this;
switch (_that) {
case _Moment() when $default != null:
return $default(_that.id,_that.author,_that.text,_that.timeLabel,_that.imageUrl,_that.likesCount,_that.commentsCount,_that.likedByMe);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Moment implements Moment {
  const _Moment({required this.id, required this.author, required this.text, required this.timeLabel, this.imageUrl, this.likesCount = 0, this.commentsCount = 0, this.likedByMe = false});
  factory _Moment.fromJson(Map<String, dynamic> json) => _$MomentFromJson(json);

/// Identifiant unique.
@override final  String id;
/// Auteur.
@override final  MiniUser author;
/// Texte de la publication.
@override final  String text;
/// Libellé temporel mock (« منذ ساعة »).
@override final  String timeLabel;
/// Image optionnelle.
@override final  String? imageUrl;
/// Nombre de likes.
@override@JsonKey() final  int likesCount;
/// Nombre de commentaires.
@override@JsonKey() final  int commentsCount;
/// Vrai si j'ai liké.
@override@JsonKey() final  bool likedByMe;

/// Create a copy of Moment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MomentCopyWith<_Moment> get copyWith => __$MomentCopyWithImpl<_Moment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MomentToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Moment&&(identical(other.id, id) || other.id == id)&&(identical(other.author, author) || other.author == author)&&(identical(other.text, text) || other.text == text)&&(identical(other.timeLabel, timeLabel) || other.timeLabel == timeLabel)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.likesCount, likesCount) || other.likesCount == likesCount)&&(identical(other.commentsCount, commentsCount) || other.commentsCount == commentsCount)&&(identical(other.likedByMe, likedByMe) || other.likedByMe == likedByMe));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,author,text,timeLabel,imageUrl,likesCount,commentsCount,likedByMe);

@override
String toString() {
  return 'Moment(id: $id, author: $author, text: $text, timeLabel: $timeLabel, imageUrl: $imageUrl, likesCount: $likesCount, commentsCount: $commentsCount, likedByMe: $likedByMe)';
}


}

/// @nodoc
abstract mixin class _$MomentCopyWith<$Res> implements $MomentCopyWith<$Res> {
  factory _$MomentCopyWith(_Moment value, $Res Function(_Moment) _then) = __$MomentCopyWithImpl;
@override @useResult
$Res call({
 String id, MiniUser author, String text, String timeLabel, String? imageUrl, int likesCount, int commentsCount, bool likedByMe
});


@override $MiniUserCopyWith<$Res> get author;

}
/// @nodoc
class __$MomentCopyWithImpl<$Res>
    implements _$MomentCopyWith<$Res> {
  __$MomentCopyWithImpl(this._self, this._then);

  final _Moment _self;
  final $Res Function(_Moment) _then;

/// Create a copy of Moment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? author = null,Object? text = null,Object? timeLabel = null,Object? imageUrl = freezed,Object? likesCount = null,Object? commentsCount = null,Object? likedByMe = null,}) {
  return _then(_Moment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as MiniUser,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,timeLabel: null == timeLabel ? _self.timeLabel : timeLabel // ignore: cast_nullable_to_non_nullable
as String,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,likesCount: null == likesCount ? _self.likesCount : likesCount // ignore: cast_nullable_to_non_nullable
as int,commentsCount: null == commentsCount ? _self.commentsCount : commentsCount // ignore: cast_nullable_to_non_nullable
as int,likedByMe: null == likedByMe ? _self.likedByMe : likedByMe // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of Moment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MiniUserCopyWith<$Res> get author {
  
  return $MiniUserCopyWith<$Res>(_self.author, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}


/// @nodoc
mixin _$MomentComment {

/// Auteur.
 MiniUser get author;/// Texte.
 String get text;/// Libellé temporel mock.
 String get timeLabel;
/// Create a copy of MomentComment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MomentCommentCopyWith<MomentComment> get copyWith => _$MomentCommentCopyWithImpl<MomentComment>(this as MomentComment, _$identity);

  /// Serializes this MomentComment to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MomentComment&&(identical(other.author, author) || other.author == author)&&(identical(other.text, text) || other.text == text)&&(identical(other.timeLabel, timeLabel) || other.timeLabel == timeLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,author,text,timeLabel);

@override
String toString() {
  return 'MomentComment(author: $author, text: $text, timeLabel: $timeLabel)';
}


}

/// @nodoc
abstract mixin class $MomentCommentCopyWith<$Res>  {
  factory $MomentCommentCopyWith(MomentComment value, $Res Function(MomentComment) _then) = _$MomentCommentCopyWithImpl;
@useResult
$Res call({
 MiniUser author, String text, String timeLabel
});


$MiniUserCopyWith<$Res> get author;

}
/// @nodoc
class _$MomentCommentCopyWithImpl<$Res>
    implements $MomentCommentCopyWith<$Res> {
  _$MomentCommentCopyWithImpl(this._self, this._then);

  final MomentComment _self;
  final $Res Function(MomentComment) _then;

/// Create a copy of MomentComment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? author = null,Object? text = null,Object? timeLabel = null,}) {
  return _then(_self.copyWith(
author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as MiniUser,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,timeLabel: null == timeLabel ? _self.timeLabel : timeLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of MomentComment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MiniUserCopyWith<$Res> get author {
  
  return $MiniUserCopyWith<$Res>(_self.author, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}


/// Adds pattern-matching-related methods to [MomentComment].
extension MomentCommentPatterns on MomentComment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MomentComment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MomentComment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MomentComment value)  $default,){
final _that = this;
switch (_that) {
case _MomentComment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MomentComment value)?  $default,){
final _that = this;
switch (_that) {
case _MomentComment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MiniUser author,  String text,  String timeLabel)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MomentComment() when $default != null:
return $default(_that.author,_that.text,_that.timeLabel);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MiniUser author,  String text,  String timeLabel)  $default,) {final _that = this;
switch (_that) {
case _MomentComment():
return $default(_that.author,_that.text,_that.timeLabel);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MiniUser author,  String text,  String timeLabel)?  $default,) {final _that = this;
switch (_that) {
case _MomentComment() when $default != null:
return $default(_that.author,_that.text,_that.timeLabel);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MomentComment implements MomentComment {
  const _MomentComment({required this.author, required this.text, required this.timeLabel});
  factory _MomentComment.fromJson(Map<String, dynamic> json) => _$MomentCommentFromJson(json);

/// Auteur.
@override final  MiniUser author;
/// Texte.
@override final  String text;
/// Libellé temporel mock.
@override final  String timeLabel;

/// Create a copy of MomentComment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MomentCommentCopyWith<_MomentComment> get copyWith => __$MomentCommentCopyWithImpl<_MomentComment>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MomentCommentToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MomentComment&&(identical(other.author, author) || other.author == author)&&(identical(other.text, text) || other.text == text)&&(identical(other.timeLabel, timeLabel) || other.timeLabel == timeLabel));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,author,text,timeLabel);

@override
String toString() {
  return 'MomentComment(author: $author, text: $text, timeLabel: $timeLabel)';
}


}

/// @nodoc
abstract mixin class _$MomentCommentCopyWith<$Res> implements $MomentCommentCopyWith<$Res> {
  factory _$MomentCommentCopyWith(_MomentComment value, $Res Function(_MomentComment) _then) = __$MomentCommentCopyWithImpl;
@override @useResult
$Res call({
 MiniUser author, String text, String timeLabel
});


@override $MiniUserCopyWith<$Res> get author;

}
/// @nodoc
class __$MomentCommentCopyWithImpl<$Res>
    implements _$MomentCommentCopyWith<$Res> {
  __$MomentCommentCopyWithImpl(this._self, this._then);

  final _MomentComment _self;
  final $Res Function(_MomentComment) _then;

/// Create a copy of MomentComment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? author = null,Object? text = null,Object? timeLabel = null,}) {
  return _then(_MomentComment(
author: null == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as MiniUser,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,timeLabel: null == timeLabel ? _self.timeLabel : timeLabel // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of MomentComment
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MiniUserCopyWith<$Res> get author {
  
  return $MiniUserCopyWith<$Res>(_self.author, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}

// dart format on
