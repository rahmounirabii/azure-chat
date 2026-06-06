// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ShopItem {

/// Identifiant unique.
 String get id;/// Nom affiché (arabe).
 String get name;/// Emoji d'aperçu.
 String get emoji;/// Rayon.
 ShopCategory get category;/// Prix en coins.
 int get priceCoins;/// Durée de possession en jours (0 = permanent).
 int get durationDays;
/// Create a copy of ShopItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopItemCopyWith<ShopItem> get copyWith => _$ShopItemCopyWithImpl<ShopItem>(this as ShopItem, _$identity);

  /// Serializes this ShopItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShopItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.category, category) || other.category == category)&&(identical(other.priceCoins, priceCoins) || other.priceCoins == priceCoins)&&(identical(other.durationDays, durationDays) || other.durationDays == durationDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,emoji,category,priceCoins,durationDays);

@override
String toString() {
  return 'ShopItem(id: $id, name: $name, emoji: $emoji, category: $category, priceCoins: $priceCoins, durationDays: $durationDays)';
}


}

/// @nodoc
abstract mixin class $ShopItemCopyWith<$Res>  {
  factory $ShopItemCopyWith(ShopItem value, $Res Function(ShopItem) _then) = _$ShopItemCopyWithImpl;
@useResult
$Res call({
 String id, String name, String emoji, ShopCategory category, int priceCoins, int durationDays
});




}
/// @nodoc
class _$ShopItemCopyWithImpl<$Res>
    implements $ShopItemCopyWith<$Res> {
  _$ShopItemCopyWithImpl(this._self, this._then);

  final ShopItem _self;
  final $Res Function(ShopItem) _then;

/// Create a copy of ShopItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? emoji = null,Object? category = null,Object? priceCoins = null,Object? durationDays = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ShopCategory,priceCoins: null == priceCoins ? _self.priceCoins : priceCoins // ignore: cast_nullable_to_non_nullable
as int,durationDays: null == durationDays ? _self.durationDays : durationDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ShopItem].
extension ShopItemPatterns on ShopItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShopItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShopItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShopItem value)  $default,){
final _that = this;
switch (_that) {
case _ShopItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShopItem value)?  $default,){
final _that = this;
switch (_that) {
case _ShopItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String emoji,  ShopCategory category,  int priceCoins,  int durationDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShopItem() when $default != null:
return $default(_that.id,_that.name,_that.emoji,_that.category,_that.priceCoins,_that.durationDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String emoji,  ShopCategory category,  int priceCoins,  int durationDays)  $default,) {final _that = this;
switch (_that) {
case _ShopItem():
return $default(_that.id,_that.name,_that.emoji,_that.category,_that.priceCoins,_that.durationDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String emoji,  ShopCategory category,  int priceCoins,  int durationDays)?  $default,) {final _that = this;
switch (_that) {
case _ShopItem() when $default != null:
return $default(_that.id,_that.name,_that.emoji,_that.category,_that.priceCoins,_that.durationDays);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShopItem implements ShopItem {
  const _ShopItem({required this.id, required this.name, required this.emoji, required this.category, required this.priceCoins, this.durationDays = 30});
  factory _ShopItem.fromJson(Map<String, dynamic> json) => _$ShopItemFromJson(json);

/// Identifiant unique.
@override final  String id;
/// Nom affiché (arabe).
@override final  String name;
/// Emoji d'aperçu.
@override final  String emoji;
/// Rayon.
@override final  ShopCategory category;
/// Prix en coins.
@override final  int priceCoins;
/// Durée de possession en jours (0 = permanent).
@override@JsonKey() final  int durationDays;

/// Create a copy of ShopItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopItemCopyWith<_ShopItem> get copyWith => __$ShopItemCopyWithImpl<_ShopItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShopItemToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShopItem&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.category, category) || other.category == category)&&(identical(other.priceCoins, priceCoins) || other.priceCoins == priceCoins)&&(identical(other.durationDays, durationDays) || other.durationDays == durationDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,emoji,category,priceCoins,durationDays);

@override
String toString() {
  return 'ShopItem(id: $id, name: $name, emoji: $emoji, category: $category, priceCoins: $priceCoins, durationDays: $durationDays)';
}


}

/// @nodoc
abstract mixin class _$ShopItemCopyWith<$Res> implements $ShopItemCopyWith<$Res> {
  factory _$ShopItemCopyWith(_ShopItem value, $Res Function(_ShopItem) _then) = __$ShopItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String emoji, ShopCategory category, int priceCoins, int durationDays
});




}
/// @nodoc
class __$ShopItemCopyWithImpl<$Res>
    implements _$ShopItemCopyWith<$Res> {
  __$ShopItemCopyWithImpl(this._self, this._then);

  final _ShopItem _self;
  final $Res Function(_ShopItem) _then;

/// Create a copy of ShopItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? emoji = null,Object? category = null,Object? priceCoins = null,Object? durationDays = null,}) {
  return _then(_ShopItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,emoji: null == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ShopCategory,priceCoins: null == priceCoins ? _self.priceCoins : priceCoins // ignore: cast_nullable_to_non_nullable
as int,durationDays: null == durationDays ? _self.durationDays : durationDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$CoinPack {

/// Identifiant unique (futur `storeProductId` IAP).
 String get id;/// Coins crédités.
 int get coins;/// Prix affiché (libellé localisé, ex. `9,99 \$`).
 String get priceLabel;/// Bonus offert (coins supplémentaires).
 int get bonusCoins;
/// Create a copy of CoinPack
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CoinPackCopyWith<CoinPack> get copyWith => _$CoinPackCopyWithImpl<CoinPack>(this as CoinPack, _$identity);

  /// Serializes this CoinPack to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CoinPack&&(identical(other.id, id) || other.id == id)&&(identical(other.coins, coins) || other.coins == coins)&&(identical(other.priceLabel, priceLabel) || other.priceLabel == priceLabel)&&(identical(other.bonusCoins, bonusCoins) || other.bonusCoins == bonusCoins));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,coins,priceLabel,bonusCoins);

@override
String toString() {
  return 'CoinPack(id: $id, coins: $coins, priceLabel: $priceLabel, bonusCoins: $bonusCoins)';
}


}

/// @nodoc
abstract mixin class $CoinPackCopyWith<$Res>  {
  factory $CoinPackCopyWith(CoinPack value, $Res Function(CoinPack) _then) = _$CoinPackCopyWithImpl;
@useResult
$Res call({
 String id, int coins, String priceLabel, int bonusCoins
});




}
/// @nodoc
class _$CoinPackCopyWithImpl<$Res>
    implements $CoinPackCopyWith<$Res> {
  _$CoinPackCopyWithImpl(this._self, this._then);

  final CoinPack _self;
  final $Res Function(CoinPack) _then;

/// Create a copy of CoinPack
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? coins = null,Object? priceLabel = null,Object? bonusCoins = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,coins: null == coins ? _self.coins : coins // ignore: cast_nullable_to_non_nullable
as int,priceLabel: null == priceLabel ? _self.priceLabel : priceLabel // ignore: cast_nullable_to_non_nullable
as String,bonusCoins: null == bonusCoins ? _self.bonusCoins : bonusCoins // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CoinPack].
extension CoinPackPatterns on CoinPack {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CoinPack value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CoinPack() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CoinPack value)  $default,){
final _that = this;
switch (_that) {
case _CoinPack():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CoinPack value)?  $default,){
final _that = this;
switch (_that) {
case _CoinPack() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int coins,  String priceLabel,  int bonusCoins)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CoinPack() when $default != null:
return $default(_that.id,_that.coins,_that.priceLabel,_that.bonusCoins);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int coins,  String priceLabel,  int bonusCoins)  $default,) {final _that = this;
switch (_that) {
case _CoinPack():
return $default(_that.id,_that.coins,_that.priceLabel,_that.bonusCoins);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int coins,  String priceLabel,  int bonusCoins)?  $default,) {final _that = this;
switch (_that) {
case _CoinPack() when $default != null:
return $default(_that.id,_that.coins,_that.priceLabel,_that.bonusCoins);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CoinPack implements CoinPack {
  const _CoinPack({required this.id, required this.coins, required this.priceLabel, this.bonusCoins = 0});
  factory _CoinPack.fromJson(Map<String, dynamic> json) => _$CoinPackFromJson(json);

/// Identifiant unique (futur `storeProductId` IAP).
@override final  String id;
/// Coins crédités.
@override final  int coins;
/// Prix affiché (libellé localisé, ex. `9,99 \$`).
@override final  String priceLabel;
/// Bonus offert (coins supplémentaires).
@override@JsonKey() final  int bonusCoins;

/// Create a copy of CoinPack
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CoinPackCopyWith<_CoinPack> get copyWith => __$CoinPackCopyWithImpl<_CoinPack>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CoinPackToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CoinPack&&(identical(other.id, id) || other.id == id)&&(identical(other.coins, coins) || other.coins == coins)&&(identical(other.priceLabel, priceLabel) || other.priceLabel == priceLabel)&&(identical(other.bonusCoins, bonusCoins) || other.bonusCoins == bonusCoins));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,coins,priceLabel,bonusCoins);

@override
String toString() {
  return 'CoinPack(id: $id, coins: $coins, priceLabel: $priceLabel, bonusCoins: $bonusCoins)';
}


}

/// @nodoc
abstract mixin class _$CoinPackCopyWith<$Res> implements $CoinPackCopyWith<$Res> {
  factory _$CoinPackCopyWith(_CoinPack value, $Res Function(_CoinPack) _then) = __$CoinPackCopyWithImpl;
@override @useResult
$Res call({
 String id, int coins, String priceLabel, int bonusCoins
});




}
/// @nodoc
class __$CoinPackCopyWithImpl<$Res>
    implements _$CoinPackCopyWith<$Res> {
  __$CoinPackCopyWithImpl(this._self, this._then);

  final _CoinPack _self;
  final $Res Function(_CoinPack) _then;

/// Create a copy of CoinPack
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? coins = null,Object? priceLabel = null,Object? bonusCoins = null,}) {
  return _then(_CoinPack(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,coins: null == coins ? _self.coins : coins // ignore: cast_nullable_to_non_nullable
as int,priceLabel: null == priceLabel ? _self.priceLabel : priceLabel // ignore: cast_nullable_to_non_nullable
as String,bonusCoins: null == bonusCoins ? _self.bonusCoins : bonusCoins // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
