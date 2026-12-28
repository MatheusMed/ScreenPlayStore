// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shot_document.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ShadowSpec {

 int get color; double get blur; double get dx; double get dy;
/// Create a copy of ShadowSpec
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShadowSpecCopyWith<ShadowSpec> get copyWith => _$ShadowSpecCopyWithImpl<ShadowSpec>(this as ShadowSpec, _$identity);

  /// Serializes this ShadowSpec to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShadowSpec;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShadowSpec&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.blur, _this.blur) || other.blur == _this.blur)&&(identical(other.dx, _this.dx) || other.dx == _this.dx)&&(identical(other.dy, _this.dy) || other.dy == _this.dy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShadowSpec;
  return Object.hash(runtimeType,_this.color,_this.blur,_this.dx,_this.dy);
}

@override
String toString() {
  final _this = this as ShadowSpec;
  return 'ShadowSpec(color: ${_this.color}, blur: ${_this.blur}, dx: ${_this.dx}, dy: ${_this.dy})';
}


}

/// @nodoc
abstract mixin class $ShadowSpecCopyWith<$Res>  {
  factory $ShadowSpecCopyWith(ShadowSpec value, $Res Function(ShadowSpec) _then) = _$ShadowSpecCopyWithImpl;
@useResult
$Res call({
 int color, double blur, double dx, double dy
});




}
/// @nodoc
class _$ShadowSpecCopyWithImpl<$Res>
    implements $ShadowSpecCopyWith<$Res> {
  _$ShadowSpecCopyWithImpl(this._self, this._then);

  final ShadowSpec _self;
  final $Res Function(ShadowSpec) _then;

/// Create a copy of ShadowSpec
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? color = null,Object? blur = null,Object? dx = null,Object? dy = null,}) {
  return _then(ShadowSpec(
color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,blur: null == blur ? _self.blur : blur // ignore: cast_nullable_to_non_nullable
as double,dx: null == dx ? _self.dx : dx // ignore: cast_nullable_to_non_nullable
as double,dy: null == dy ? _self.dy : dy // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [ShadowSpec].
extension ShadowSpecPatterns on ShadowSpec {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShadowSpec value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShadowSpec() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShadowSpec value)  $default,){
final _that = this;
switch (_that) {
case _ShadowSpec():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShadowSpec value)?  $default,){
final _that = this;
switch (_that) {
case _ShadowSpec() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int color,  double blur,  double dx,  double dy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShadowSpec() when $default != null:
return $default(_that.color,_that.blur,_that.dx,_that.dy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int color,  double blur,  double dx,  double dy)  $default,) {final _that = this;
switch (_that) {
case _ShadowSpec():
return $default(_that.color,_that.blur,_that.dx,_that.dy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int color,  double blur,  double dx,  double dy)?  $default,) {final _that = this;
switch (_that) {
case _ShadowSpec() when $default != null:
return $default(_that.color,_that.blur,_that.dx,_that.dy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShadowSpec implements ShadowSpec {
  const _ShadowSpec({this.color = 0x66000000, this.blur = 0.02, this.dx = 0.0, this.dy = 0.012});
  factory _ShadowSpec.fromJson(Map<String, dynamic> json) => _$ShadowSpecFromJson(json);

@override@JsonKey() final  int color;
@override@JsonKey() final  double blur;
@override@JsonKey() final  double dx;
@override@JsonKey() final  double dy;

/// Create a copy of ShadowSpec
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShadowSpecCopyWith<_ShadowSpec> get copyWith => __$ShadowSpecCopyWithImpl<_ShadowSpec>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShadowSpecToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShadowSpec&&(identical(other.color, color) || other.color == color)&&(identical(other.blur, blur) || other.blur == blur)&&(identical(other.dx, dx) || other.dx == dx)&&(identical(other.dy, dy) || other.dy == dy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,color,blur,dx,dy);
}

@override
String toString() {
    return 'ShadowSpec(color: $color, blur: $blur, dx: $dx, dy: $dy)';
}


}

/// @nodoc
abstract mixin class _$ShadowSpecCopyWith<$Res> implements $ShadowSpecCopyWith<$Res> {
  factory _$ShadowSpecCopyWith(_ShadowSpec value, $Res Function(_ShadowSpec) _then) = __$ShadowSpecCopyWithImpl;
@override @useResult
$Res call({
 int color, double blur, double dx, double dy
});




}
/// @nodoc
class __$ShadowSpecCopyWithImpl<$Res>
    implements _$ShadowSpecCopyWith<$Res> {
  __$ShadowSpecCopyWithImpl(this._self, this._then);

  final _ShadowSpec _self;
  final $Res Function(_ShadowSpec) _then;

/// Create a copy of ShadowSpec
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? color = null,Object? blur = null,Object? dx = null,Object? dy = null,}) {
  return _then(_ShadowSpec(
color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,blur: null == blur ? _self.blur : blur // ignore: cast_nullable_to_non_nullable
as double,dx: null == dx ? _self.dx : dx // ignore: cast_nullable_to_non_nullable
as double,dy: null == dy ? _self.dy : dy // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$CleanStatusBar {

/// Altura da barra em relação à altura do print.
 double get height; int get background; int get foreground; String get time;
/// Create a copy of CleanStatusBar
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleanStatusBarCopyWith<CleanStatusBar> get copyWith => _$CleanStatusBarCopyWithImpl<CleanStatusBar>(this as CleanStatusBar, _$identity);

  /// Serializes this CleanStatusBar to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CleanStatusBar;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CleanStatusBar&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.background, _this.background) || other.background == _this.background)&&(identical(other.foreground, _this.foreground) || other.foreground == _this.foreground)&&(identical(other.time, _this.time) || other.time == _this.time));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CleanStatusBar;
  return Object.hash(runtimeType,_this.height,_this.background,_this.foreground,_this.time);
}

@override
String toString() {
  final _this = this as CleanStatusBar;
  return 'CleanStatusBar(height: ${_this.height}, background: ${_this.background}, foreground: ${_this.foreground}, time: ${_this.time})';
}


}

/// @nodoc
abstract mixin class $CleanStatusBarCopyWith<$Res>  {
  factory $CleanStatusBarCopyWith(CleanStatusBar value, $Res Function(CleanStatusBar) _then) = _$CleanStatusBarCopyWithImpl;
@useResult
$Res call({
 double height, int background, int foreground, String time
});




}
/// @nodoc
class _$CleanStatusBarCopyWithImpl<$Res>
    implements $CleanStatusBarCopyWith<$Res> {
  _$CleanStatusBarCopyWithImpl(this._self, this._then);

  final CleanStatusBar _self;
  final $Res Function(CleanStatusBar) _then;

/// Create a copy of CleanStatusBar
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? height = null,Object? background = null,Object? foreground = null,Object? time = null,}) {
  return _then(CleanStatusBar(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,background: null == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as int,foreground: null == foreground ? _self.foreground : foreground // ignore: cast_nullable_to_non_nullable
as int,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CleanStatusBar].
extension CleanStatusBarPatterns on CleanStatusBar {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CleanStatusBar value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CleanStatusBar() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CleanStatusBar value)  $default,){
final _that = this;
switch (_that) {
case _CleanStatusBar():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CleanStatusBar value)?  $default,){
final _that = this;
switch (_that) {
case _CleanStatusBar() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double height,  int background,  int foreground,  String time)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CleanStatusBar() when $default != null:
return $default(_that.height,_that.background,_that.foreground,_that.time);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double height,  int background,  int foreground,  String time)  $default,) {final _that = this;
switch (_that) {
case _CleanStatusBar():
return $default(_that.height,_that.background,_that.foreground,_that.time);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double height,  int background,  int foreground,  String time)?  $default,) {final _that = this;
switch (_that) {
case _CleanStatusBar() when $default != null:
return $default(_that.height,_that.background,_that.foreground,_that.time);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CleanStatusBar implements CleanStatusBar {
  const _CleanStatusBar({required this.height, required this.background, required this.foreground, this.time = '9:41'});
  factory _CleanStatusBar.fromJson(Map<String, dynamic> json) => _$CleanStatusBarFromJson(json);

/// Altura da barra em relação à altura do print.
@override final  double height;
@override final  int background;
@override final  int foreground;
@override@JsonKey() final  String time;

/// Create a copy of CleanStatusBar
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CleanStatusBarCopyWith<_CleanStatusBar> get copyWith => __$CleanStatusBarCopyWithImpl<_CleanStatusBar>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CleanStatusBarToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CleanStatusBar&&(identical(other.height, height) || other.height == height)&&(identical(other.background, background) || other.background == background)&&(identical(other.foreground, foreground) || other.foreground == foreground)&&(identical(other.time, time) || other.time == time));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,height,background,foreground,time);
}

@override
String toString() {
    return 'CleanStatusBar(height: $height, background: $background, foreground: $foreground, time: $time)';
}


}

/// @nodoc
abstract mixin class _$CleanStatusBarCopyWith<$Res> implements $CleanStatusBarCopyWith<$Res> {
  factory _$CleanStatusBarCopyWith(_CleanStatusBar value, $Res Function(_CleanStatusBar) _then) = __$CleanStatusBarCopyWithImpl;
@override @useResult
$Res call({
 double height, int background, int foreground, String time
});




}
/// @nodoc
class __$CleanStatusBarCopyWithImpl<$Res>
    implements _$CleanStatusBarCopyWith<$Res> {
  __$CleanStatusBarCopyWithImpl(this._self, this._then);

  final _CleanStatusBar _self;
  final $Res Function(_CleanStatusBar) _then;

/// Create a copy of CleanStatusBar
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? height = null,Object? background = null,Object? foreground = null,Object? time = null,}) {
  return _then(_CleanStatusBar(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as double,background: null == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as int,foreground: null == foreground ? _self.foreground : foreground // ignore: cast_nullable_to_non_nullable
as int,time: null == time ? _self.time : time // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

ShotBackground _$ShotBackgroundFromJson(
  Map<String, dynamic> json
) {
        switch (json['type']) {
                  case 'solid':
          return SolidBackground.fromJson(
            json
          );
                case 'gradient':
          return GradientBackground.fromJson(
            json
          );
                case 'pattern':
          return PatternBackground.fromJson(
            json
          );
                case 'image':
          return ImageBackground.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'type',
  'ShotBackground',
  'Invalid union type "${json['type']}"!'
);
        }
      
}

/// @nodoc
mixin _$ShotBackground {



  /// Serializes this ShotBackground to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ShotBackground);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ShotBackground()';
}


}

/// @nodoc
class $ShotBackgroundCopyWith<$Res>  {
$ShotBackgroundCopyWith(ShotBackground _, $Res Function(ShotBackground) __);
}


/// Adds pattern-matching-related methods to [ShotBackground].
extension ShotBackgroundPatterns on ShotBackground {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SolidBackground value)?  solid,TResult Function( GradientBackground value)?  gradient,TResult Function( PatternBackground value)?  pattern,TResult Function( ImageBackground value)?  image,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SolidBackground() when solid != null:
return solid(_that);case GradientBackground() when gradient != null:
return gradient(_that);case PatternBackground() when pattern != null:
return pattern(_that);case ImageBackground() when image != null:
return image(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SolidBackground value)  solid,required TResult Function( GradientBackground value)  gradient,required TResult Function( PatternBackground value)  pattern,required TResult Function( ImageBackground value)  image,}){
final _that = this;
switch (_that) {
case SolidBackground():
return solid(_that);case GradientBackground():
return gradient(_that);case PatternBackground():
return pattern(_that);case ImageBackground():
return image(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SolidBackground value)?  solid,TResult? Function( GradientBackground value)?  gradient,TResult? Function( PatternBackground value)?  pattern,TResult? Function( ImageBackground value)?  image,}){
final _that = this;
switch (_that) {
case SolidBackground() when solid != null:
return solid(_that);case GradientBackground() when gradient != null:
return gradient(_that);case PatternBackground() when pattern != null:
return pattern(_that);case ImageBackground() when image != null:
return image(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int color)?  solid,TResult Function( List<int> colors,  double angle,  int slice,  int slices)?  gradient,TResult Function( PatternKind kind,  int color,  int foreground,  double scale,  int slice,  int slices)?  pattern,TResult Function( String assetId,  double blur,  double dim)?  image,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SolidBackground() when solid != null:
return solid(_that.color);case GradientBackground() when gradient != null:
return gradient(_that.colors,_that.angle,_that.slice,_that.slices);case PatternBackground() when pattern != null:
return pattern(_that.kind,_that.color,_that.foreground,_that.scale,_that.slice,_that.slices);case ImageBackground() when image != null:
return image(_that.assetId,_that.blur,_that.dim);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int color)  solid,required TResult Function( List<int> colors,  double angle,  int slice,  int slices)  gradient,required TResult Function( PatternKind kind,  int color,  int foreground,  double scale,  int slice,  int slices)  pattern,required TResult Function( String assetId,  double blur,  double dim)  image,}) {final _that = this;
switch (_that) {
case SolidBackground():
return solid(_that.color);case GradientBackground():
return gradient(_that.colors,_that.angle,_that.slice,_that.slices);case PatternBackground():
return pattern(_that.kind,_that.color,_that.foreground,_that.scale,_that.slice,_that.slices);case ImageBackground():
return image(_that.assetId,_that.blur,_that.dim);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int color)?  solid,TResult? Function( List<int> colors,  double angle,  int slice,  int slices)?  gradient,TResult? Function( PatternKind kind,  int color,  int foreground,  double scale,  int slice,  int slices)?  pattern,TResult? Function( String assetId,  double blur,  double dim)?  image,}) {final _that = this;
switch (_that) {
case SolidBackground() when solid != null:
return solid(_that.color);case GradientBackground() when gradient != null:
return gradient(_that.colors,_that.angle,_that.slice,_that.slices);case PatternBackground() when pattern != null:
return pattern(_that.kind,_that.color,_that.foreground,_that.scale,_that.slice,_that.slices);case ImageBackground() when image != null:
return image(_that.assetId,_that.blur,_that.dim);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class SolidBackground implements ShotBackground {
  const SolidBackground({required this.color,  String? $type}): $type = $type ?? 'solid';
  factory SolidBackground.fromJson(Map<String, dynamic> json) => _$SolidBackgroundFromJson(json);

 final  int color;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of ShotBackground
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SolidBackgroundCopyWith<SolidBackground> get copyWith => _$SolidBackgroundCopyWithImpl<SolidBackground>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SolidBackgroundToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SolidBackground&&(identical(other.color, color) || other.color == color));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,color);
}

@override
String toString() {
    return 'ShotBackground.solid(color: $color)';
}


}

/// @nodoc
abstract mixin class $SolidBackgroundCopyWith<$Res> implements $ShotBackgroundCopyWith<$Res> {
  factory $SolidBackgroundCopyWith(SolidBackground value, $Res Function(SolidBackground) _then) = _$SolidBackgroundCopyWithImpl;
@useResult
$Res call({
 int color
});




}
/// @nodoc
class _$SolidBackgroundCopyWithImpl<$Res>
    implements $SolidBackgroundCopyWith<$Res> {
  _$SolidBackgroundCopyWithImpl(this._self, this._then);

  final SolidBackground _self;
  final $Res Function(SolidBackground) _then;

/// Create a copy of ShotBackground
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? color = null,}) {
  return _then(SolidBackground(
color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable()

class GradientBackground implements ShotBackground {
  const GradientBackground({required  List<int> colors, this.angle = 90.0, this.slice = 0, this.slices = 1,  String? $type}): _colors = colors,$type = $type ?? 'gradient';
  factory GradientBackground.fromJson(Map<String, dynamic> json) => _$GradientBackgroundFromJson(json);

 final  List<int> _colors;
 List<int> get colors {
  if (_colors is EqualUnmodifiableListView) return _colors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_colors);
}

/// Ângulo em graus; 0 é da esquerda para a direita e 90 de cima para baixo.
@JsonKey() final  double angle;
@JsonKey() final  int slice;
@JsonKey() final  int slices;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of ShotBackground
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GradientBackgroundCopyWith<GradientBackground> get copyWith => _$GradientBackgroundCopyWithImpl<GradientBackground>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GradientBackgroundToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is GradientBackground&&const DeepCollectionEquality().equals(other.colors, _colors)&&(identical(other.angle, angle) || other.angle == angle)&&(identical(other.slice, slice) || other.slice == slice)&&(identical(other.slices, slices) || other.slices == slices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_colors),angle,slice,slices);
}

@override
String toString() {
    return 'ShotBackground.gradient(colors: $colors, angle: $angle, slice: $slice, slices: $slices)';
}


}

/// @nodoc
abstract mixin class $GradientBackgroundCopyWith<$Res> implements $ShotBackgroundCopyWith<$Res> {
  factory $GradientBackgroundCopyWith(GradientBackground value, $Res Function(GradientBackground) _then) = _$GradientBackgroundCopyWithImpl;
@useResult
$Res call({
 List<int> colors, double angle, int slice, int slices
});




}
/// @nodoc
class _$GradientBackgroundCopyWithImpl<$Res>
    implements $GradientBackgroundCopyWith<$Res> {
  _$GradientBackgroundCopyWithImpl(this._self, this._then);

  final GradientBackground _self;
  final $Res Function(GradientBackground) _then;

/// Create a copy of ShotBackground
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? colors = null,Object? angle = null,Object? slice = null,Object? slices = null,}) {
  return _then(GradientBackground(
colors: null == colors ? _self._colors : colors // ignore: cast_nullable_to_non_nullable
as List<int>,angle: null == angle ? _self.angle : angle // ignore: cast_nullable_to_non_nullable
as double,slice: null == slice ? _self.slice : slice // ignore: cast_nullable_to_non_nullable
as int,slices: null == slices ? _self.slices : slices // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable()

class PatternBackground implements ShotBackground {
  const PatternBackground({required this.kind, required this.color, required this.foreground, this.scale = 0.08, this.slice = 0, this.slices = 1,  String? $type}): $type = $type ?? 'pattern';
  factory PatternBackground.fromJson(Map<String, dynamic> json) => _$PatternBackgroundFromJson(json);

 final  PatternKind kind;
 final  int color;
 final  int foreground;
/// Tamanho do motivo em relação à largura da imagem.
@JsonKey() final  double scale;
@JsonKey() final  int slice;
@JsonKey() final  int slices;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of ShotBackground
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PatternBackgroundCopyWith<PatternBackground> get copyWith => _$PatternBackgroundCopyWithImpl<PatternBackground>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PatternBackgroundToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PatternBackground&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.color, color) || other.color == color)&&(identical(other.foreground, foreground) || other.foreground == foreground)&&(identical(other.scale, scale) || other.scale == scale)&&(identical(other.slice, slice) || other.slice == slice)&&(identical(other.slices, slices) || other.slices == slices));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,color,foreground,scale,slice,slices);
}

@override
String toString() {
    return 'ShotBackground.pattern(kind: $kind, color: $color, foreground: $foreground, scale: $scale, slice: $slice, slices: $slices)';
}


}

/// @nodoc
abstract mixin class $PatternBackgroundCopyWith<$Res> implements $ShotBackgroundCopyWith<$Res> {
  factory $PatternBackgroundCopyWith(PatternBackground value, $Res Function(PatternBackground) _then) = _$PatternBackgroundCopyWithImpl;
@useResult
$Res call({
 PatternKind kind, int color, int foreground, double scale, int slice, int slices
});




}
/// @nodoc
class _$PatternBackgroundCopyWithImpl<$Res>
    implements $PatternBackgroundCopyWith<$Res> {
  _$PatternBackgroundCopyWithImpl(this._self, this._then);

  final PatternBackground _self;
  final $Res Function(PatternBackground) _then;

/// Create a copy of ShotBackground
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? color = null,Object? foreground = null,Object? scale = null,Object? slice = null,Object? slices = null,}) {
  return _then(PatternBackground(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as PatternKind,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,foreground: null == foreground ? _self.foreground : foreground // ignore: cast_nullable_to_non_nullable
as int,scale: null == scale ? _self.scale : scale // ignore: cast_nullable_to_non_nullable
as double,slice: null == slice ? _self.slice : slice // ignore: cast_nullable_to_non_nullable
as int,slices: null == slices ? _self.slices : slices // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
@JsonSerializable()

class ImageBackground implements ShotBackground {
  const ImageBackground({required this.assetId, this.blur = 0.0, this.dim = 0.0,  String? $type}): $type = $type ?? 'image';
  factory ImageBackground.fromJson(Map<String, dynamic> json) => _$ImageBackgroundFromJson(json);

 final  String assetId;
@JsonKey() final  double blur;
/// Escurecimento de 0 a 1 para manter a frase legível.
@JsonKey() final  double dim;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of ShotBackground
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImageBackgroundCopyWith<ImageBackground> get copyWith => _$ImageBackgroundCopyWithImpl<ImageBackground>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ImageBackgroundToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImageBackground&&(identical(other.assetId, assetId) || other.assetId == assetId)&&(identical(other.blur, blur) || other.blur == blur)&&(identical(other.dim, dim) || other.dim == dim));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,assetId,blur,dim);
}

@override
String toString() {
    return 'ShotBackground.image(assetId: $assetId, blur: $blur, dim: $dim)';
}


}

/// @nodoc
abstract mixin class $ImageBackgroundCopyWith<$Res> implements $ShotBackgroundCopyWith<$Res> {
  factory $ImageBackgroundCopyWith(ImageBackground value, $Res Function(ImageBackground) _then) = _$ImageBackgroundCopyWithImpl;
@useResult
$Res call({
 String assetId, double blur, double dim
});




}
/// @nodoc
class _$ImageBackgroundCopyWithImpl<$Res>
    implements $ImageBackgroundCopyWith<$Res> {
  _$ImageBackgroundCopyWithImpl(this._self, this._then);

  final ImageBackground _self;
  final $Res Function(ImageBackground) _then;

/// Create a copy of ShotBackground
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? assetId = null,Object? blur = null,Object? dim = null,}) {
  return _then(ImageBackground(
assetId: null == assetId ? _self.assetId : assetId // ignore: cast_nullable_to_non_nullable
as String,blur: null == blur ? _self.blur : blur // ignore: cast_nullable_to_non_nullable
as double,dim: null == dim ? _self.dim : dim // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

ShotLayer _$ShotLayerFromJson(
  Map<String, dynamic> json
) {
        switch (json['type']) {
                  case 'screenshot':
          return ScreenshotLayer.fromJson(
            json
          );
                case 'text':
          return TextLayer.fromJson(
            json
          );
                case 'highlight':
          return HighlightLayer.fromJson(
            json
          );
                case 'shape':
          return ShapeLayer.fromJson(
            json
          );
                case 'blur':
          return BlurLayer.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'type',
  'ShotLayer',
  'Invalid union type "${json['type']}"!'
);
        }
      
}

/// @nodoc
mixin _$ShotLayer {

 String get id; bool get visible; bool get locked;
/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShotLayerCopyWith<ShotLayer> get copyWith => _$ShotLayerCopyWithImpl<ShotLayer>(this as ShotLayer, _$identity);

  /// Serializes this ShotLayer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShotLayer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShotLayer&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.visible, _this.visible) || other.visible == _this.visible)&&(identical(other.locked, _this.locked) || other.locked == _this.locked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShotLayer;
  return Object.hash(runtimeType,_this.id,_this.visible,_this.locked);
}

@override
String toString() {
  final _this = this as ShotLayer;
  return 'ShotLayer(id: ${_this.id}, visible: ${_this.visible}, locked: ${_this.locked})';
}


}

/// @nodoc
abstract mixin class $ShotLayerCopyWith<$Res>  {
  factory $ShotLayerCopyWith(ShotLayer value, $Res Function(ShotLayer) _then) = _$ShotLayerCopyWithImpl;
@useResult
$Res call({
 String id, bool visible, bool locked
});




}
/// @nodoc
class _$ShotLayerCopyWithImpl<$Res>
    implements $ShotLayerCopyWith<$Res> {
  _$ShotLayerCopyWithImpl(this._self, this._then);

  final ShotLayer _self;
  final $Res Function(ShotLayer) _then;

/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? visible = null,Object? locked = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,visible: null == visible ? _self.visible : visible // ignore: cast_nullable_to_non_nullable
as bool,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ShotLayer].
extension ShotLayerPatterns on ShotLayer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ScreenshotLayer value)?  screenshot,TResult Function( TextLayer value)?  text,TResult Function( HighlightLayer value)?  highlight,TResult Function( ShapeLayer value)?  shape,TResult Function( BlurLayer value)?  blur,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ScreenshotLayer() when screenshot != null:
return screenshot(_that);case TextLayer() when text != null:
return text(_that);case HighlightLayer() when highlight != null:
return highlight(_that);case ShapeLayer() when shape != null:
return shape(_that);case BlurLayer() when blur != null:
return blur(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ScreenshotLayer value)  screenshot,required TResult Function( TextLayer value)  text,required TResult Function( HighlightLayer value)  highlight,required TResult Function( ShapeLayer value)  shape,required TResult Function( BlurLayer value)  blur,}){
final _that = this;
switch (_that) {
case ScreenshotLayer():
return screenshot(_that);case TextLayer():
return text(_that);case HighlightLayer():
return highlight(_that);case ShapeLayer():
return shape(_that);case BlurLayer():
return blur(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ScreenshotLayer value)?  screenshot,TResult? Function( TextLayer value)?  text,TResult? Function( HighlightLayer value)?  highlight,TResult? Function( ShapeLayer value)?  shape,TResult? Function( BlurLayer value)?  blur,}){
final _that = this;
switch (_that) {
case ScreenshotLayer() when screenshot != null:
return screenshot(_that);case TextLayer() when text != null:
return text(_that);case HighlightLayer() when highlight != null:
return highlight(_that);case ShapeLayer() when shape != null:
return shape(_that);case BlurLayer() when blur != null:
return blur(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String id,  String assetId,  int sourceWidth,  int sourceHeight,  double cx,  double cy,  double width,  double rotation,  NRect crop,  FrameKind frame,  int frameColor,  double cornerRadius,  ShadowSpec? shadow,  CleanStatusBar? statusBar,  bool visible,  bool locked)?  screenshot,TResult Function( String id,  String text,  NRect rect,  String fontFamily,  double fontSize,  int weight,  int color,  TextAlignment align,  double letterSpacing,  double lineHeight,  double rotation,  ShadowSpec? shadow,  String? emphasis,  int emphasisColor,  List<String> suggestions,  bool visible,  bool locked)?  text,TResult Function( String id,  String targetId,  NRect region,  HighlightEffect effect,  double intensity,  int color,  bool visible,  bool locked)?  highlight,TResult Function( String id,  ShapeKind kind,  NRect rect,  int color,  bool filled,  double strokeWidth,  double rotation,  String label,  int labelColor,  bool visible,  bool locked)?  shape,TResult Function( String id,  String targetId,  NRect region,  double intensity,  bool visible,  bool locked)?  blur,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ScreenshotLayer() when screenshot != null:
return screenshot(_that.id,_that.assetId,_that.sourceWidth,_that.sourceHeight,_that.cx,_that.cy,_that.width,_that.rotation,_that.crop,_that.frame,_that.frameColor,_that.cornerRadius,_that.shadow,_that.statusBar,_that.visible,_that.locked);case TextLayer() when text != null:
return text(_that.id,_that.text,_that.rect,_that.fontFamily,_that.fontSize,_that.weight,_that.color,_that.align,_that.letterSpacing,_that.lineHeight,_that.rotation,_that.shadow,_that.emphasis,_that.emphasisColor,_that.suggestions,_that.visible,_that.locked);case HighlightLayer() when highlight != null:
return highlight(_that.id,_that.targetId,_that.region,_that.effect,_that.intensity,_that.color,_that.visible,_that.locked);case ShapeLayer() when shape != null:
return shape(_that.id,_that.kind,_that.rect,_that.color,_that.filled,_that.strokeWidth,_that.rotation,_that.label,_that.labelColor,_that.visible,_that.locked);case BlurLayer() when blur != null:
return blur(_that.id,_that.targetId,_that.region,_that.intensity,_that.visible,_that.locked);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String id,  String assetId,  int sourceWidth,  int sourceHeight,  double cx,  double cy,  double width,  double rotation,  NRect crop,  FrameKind frame,  int frameColor,  double cornerRadius,  ShadowSpec? shadow,  CleanStatusBar? statusBar,  bool visible,  bool locked)  screenshot,required TResult Function( String id,  String text,  NRect rect,  String fontFamily,  double fontSize,  int weight,  int color,  TextAlignment align,  double letterSpacing,  double lineHeight,  double rotation,  ShadowSpec? shadow,  String? emphasis,  int emphasisColor,  List<String> suggestions,  bool visible,  bool locked)  text,required TResult Function( String id,  String targetId,  NRect region,  HighlightEffect effect,  double intensity,  int color,  bool visible,  bool locked)  highlight,required TResult Function( String id,  ShapeKind kind,  NRect rect,  int color,  bool filled,  double strokeWidth,  double rotation,  String label,  int labelColor,  bool visible,  bool locked)  shape,required TResult Function( String id,  String targetId,  NRect region,  double intensity,  bool visible,  bool locked)  blur,}) {final _that = this;
switch (_that) {
case ScreenshotLayer():
return screenshot(_that.id,_that.assetId,_that.sourceWidth,_that.sourceHeight,_that.cx,_that.cy,_that.width,_that.rotation,_that.crop,_that.frame,_that.frameColor,_that.cornerRadius,_that.shadow,_that.statusBar,_that.visible,_that.locked);case TextLayer():
return text(_that.id,_that.text,_that.rect,_that.fontFamily,_that.fontSize,_that.weight,_that.color,_that.align,_that.letterSpacing,_that.lineHeight,_that.rotation,_that.shadow,_that.emphasis,_that.emphasisColor,_that.suggestions,_that.visible,_that.locked);case HighlightLayer():
return highlight(_that.id,_that.targetId,_that.region,_that.effect,_that.intensity,_that.color,_that.visible,_that.locked);case ShapeLayer():
return shape(_that.id,_that.kind,_that.rect,_that.color,_that.filled,_that.strokeWidth,_that.rotation,_that.label,_that.labelColor,_that.visible,_that.locked);case BlurLayer():
return blur(_that.id,_that.targetId,_that.region,_that.intensity,_that.visible,_that.locked);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String id,  String assetId,  int sourceWidth,  int sourceHeight,  double cx,  double cy,  double width,  double rotation,  NRect crop,  FrameKind frame,  int frameColor,  double cornerRadius,  ShadowSpec? shadow,  CleanStatusBar? statusBar,  bool visible,  bool locked)?  screenshot,TResult? Function( String id,  String text,  NRect rect,  String fontFamily,  double fontSize,  int weight,  int color,  TextAlignment align,  double letterSpacing,  double lineHeight,  double rotation,  ShadowSpec? shadow,  String? emphasis,  int emphasisColor,  List<String> suggestions,  bool visible,  bool locked)?  text,TResult? Function( String id,  String targetId,  NRect region,  HighlightEffect effect,  double intensity,  int color,  bool visible,  bool locked)?  highlight,TResult? Function( String id,  ShapeKind kind,  NRect rect,  int color,  bool filled,  double strokeWidth,  double rotation,  String label,  int labelColor,  bool visible,  bool locked)?  shape,TResult? Function( String id,  String targetId,  NRect region,  double intensity,  bool visible,  bool locked)?  blur,}) {final _that = this;
switch (_that) {
case ScreenshotLayer() when screenshot != null:
return screenshot(_that.id,_that.assetId,_that.sourceWidth,_that.sourceHeight,_that.cx,_that.cy,_that.width,_that.rotation,_that.crop,_that.frame,_that.frameColor,_that.cornerRadius,_that.shadow,_that.statusBar,_that.visible,_that.locked);case TextLayer() when text != null:
return text(_that.id,_that.text,_that.rect,_that.fontFamily,_that.fontSize,_that.weight,_that.color,_that.align,_that.letterSpacing,_that.lineHeight,_that.rotation,_that.shadow,_that.emphasis,_that.emphasisColor,_that.suggestions,_that.visible,_that.locked);case HighlightLayer() when highlight != null:
return highlight(_that.id,_that.targetId,_that.region,_that.effect,_that.intensity,_that.color,_that.visible,_that.locked);case ShapeLayer() when shape != null:
return shape(_that.id,_that.kind,_that.rect,_that.color,_that.filled,_that.strokeWidth,_that.rotation,_that.label,_that.labelColor,_that.visible,_that.locked);case BlurLayer() when blur != null:
return blur(_that.id,_that.targetId,_that.region,_that.intensity,_that.visible,_that.locked);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class ScreenshotLayer extends ShotLayer {
  const ScreenshotLayer({required this.id, required this.assetId, required this.sourceWidth, required this.sourceHeight, this.cx = 0.5, this.cy = 0.5, this.width = 0.7, this.rotation = 0.0, this.crop = NRect.full, this.frame = FrameKind.phone, this.frameColor = 0xff1b1b1f, this.cornerRadius = 0.09, this.shadow, this.statusBar, this.visible = true, this.locked = false,  String? $type}): $type = $type ?? 'screenshot',super._();
  factory ScreenshotLayer.fromJson(Map<String, dynamic> json) => _$ScreenshotLayerFromJson(json);

@override final  String id;
 final  String assetId;
 final  int sourceWidth;
 final  int sourceHeight;
@JsonKey() final  double cx;
@JsonKey() final  double cy;
@JsonKey() final  double width;
@JsonKey() final  double rotation;
@JsonKey() final  NRect crop;
@JsonKey() final  FrameKind frame;
@JsonKey() final  int frameColor;
/// Raio dos cantos em relação à largura do conjunto.
@JsonKey() final  double cornerRadius;
 final  ShadowSpec? shadow;
 final  CleanStatusBar? statusBar;
@override@JsonKey() final  bool visible;
@override@JsonKey() final  bool locked;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScreenshotLayerCopyWith<ScreenshotLayer> get copyWith => _$ScreenshotLayerCopyWithImpl<ScreenshotLayer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScreenshotLayerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ScreenshotLayer&&(identical(other.id, id) || other.id == id)&&(identical(other.assetId, assetId) || other.assetId == assetId)&&(identical(other.sourceWidth, sourceWidth) || other.sourceWidth == sourceWidth)&&(identical(other.sourceHeight, sourceHeight) || other.sourceHeight == sourceHeight)&&(identical(other.cx, cx) || other.cx == cx)&&(identical(other.cy, cy) || other.cy == cy)&&(identical(other.width, width) || other.width == width)&&(identical(other.rotation, rotation) || other.rotation == rotation)&&(identical(other.crop, crop) || other.crop == crop)&&(identical(other.frame, frame) || other.frame == frame)&&(identical(other.frameColor, frameColor) || other.frameColor == frameColor)&&(identical(other.cornerRadius, cornerRadius) || other.cornerRadius == cornerRadius)&&(identical(other.shadow, shadow) || other.shadow == shadow)&&(identical(other.statusBar, statusBar) || other.statusBar == statusBar)&&(identical(other.visible, visible) || other.visible == visible)&&(identical(other.locked, locked) || other.locked == locked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,assetId,sourceWidth,sourceHeight,cx,cy,width,rotation,crop,frame,frameColor,cornerRadius,shadow,statusBar,visible,locked);
}

@override
String toString() {
    return 'ShotLayer.screenshot(id: $id, assetId: $assetId, sourceWidth: $sourceWidth, sourceHeight: $sourceHeight, cx: $cx, cy: $cy, width: $width, rotation: $rotation, crop: $crop, frame: $frame, frameColor: $frameColor, cornerRadius: $cornerRadius, shadow: $shadow, statusBar: $statusBar, visible: $visible, locked: $locked)';
}


}

/// @nodoc
abstract mixin class $ScreenshotLayerCopyWith<$Res> implements $ShotLayerCopyWith<$Res> {
  factory $ScreenshotLayerCopyWith(ScreenshotLayer value, $Res Function(ScreenshotLayer) _then) = _$ScreenshotLayerCopyWithImpl;
@override @useResult
$Res call({
 String id, String assetId, int sourceWidth, int sourceHeight, double cx, double cy, double width, double rotation, NRect crop, FrameKind frame, int frameColor, double cornerRadius, ShadowSpec? shadow, CleanStatusBar? statusBar, bool visible, bool locked
});


$NRectCopyWith<$Res> get crop;$ShadowSpecCopyWith<$Res>? get shadow;$CleanStatusBarCopyWith<$Res>? get statusBar;

}
/// @nodoc
class _$ScreenshotLayerCopyWithImpl<$Res>
    implements $ScreenshotLayerCopyWith<$Res> {
  _$ScreenshotLayerCopyWithImpl(this._self, this._then);

  final ScreenshotLayer _self;
  final $Res Function(ScreenshotLayer) _then;

/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? assetId = null,Object? sourceWidth = null,Object? sourceHeight = null,Object? cx = null,Object? cy = null,Object? width = null,Object? rotation = null,Object? crop = null,Object? frame = null,Object? frameColor = null,Object? cornerRadius = null,Object? shadow = freezed,Object? statusBar = freezed,Object? visible = null,Object? locked = null,}) {
  return _then(ScreenshotLayer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,assetId: null == assetId ? _self.assetId : assetId // ignore: cast_nullable_to_non_nullable
as String,sourceWidth: null == sourceWidth ? _self.sourceWidth : sourceWidth // ignore: cast_nullable_to_non_nullable
as int,sourceHeight: null == sourceHeight ? _self.sourceHeight : sourceHeight // ignore: cast_nullable_to_non_nullable
as int,cx: null == cx ? _self.cx : cx // ignore: cast_nullable_to_non_nullable
as double,cy: null == cy ? _self.cy : cy // ignore: cast_nullable_to_non_nullable
as double,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as double,rotation: null == rotation ? _self.rotation : rotation // ignore: cast_nullable_to_non_nullable
as double,crop: null == crop ? _self.crop : crop // ignore: cast_nullable_to_non_nullable
as NRect,frame: null == frame ? _self.frame : frame // ignore: cast_nullable_to_non_nullable
as FrameKind,frameColor: null == frameColor ? _self.frameColor : frameColor // ignore: cast_nullable_to_non_nullable
as int,cornerRadius: null == cornerRadius ? _self.cornerRadius : cornerRadius // ignore: cast_nullable_to_non_nullable
as double,shadow: freezed == shadow ? _self.shadow : shadow // ignore: cast_nullable_to_non_nullable
as ShadowSpec?,statusBar: freezed == statusBar ? _self.statusBar : statusBar // ignore: cast_nullable_to_non_nullable
as CleanStatusBar?,visible: null == visible ? _self.visible : visible // ignore: cast_nullable_to_non_nullable
as bool,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NRectCopyWith<$Res> get crop {
  
  return $NRectCopyWith<$Res>(_self.crop, (value) {
    return _then(_self.copyWith(crop: value));
  });
}/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShadowSpecCopyWith<$Res>? get shadow {
    if (_self.shadow == null) {
    return null;
  }

  return $ShadowSpecCopyWith<$Res>(_self.shadow!, (value) {
    return _then(_self.copyWith(shadow: value));
  });
}/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CleanStatusBarCopyWith<$Res>? get statusBar {
    if (_self.statusBar == null) {
    return null;
  }

  return $CleanStatusBarCopyWith<$Res>(_self.statusBar!, (value) {
    return _then(_self.copyWith(statusBar: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class TextLayer extends ShotLayer {
  const TextLayer({required this.id, required this.text, required this.rect, this.fontFamily = 'Poppins', this.fontSize = 0.08, this.weight = 700, this.color = 0xffffffff, this.align = TextAlignment.center, this.letterSpacing = 0.0, this.lineHeight = 1.15, this.rotation = 0.0, this.shadow, this.emphasis, this.emphasisColor = 0xffffd54f,  List<String> suggestions = const <String>[], this.visible = true, this.locked = false,  String? $type}): _suggestions = suggestions,$type = $type ?? 'text',super._();
  factory TextLayer.fromJson(Map<String, dynamic> json) => _$TextLayerFromJson(json);

@override final  String id;
 final  String text;
/// Área disponível; a altura real vem da medição do texto.
 final  NRect rect;
@JsonKey() final  String fontFamily;
/// Tamanho da fonte em relação à largura da imagem.
@JsonKey() final  double fontSize;
@JsonKey() final  int weight;
@JsonKey() final  int color;
@JsonKey() final  TextAlignment align;
@JsonKey() final  double letterSpacing;
@JsonKey() final  double lineHeight;
@JsonKey() final  double rotation;
 final  ShadowSpec? shadow;
/// Palavra destacada com outra cor.
 final  String? emphasis;
@JsonKey() final  int emphasisColor;
 final  List<String> _suggestions;
@JsonKey() List<String> get suggestions {
  if (_suggestions is EqualUnmodifiableListView) return _suggestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestions);
}

@override@JsonKey() final  bool visible;
@override@JsonKey() final  bool locked;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TextLayerCopyWith<TextLayer> get copyWith => _$TextLayerCopyWithImpl<TextLayer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TextLayerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TextLayer&&(identical(other.id, id) || other.id == id)&&(identical(other.text, text) || other.text == text)&&(identical(other.rect, rect) || other.rect == rect)&&(identical(other.fontFamily, fontFamily) || other.fontFamily == fontFamily)&&(identical(other.fontSize, fontSize) || other.fontSize == fontSize)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.color, color) || other.color == color)&&(identical(other.align, align) || other.align == align)&&(identical(other.letterSpacing, letterSpacing) || other.letterSpacing == letterSpacing)&&(identical(other.lineHeight, lineHeight) || other.lineHeight == lineHeight)&&(identical(other.rotation, rotation) || other.rotation == rotation)&&(identical(other.shadow, shadow) || other.shadow == shadow)&&(identical(other.emphasis, emphasis) || other.emphasis == emphasis)&&(identical(other.emphasisColor, emphasisColor) || other.emphasisColor == emphasisColor)&&const DeepCollectionEquality().equals(other.suggestions, _suggestions)&&(identical(other.visible, visible) || other.visible == visible)&&(identical(other.locked, locked) || other.locked == locked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,text,rect,fontFamily,fontSize,weight,color,align,letterSpacing,lineHeight,rotation,shadow,emphasis,emphasisColor,const DeepCollectionEquality().hash(_suggestions),visible,locked);
}

@override
String toString() {
    return 'ShotLayer.text(id: $id, text: $text, rect: $rect, fontFamily: $fontFamily, fontSize: $fontSize, weight: $weight, color: $color, align: $align, letterSpacing: $letterSpacing, lineHeight: $lineHeight, rotation: $rotation, shadow: $shadow, emphasis: $emphasis, emphasisColor: $emphasisColor, suggestions: $suggestions, visible: $visible, locked: $locked)';
}


}

/// @nodoc
abstract mixin class $TextLayerCopyWith<$Res> implements $ShotLayerCopyWith<$Res> {
  factory $TextLayerCopyWith(TextLayer value, $Res Function(TextLayer) _then) = _$TextLayerCopyWithImpl;
@override @useResult
$Res call({
 String id, String text, NRect rect, String fontFamily, double fontSize, int weight, int color, TextAlignment align, double letterSpacing, double lineHeight, double rotation, ShadowSpec? shadow, String? emphasis, int emphasisColor, List<String> suggestions, bool visible, bool locked
});


$NRectCopyWith<$Res> get rect;$ShadowSpecCopyWith<$Res>? get shadow;

}
/// @nodoc
class _$TextLayerCopyWithImpl<$Res>
    implements $TextLayerCopyWith<$Res> {
  _$TextLayerCopyWithImpl(this._self, this._then);

  final TextLayer _self;
  final $Res Function(TextLayer) _then;

/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? text = null,Object? rect = null,Object? fontFamily = null,Object? fontSize = null,Object? weight = null,Object? color = null,Object? align = null,Object? letterSpacing = null,Object? lineHeight = null,Object? rotation = null,Object? shadow = freezed,Object? emphasis = freezed,Object? emphasisColor = null,Object? suggestions = null,Object? visible = null,Object? locked = null,}) {
  return _then(TextLayer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,rect: null == rect ? _self.rect : rect // ignore: cast_nullable_to_non_nullable
as NRect,fontFamily: null == fontFamily ? _self.fontFamily : fontFamily // ignore: cast_nullable_to_non_nullable
as String,fontSize: null == fontSize ? _self.fontSize : fontSize // ignore: cast_nullable_to_non_nullable
as double,weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as int,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,align: null == align ? _self.align : align // ignore: cast_nullable_to_non_nullable
as TextAlignment,letterSpacing: null == letterSpacing ? _self.letterSpacing : letterSpacing // ignore: cast_nullable_to_non_nullable
as double,lineHeight: null == lineHeight ? _self.lineHeight : lineHeight // ignore: cast_nullable_to_non_nullable
as double,rotation: null == rotation ? _self.rotation : rotation // ignore: cast_nullable_to_non_nullable
as double,shadow: freezed == shadow ? _self.shadow : shadow // ignore: cast_nullable_to_non_nullable
as ShadowSpec?,emphasis: freezed == emphasis ? _self.emphasis : emphasis // ignore: cast_nullable_to_non_nullable
as String?,emphasisColor: null == emphasisColor ? _self.emphasisColor : emphasisColor // ignore: cast_nullable_to_non_nullable
as int,suggestions: null == suggestions ? _self._suggestions : suggestions // ignore: cast_nullable_to_non_nullable
as List<String>,visible: null == visible ? _self.visible : visible // ignore: cast_nullable_to_non_nullable
as bool,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NRectCopyWith<$Res> get rect {
  
  return $NRectCopyWith<$Res>(_self.rect, (value) {
    return _then(_self.copyWith(rect: value));
  });
}/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShadowSpecCopyWith<$Res>? get shadow {
    if (_self.shadow == null) {
    return null;
  }

  return $ShadowSpecCopyWith<$Res>(_self.shadow!, (value) {
    return _then(_self.copyWith(shadow: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class HighlightLayer extends ShotLayer {
  const HighlightLayer({required this.id, required this.targetId, required this.region, this.effect = HighlightEffect.outline, this.intensity = 0.6, this.color = 0xffffffff, this.visible = true, this.locked = false,  String? $type}): $type = $type ?? 'highlight',super._();
  factory HighlightLayer.fromJson(Map<String, dynamic> json) => _$HighlightLayerFromJson(json);

@override final  String id;
 final  String targetId;
 final  NRect region;
@JsonKey() final  HighlightEffect effect;
@JsonKey() final  double intensity;
@JsonKey() final  int color;
@override@JsonKey() final  bool visible;
@override@JsonKey() final  bool locked;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HighlightLayerCopyWith<HighlightLayer> get copyWith => _$HighlightLayerCopyWithImpl<HighlightLayer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HighlightLayerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is HighlightLayer&&(identical(other.id, id) || other.id == id)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.region, region) || other.region == region)&&(identical(other.effect, effect) || other.effect == effect)&&(identical(other.intensity, intensity) || other.intensity == intensity)&&(identical(other.color, color) || other.color == color)&&(identical(other.visible, visible) || other.visible == visible)&&(identical(other.locked, locked) || other.locked == locked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,targetId,region,effect,intensity,color,visible,locked);
}

@override
String toString() {
    return 'ShotLayer.highlight(id: $id, targetId: $targetId, region: $region, effect: $effect, intensity: $intensity, color: $color, visible: $visible, locked: $locked)';
}


}

/// @nodoc
abstract mixin class $HighlightLayerCopyWith<$Res> implements $ShotLayerCopyWith<$Res> {
  factory $HighlightLayerCopyWith(HighlightLayer value, $Res Function(HighlightLayer) _then) = _$HighlightLayerCopyWithImpl;
@override @useResult
$Res call({
 String id, String targetId, NRect region, HighlightEffect effect, double intensity, int color, bool visible, bool locked
});


$NRectCopyWith<$Res> get region;

}
/// @nodoc
class _$HighlightLayerCopyWithImpl<$Res>
    implements $HighlightLayerCopyWith<$Res> {
  _$HighlightLayerCopyWithImpl(this._self, this._then);

  final HighlightLayer _self;
  final $Res Function(HighlightLayer) _then;

/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? targetId = null,Object? region = null,Object? effect = null,Object? intensity = null,Object? color = null,Object? visible = null,Object? locked = null,}) {
  return _then(HighlightLayer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as NRect,effect: null == effect ? _self.effect : effect // ignore: cast_nullable_to_non_nullable
as HighlightEffect,intensity: null == intensity ? _self.intensity : intensity // ignore: cast_nullable_to_non_nullable
as double,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,visible: null == visible ? _self.visible : visible // ignore: cast_nullable_to_non_nullable
as bool,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NRectCopyWith<$Res> get region {
  
  return $NRectCopyWith<$Res>(_self.region, (value) {
    return _then(_self.copyWith(region: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class ShapeLayer extends ShotLayer {
  const ShapeLayer({required this.id, required this.kind, required this.rect, this.color = 0xffffffff, this.filled = true, this.strokeWidth = 0.008, this.rotation = 0.0, this.label = '', this.labelColor = 0xff000000, this.visible = true, this.locked = false,  String? $type}): $type = $type ?? 'shape',super._();
  factory ShapeLayer.fromJson(Map<String, dynamic> json) => _$ShapeLayerFromJson(json);

@override final  String id;
 final  ShapeKind kind;
 final  NRect rect;
@JsonKey() final  int color;
@JsonKey() final  bool filled;
/// Espessura do traço em relação à largura da imagem.
@JsonKey() final  double strokeWidth;
@JsonKey() final  double rotation;
@JsonKey() final  String label;
@JsonKey() final  int labelColor;
@override@JsonKey() final  bool visible;
@override@JsonKey() final  bool locked;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShapeLayerCopyWith<ShapeLayer> get copyWith => _$ShapeLayerCopyWithImpl<ShapeLayer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShapeLayerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ShapeLayer&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.rect, rect) || other.rect == rect)&&(identical(other.color, color) || other.color == color)&&(identical(other.filled, filled) || other.filled == filled)&&(identical(other.strokeWidth, strokeWidth) || other.strokeWidth == strokeWidth)&&(identical(other.rotation, rotation) || other.rotation == rotation)&&(identical(other.label, label) || other.label == label)&&(identical(other.labelColor, labelColor) || other.labelColor == labelColor)&&(identical(other.visible, visible) || other.visible == visible)&&(identical(other.locked, locked) || other.locked == locked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,kind,rect,color,filled,strokeWidth,rotation,label,labelColor,visible,locked);
}

@override
String toString() {
    return 'ShotLayer.shape(id: $id, kind: $kind, rect: $rect, color: $color, filled: $filled, strokeWidth: $strokeWidth, rotation: $rotation, label: $label, labelColor: $labelColor, visible: $visible, locked: $locked)';
}


}

/// @nodoc
abstract mixin class $ShapeLayerCopyWith<$Res> implements $ShotLayerCopyWith<$Res> {
  factory $ShapeLayerCopyWith(ShapeLayer value, $Res Function(ShapeLayer) _then) = _$ShapeLayerCopyWithImpl;
@override @useResult
$Res call({
 String id, ShapeKind kind, NRect rect, int color, bool filled, double strokeWidth, double rotation, String label, int labelColor, bool visible, bool locked
});


$NRectCopyWith<$Res> get rect;

}
/// @nodoc
class _$ShapeLayerCopyWithImpl<$Res>
    implements $ShapeLayerCopyWith<$Res> {
  _$ShapeLayerCopyWithImpl(this._self, this._then);

  final ShapeLayer _self;
  final $Res Function(ShapeLayer) _then;

/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? rect = null,Object? color = null,Object? filled = null,Object? strokeWidth = null,Object? rotation = null,Object? label = null,Object? labelColor = null,Object? visible = null,Object? locked = null,}) {
  return _then(ShapeLayer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ShapeKind,rect: null == rect ? _self.rect : rect // ignore: cast_nullable_to_non_nullable
as NRect,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,filled: null == filled ? _self.filled : filled // ignore: cast_nullable_to_non_nullable
as bool,strokeWidth: null == strokeWidth ? _self.strokeWidth : strokeWidth // ignore: cast_nullable_to_non_nullable
as double,rotation: null == rotation ? _self.rotation : rotation // ignore: cast_nullable_to_non_nullable
as double,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,labelColor: null == labelColor ? _self.labelColor : labelColor // ignore: cast_nullable_to_non_nullable
as int,visible: null == visible ? _self.visible : visible // ignore: cast_nullable_to_non_nullable
as bool,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NRectCopyWith<$Res> get rect {
  
  return $NRectCopyWith<$Res>(_self.rect, (value) {
    return _then(_self.copyWith(rect: value));
  });
}
}

/// @nodoc
@JsonSerializable()

class BlurLayer extends ShotLayer {
  const BlurLayer({required this.id, required this.targetId, required this.region, this.intensity = 0.7, this.visible = true, this.locked = false,  String? $type}): $type = $type ?? 'blur',super._();
  factory BlurLayer.fromJson(Map<String, dynamic> json) => _$BlurLayerFromJson(json);

@override final  String id;
 final  String targetId;
 final  NRect region;
@JsonKey() final  double intensity;
@override@JsonKey() final  bool visible;
@override@JsonKey() final  bool locked;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlurLayerCopyWith<BlurLayer> get copyWith => _$BlurLayerCopyWithImpl<BlurLayer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BlurLayerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlurLayer&&(identical(other.id, id) || other.id == id)&&(identical(other.targetId, targetId) || other.targetId == targetId)&&(identical(other.region, region) || other.region == region)&&(identical(other.intensity, intensity) || other.intensity == intensity)&&(identical(other.visible, visible) || other.visible == visible)&&(identical(other.locked, locked) || other.locked == locked));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,targetId,region,intensity,visible,locked);
}

@override
String toString() {
    return 'ShotLayer.blur(id: $id, targetId: $targetId, region: $region, intensity: $intensity, visible: $visible, locked: $locked)';
}


}

/// @nodoc
abstract mixin class $BlurLayerCopyWith<$Res> implements $ShotLayerCopyWith<$Res> {
  factory $BlurLayerCopyWith(BlurLayer value, $Res Function(BlurLayer) _then) = _$BlurLayerCopyWithImpl;
@override @useResult
$Res call({
 String id, String targetId, NRect region, double intensity, bool visible, bool locked
});


$NRectCopyWith<$Res> get region;

}
/// @nodoc
class _$BlurLayerCopyWithImpl<$Res>
    implements $BlurLayerCopyWith<$Res> {
  _$BlurLayerCopyWithImpl(this._self, this._then);

  final BlurLayer _self;
  final $Res Function(BlurLayer) _then;

/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? targetId = null,Object? region = null,Object? intensity = null,Object? visible = null,Object? locked = null,}) {
  return _then(BlurLayer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,targetId: null == targetId ? _self.targetId : targetId // ignore: cast_nullable_to_non_nullable
as String,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as NRect,intensity: null == intensity ? _self.intensity : intensity // ignore: cast_nullable_to_non_nullable
as double,visible: null == visible ? _self.visible : visible // ignore: cast_nullable_to_non_nullable
as bool,locked: null == locked ? _self.locked : locked // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ShotLayer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NRectCopyWith<$Res> get region {
  
  return $NRectCopyWith<$Res>(_self.region, (value) {
    return _then(_self.copyWith(region: value));
  });
}
}


/// @nodoc
mixin _$ShotDocument {

 int get version; String get id; StoreFormat get format; ShotBackground get background; List<ShotLayer> get layers;/// Modelo que deu origem ao documento.
 String get template;
/// Create a copy of ShotDocument
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShotDocumentCopyWith<ShotDocument> get copyWith => _$ShotDocumentCopyWithImpl<ShotDocument>(this as ShotDocument, _$identity);

  /// Serializes this ShotDocument to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShotDocument;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShotDocument&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.background, _this.background) || other.background == _this.background)&&const DeepCollectionEquality().equals(other.layers, _this.layers)&&(identical(other.template, _this.template) || other.template == _this.template));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShotDocument;
  return Object.hash(runtimeType,_this.version,_this.id,_this.format,_this.background,const DeepCollectionEquality().hash(_this.layers),_this.template);
}

@override
String toString() {
  final _this = this as ShotDocument;
  return 'ShotDocument(version: ${_this.version}, id: ${_this.id}, format: ${_this.format}, background: ${_this.background}, layers: ${_this.layers}, template: ${_this.template})';
}


}

/// @nodoc
abstract mixin class $ShotDocumentCopyWith<$Res>  {
  factory $ShotDocumentCopyWith(ShotDocument value, $Res Function(ShotDocument) _then) = _$ShotDocumentCopyWithImpl;
@useResult
$Res call({
 int version, String id, StoreFormat format, ShotBackground background, List<ShotLayer> layers, String template
});


$ShotBackgroundCopyWith<$Res> get background;

}
/// @nodoc
class _$ShotDocumentCopyWithImpl<$Res>
    implements $ShotDocumentCopyWith<$Res> {
  _$ShotDocumentCopyWithImpl(this._self, this._then);

  final ShotDocument _self;
  final $Res Function(ShotDocument) _then;

/// Create a copy of ShotDocument
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? id = null,Object? format = null,Object? background = null,Object? layers = null,Object? template = null,}) {
  return _then(ShotDocument(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as StoreFormat,background: null == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as ShotBackground,layers: null == layers ? _self.layers : layers // ignore: cast_nullable_to_non_nullable
as List<ShotLayer>,template: null == template ? _self.template : template // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of ShotDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShotBackgroundCopyWith<$Res> get background {
  
  return $ShotBackgroundCopyWith<$Res>(_self.background, (value) {
    return _then(_self.copyWith(background: value));
  });
}
}


/// Adds pattern-matching-related methods to [ShotDocument].
extension ShotDocumentPatterns on ShotDocument {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShotDocument value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShotDocument() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShotDocument value)  $default,){
final _that = this;
switch (_that) {
case _ShotDocument():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShotDocument value)?  $default,){
final _that = this;
switch (_that) {
case _ShotDocument() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int version,  String id,  StoreFormat format,  ShotBackground background,  List<ShotLayer> layers,  String template)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShotDocument() when $default != null:
return $default(_that.version,_that.id,_that.format,_that.background,_that.layers,_that.template);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int version,  String id,  StoreFormat format,  ShotBackground background,  List<ShotLayer> layers,  String template)  $default,) {final _that = this;
switch (_that) {
case _ShotDocument():
return $default(_that.version,_that.id,_that.format,_that.background,_that.layers,_that.template);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int version,  String id,  StoreFormat format,  ShotBackground background,  List<ShotLayer> layers,  String template)?  $default,) {final _that = this;
switch (_that) {
case _ShotDocument() when $default != null:
return $default(_that.version,_that.id,_that.format,_that.background,_that.layers,_that.template);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShotDocument extends ShotDocument {
  const _ShotDocument({this.version = currentDocumentVersion, required this.id, required this.format, required this.background,  List<ShotLayer> layers = const <ShotLayer>[], this.template = ''}): _layers = layers,super._();
  factory _ShotDocument.fromJson(Map<String, dynamic> json) => _$ShotDocumentFromJson(json);

@override@JsonKey() final  int version;
@override final  String id;
@override final  StoreFormat format;
@override final  ShotBackground background;
 final  List<ShotLayer> _layers;
@override@JsonKey() List<ShotLayer> get layers {
  if (_layers is EqualUnmodifiableListView) return _layers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_layers);
}

/// Modelo que deu origem ao documento.
@override@JsonKey() final  String template;

/// Create a copy of ShotDocument
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShotDocumentCopyWith<_ShotDocument> get copyWith => __$ShotDocumentCopyWithImpl<_ShotDocument>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShotDocumentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShotDocument&&(identical(other.version, version) || other.version == version)&&(identical(other.id, id) || other.id == id)&&(identical(other.format, format) || other.format == format)&&(identical(other.background, background) || other.background == background)&&const DeepCollectionEquality().equals(other.layers, _layers)&&(identical(other.template, template) || other.template == template));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,id,format,background,const DeepCollectionEquality().hash(_layers),template);
}

@override
String toString() {
    return 'ShotDocument(version: $version, id: $id, format: $format, background: $background, layers: $layers, template: $template)';
}


}

/// @nodoc
abstract mixin class _$ShotDocumentCopyWith<$Res> implements $ShotDocumentCopyWith<$Res> {
  factory _$ShotDocumentCopyWith(_ShotDocument value, $Res Function(_ShotDocument) _then) = __$ShotDocumentCopyWithImpl;
@override @useResult
$Res call({
 int version, String id, StoreFormat format, ShotBackground background, List<ShotLayer> layers, String template
});


@override $ShotBackgroundCopyWith<$Res> get background;

}
/// @nodoc
class __$ShotDocumentCopyWithImpl<$Res>
    implements _$ShotDocumentCopyWith<$Res> {
  __$ShotDocumentCopyWithImpl(this._self, this._then);

  final _ShotDocument _self;
  final $Res Function(_ShotDocument) _then;

/// Create a copy of ShotDocument
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? id = null,Object? format = null,Object? background = null,Object? layers = null,Object? template = null,}) {
  return _then(_ShotDocument(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as StoreFormat,background: null == background ? _self.background : background // ignore: cast_nullable_to_non_nullable
as ShotBackground,layers: null == layers ? _self._layers : layers // ignore: cast_nullable_to_non_nullable
as List<ShotLayer>,template: null == template ? _self.template : template // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of ShotDocument
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShotBackgroundCopyWith<$Res> get background {
  
  return $ShotBackgroundCopyWith<$Res>(_self.background, (value) {
    return _then(_self.copyWith(background: value));
  });
}
}

// dart format on
