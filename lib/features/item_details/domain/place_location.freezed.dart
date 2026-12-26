// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'place_location.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PlaceLocation {

 double get latitude; double get longitude; String get displayName;
/// Create a copy of PlaceLocation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PlaceLocationCopyWith<PlaceLocation> get copyWith => _$PlaceLocationCopyWithImpl<PlaceLocation>(this as PlaceLocation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PlaceLocation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PlaceLocation&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName));
}


@override
int get hashCode {
  final _this = this as PlaceLocation;
  return Object.hash(runtimeType,_this.latitude,_this.longitude,_this.displayName);
}

@override
String toString() {
  final _this = this as PlaceLocation;
  return 'PlaceLocation(latitude: ${_this.latitude}, longitude: ${_this.longitude}, displayName: ${_this.displayName})';
}


}

/// @nodoc
abstract mixin class $PlaceLocationCopyWith<$Res>  {
  factory $PlaceLocationCopyWith(PlaceLocation value, $Res Function(PlaceLocation) _then) = _$PlaceLocationCopyWithImpl;
@useResult
$Res call({
 double latitude, double longitude, String displayName
});




}
/// @nodoc
class _$PlaceLocationCopyWithImpl<$Res>
    implements $PlaceLocationCopyWith<$Res> {
  _$PlaceLocationCopyWithImpl(this._self, this._then);

  final PlaceLocation _self;
  final $Res Function(PlaceLocation) _then;

/// Create a copy of PlaceLocation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? latitude = null,Object? longitude = null,Object? displayName = null,}) {
  return _then(PlaceLocation(
latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PlaceLocation].
extension PlaceLocationPatterns on PlaceLocation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PlaceLocation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PlaceLocation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PlaceLocation value)  $default,){
final _that = this;
switch (_that) {
case _PlaceLocation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PlaceLocation value)?  $default,){
final _that = this;
switch (_that) {
case _PlaceLocation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double latitude,  double longitude,  String displayName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PlaceLocation() when $default != null:
return $default(_that.latitude,_that.longitude,_that.displayName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double latitude,  double longitude,  String displayName)  $default,) {final _that = this;
switch (_that) {
case _PlaceLocation():
return $default(_that.latitude,_that.longitude,_that.displayName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double latitude,  double longitude,  String displayName)?  $default,) {final _that = this;
switch (_that) {
case _PlaceLocation() when $default != null:
return $default(_that.latitude,_that.longitude,_that.displayName);case _:
  return null;

}
}

}

/// @nodoc


class _PlaceLocation implements PlaceLocation {
  const _PlaceLocation({required this.latitude, required this.longitude, required this.displayName});
  

@override final  double latitude;
@override final  double longitude;
@override final  String displayName;

/// Create a copy of PlaceLocation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PlaceLocationCopyWith<_PlaceLocation> get copyWith => __$PlaceLocationCopyWithImpl<_PlaceLocation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PlaceLocation&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.displayName, displayName) || other.displayName == displayName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,latitude,longitude,displayName);
}

@override
String toString() {
    return 'PlaceLocation(latitude: $latitude, longitude: $longitude, displayName: $displayName)';
}


}

/// @nodoc
abstract mixin class _$PlaceLocationCopyWith<$Res> implements $PlaceLocationCopyWith<$Res> {
  factory _$PlaceLocationCopyWith(_PlaceLocation value, $Res Function(_PlaceLocation) _then) = __$PlaceLocationCopyWithImpl;
@override @useResult
$Res call({
 double latitude, double longitude, String displayName
});




}
/// @nodoc
class __$PlaceLocationCopyWithImpl<$Res>
    implements _$PlaceLocationCopyWith<$Res> {
  __$PlaceLocationCopyWithImpl(this._self, this._then);

  final _PlaceLocation _self;
  final $Res Function(_PlaceLocation) _then;

/// Create a copy of PlaceLocation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? latitude = null,Object? longitude = null,Object? displayName = null,}) {
  return _then(_PlaceLocation(
latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
