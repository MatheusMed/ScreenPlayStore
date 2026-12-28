// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'geometry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NRect {

 double get x; double get y; double get w; double get h;
/// Create a copy of NRect
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NRectCopyWith<NRect> get copyWith => _$NRectCopyWithImpl<NRect>(this as NRect, _$identity);

  /// Serializes this NRect to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NRect;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NRect&&(identical(other.x, _this.x) || other.x == _this.x)&&(identical(other.y, _this.y) || other.y == _this.y)&&(identical(other.w, _this.w) || other.w == _this.w)&&(identical(other.h, _this.h) || other.h == _this.h));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NRect;
  return Object.hash(runtimeType,_this.x,_this.y,_this.w,_this.h);
}

@override
String toString() {
  final _this = this as NRect;
  return 'NRect(x: ${_this.x}, y: ${_this.y}, w: ${_this.w}, h: ${_this.h})';
}


}

/// @nodoc
abstract mixin class $NRectCopyWith<$Res>  {
  factory $NRectCopyWith(NRect value, $Res Function(NRect) _then) = _$NRectCopyWithImpl;
@useResult
$Res call({
 double x, double y, double w, double h
});




}
/// @nodoc
class _$NRectCopyWithImpl<$Res>
    implements $NRectCopyWith<$Res> {
  _$NRectCopyWithImpl(this._self, this._then);

  final NRect _self;
  final $Res Function(NRect) _then;

/// Create a copy of NRect
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? x = null,Object? y = null,Object? w = null,Object? h = null,}) {
  return _then(NRect(
null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,null == w ? _self.w : w // ignore: cast_nullable_to_non_nullable
as double,null == h ? _self.h : h // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [NRect].
extension NRectPatterns on NRect {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NRect value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NRect() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NRect value)  $default,){
final _that = this;
switch (_that) {
case _NRect():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NRect value)?  $default,){
final _that = this;
switch (_that) {
case _NRect() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double x,  double y,  double w,  double h)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NRect() when $default != null:
return $default(_that.x,_that.y,_that.w,_that.h);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double x,  double y,  double w,  double h)  $default,) {final _that = this;
switch (_that) {
case _NRect():
return $default(_that.x,_that.y,_that.w,_that.h);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double x,  double y,  double w,  double h)?  $default,) {final _that = this;
switch (_that) {
case _NRect() when $default != null:
return $default(_that.x,_that.y,_that.w,_that.h);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NRect extends NRect {
  const _NRect(this.x, this.y, this.w, this.h): super._();
  factory _NRect.fromJson(Map<String, dynamic> json) => _$NRectFromJson(json);

@override final  double x;
@override final  double y;
@override final  double w;
@override final  double h;

/// Create a copy of NRect
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NRectCopyWith<_NRect> get copyWith => __$NRectCopyWithImpl<_NRect>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NRectToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NRect&&(identical(other.x, x) || other.x == x)&&(identical(other.y, y) || other.y == y)&&(identical(other.w, w) || other.w == w)&&(identical(other.h, h) || other.h == h));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,x,y,w,h);
}

@override
String toString() {
    return 'NRect(x: $x, y: $y, w: $w, h: $h)';
}


}

/// @nodoc
abstract mixin class _$NRectCopyWith<$Res> implements $NRectCopyWith<$Res> {
  factory _$NRectCopyWith(_NRect value, $Res Function(_NRect) _then) = __$NRectCopyWithImpl;
@override @useResult
$Res call({
 double x, double y, double w, double h
});




}
/// @nodoc
class __$NRectCopyWithImpl<$Res>
    implements _$NRectCopyWith<$Res> {
  __$NRectCopyWithImpl(this._self, this._then);

  final _NRect _self;
  final $Res Function(_NRect) _then;

/// Create a copy of NRect
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? x = null,Object? y = null,Object? w = null,Object? h = null,}) {
  return _then(_NRect(
null == x ? _self.x : x // ignore: cast_nullable_to_non_nullable
as double,null == y ? _self.y : y // ignore: cast_nullable_to_non_nullable
as double,null == w ? _self.w : w // ignore: cast_nullable_to_non_nullable
as double,null == h ? _self.h : h // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
