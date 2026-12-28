// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'screen_analysis.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UiBlock {

 BlockKind get kind; NRect get rect; double get score;
/// Create a copy of UiBlock
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UiBlockCopyWith<UiBlock> get copyWith => _$UiBlockCopyWithImpl<UiBlock>(this as UiBlock, _$identity);

  /// Serializes this UiBlock to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UiBlock;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UiBlock&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.rect, _this.rect) || other.rect == _this.rect)&&(identical(other.score, _this.score) || other.score == _this.score));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UiBlock;
  return Object.hash(runtimeType,_this.kind,_this.rect,_this.score);
}

@override
String toString() {
  final _this = this as UiBlock;
  return 'UiBlock(kind: ${_this.kind}, rect: ${_this.rect}, score: ${_this.score})';
}


}

/// @nodoc
abstract mixin class $UiBlockCopyWith<$Res>  {
  factory $UiBlockCopyWith(UiBlock value, $Res Function(UiBlock) _then) = _$UiBlockCopyWithImpl;
@useResult
$Res call({
 BlockKind kind, NRect rect, double score
});


$NRectCopyWith<$Res> get rect;

}
/// @nodoc
class _$UiBlockCopyWithImpl<$Res>
    implements $UiBlockCopyWith<$Res> {
  _$UiBlockCopyWithImpl(this._self, this._then);

  final UiBlock _self;
  final $Res Function(UiBlock) _then;

/// Create a copy of UiBlock
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? rect = null,Object? score = null,}) {
  return _then(UiBlock(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as BlockKind,rect: null == rect ? _self.rect : rect // ignore: cast_nullable_to_non_nullable
as NRect,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,
  ));
}
/// Create a copy of UiBlock
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NRectCopyWith<$Res> get rect {
  
  return $NRectCopyWith<$Res>(_self.rect, (value) {
    return _then(_self.copyWith(rect: value));
  });
}
}


/// Adds pattern-matching-related methods to [UiBlock].
extension UiBlockPatterns on UiBlock {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UiBlock value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UiBlock() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UiBlock value)  $default,){
final _that = this;
switch (_that) {
case _UiBlock():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UiBlock value)?  $default,){
final _that = this;
switch (_that) {
case _UiBlock() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BlockKind kind,  NRect rect,  double score)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UiBlock() when $default != null:
return $default(_that.kind,_that.rect,_that.score);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BlockKind kind,  NRect rect,  double score)  $default,) {final _that = this;
switch (_that) {
case _UiBlock():
return $default(_that.kind,_that.rect,_that.score);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BlockKind kind,  NRect rect,  double score)?  $default,) {final _that = this;
switch (_that) {
case _UiBlock() when $default != null:
return $default(_that.kind,_that.rect,_that.score);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UiBlock implements UiBlock {
  const _UiBlock({required this.kind, required this.rect, this.score = 0.0});
  factory _UiBlock.fromJson(Map<String, dynamic> json) => _$UiBlockFromJson(json);

@override final  BlockKind kind;
@override final  NRect rect;
@override@JsonKey() final  double score;

/// Create a copy of UiBlock
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UiBlockCopyWith<_UiBlock> get copyWith => __$UiBlockCopyWithImpl<_UiBlock>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UiBlockToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UiBlock&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.rect, rect) || other.rect == rect)&&(identical(other.score, score) || other.score == score));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,rect,score);
}

@override
String toString() {
    return 'UiBlock(kind: $kind, rect: $rect, score: $score)';
}


}

/// @nodoc
abstract mixin class _$UiBlockCopyWith<$Res> implements $UiBlockCopyWith<$Res> {
  factory _$UiBlockCopyWith(_UiBlock value, $Res Function(_UiBlock) _then) = __$UiBlockCopyWithImpl;
@override @useResult
$Res call({
 BlockKind kind, NRect rect, double score
});


@override $NRectCopyWith<$Res> get rect;

}
/// @nodoc
class __$UiBlockCopyWithImpl<$Res>
    implements _$UiBlockCopyWith<$Res> {
  __$UiBlockCopyWithImpl(this._self, this._then);

  final _UiBlock _self;
  final $Res Function(_UiBlock) _then;

/// Create a copy of UiBlock
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? rect = null,Object? score = null,}) {
  return _then(_UiBlock(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as BlockKind,rect: null == rect ? _self.rect : rect // ignore: cast_nullable_to_non_nullable
as NRect,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

/// Create a copy of UiBlock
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
mixin _$OcrText {

 NRect get rect; String get text; double get confidence;
/// Create a copy of OcrText
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OcrTextCopyWith<OcrText> get copyWith => _$OcrTextCopyWithImpl<OcrText>(this as OcrText, _$identity);

  /// Serializes this OcrText to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as OcrText;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OcrText&&(identical(other.rect, _this.rect) || other.rect == _this.rect)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.confidence, _this.confidence) || other.confidence == _this.confidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as OcrText;
  return Object.hash(runtimeType,_this.rect,_this.text,_this.confidence);
}

@override
String toString() {
  final _this = this as OcrText;
  return 'OcrText(rect: ${_this.rect}, text: ${_this.text}, confidence: ${_this.confidence})';
}


}

/// @nodoc
abstract mixin class $OcrTextCopyWith<$Res>  {
  factory $OcrTextCopyWith(OcrText value, $Res Function(OcrText) _then) = _$OcrTextCopyWithImpl;
@useResult
$Res call({
 NRect rect, String text, double confidence
});


$NRectCopyWith<$Res> get rect;

}
/// @nodoc
class _$OcrTextCopyWithImpl<$Res>
    implements $OcrTextCopyWith<$Res> {
  _$OcrTextCopyWithImpl(this._self, this._then);

  final OcrText _self;
  final $Res Function(OcrText) _then;

/// Create a copy of OcrText
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rect = null,Object? text = null,Object? confidence = null,}) {
  return _then(OcrText(
rect: null == rect ? _self.rect : rect // ignore: cast_nullable_to_non_nullable
as NRect,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,
  ));
}
/// Create a copy of OcrText
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NRectCopyWith<$Res> get rect {
  
  return $NRectCopyWith<$Res>(_self.rect, (value) {
    return _then(_self.copyWith(rect: value));
  });
}
}


/// Adds pattern-matching-related methods to [OcrText].
extension OcrTextPatterns on OcrText {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OcrText value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OcrText() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OcrText value)  $default,){
final _that = this;
switch (_that) {
case _OcrText():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OcrText value)?  $default,){
final _that = this;
switch (_that) {
case _OcrText() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NRect rect,  String text,  double confidence)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OcrText() when $default != null:
return $default(_that.rect,_that.text,_that.confidence);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NRect rect,  String text,  double confidence)  $default,) {final _that = this;
switch (_that) {
case _OcrText():
return $default(_that.rect,_that.text,_that.confidence);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NRect rect,  String text,  double confidence)?  $default,) {final _that = this;
switch (_that) {
case _OcrText() when $default != null:
return $default(_that.rect,_that.text,_that.confidence);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OcrText implements OcrText {
  const _OcrText({required this.rect, required this.text, required this.confidence});
  factory _OcrText.fromJson(Map<String, dynamic> json) => _$OcrTextFromJson(json);

@override final  NRect rect;
@override final  String text;
@override final  double confidence;

/// Create a copy of OcrText
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OcrTextCopyWith<_OcrText> get copyWith => __$OcrTextCopyWithImpl<_OcrText>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OcrTextToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OcrText&&(identical(other.rect, rect) || other.rect == rect)&&(identical(other.text, text) || other.text == text)&&(identical(other.confidence, confidence) || other.confidence == confidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,rect,text,confidence);
}

@override
String toString() {
    return 'OcrText(rect: $rect, text: $text, confidence: $confidence)';
}


}

/// @nodoc
abstract mixin class _$OcrTextCopyWith<$Res> implements $OcrTextCopyWith<$Res> {
  factory _$OcrTextCopyWith(_OcrText value, $Res Function(_OcrText) _then) = __$OcrTextCopyWithImpl;
@override @useResult
$Res call({
 NRect rect, String text, double confidence
});


@override $NRectCopyWith<$Res> get rect;

}
/// @nodoc
class __$OcrTextCopyWithImpl<$Res>
    implements _$OcrTextCopyWith<$Res> {
  __$OcrTextCopyWithImpl(this._self, this._then);

  final _OcrText _self;
  final $Res Function(_OcrText) _then;

/// Create a copy of OcrText
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rect = null,Object? text = null,Object? confidence = null,}) {
  return _then(_OcrText(
rect: null == rect ? _self.rect : rect // ignore: cast_nullable_to_non_nullable
as NRect,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

/// Create a copy of OcrText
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
mixin _$SensitiveSpot {

 SensitiveKind get kind; NRect get rect;
/// Create a copy of SensitiveSpot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SensitiveSpotCopyWith<SensitiveSpot> get copyWith => _$SensitiveSpotCopyWithImpl<SensitiveSpot>(this as SensitiveSpot, _$identity);

  /// Serializes this SensitiveSpot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SensitiveSpot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SensitiveSpot&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.rect, _this.rect) || other.rect == _this.rect));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SensitiveSpot;
  return Object.hash(runtimeType,_this.kind,_this.rect);
}

@override
String toString() {
  final _this = this as SensitiveSpot;
  return 'SensitiveSpot(kind: ${_this.kind}, rect: ${_this.rect})';
}


}

/// @nodoc
abstract mixin class $SensitiveSpotCopyWith<$Res>  {
  factory $SensitiveSpotCopyWith(SensitiveSpot value, $Res Function(SensitiveSpot) _then) = _$SensitiveSpotCopyWithImpl;
@useResult
$Res call({
 SensitiveKind kind, NRect rect
});


$NRectCopyWith<$Res> get rect;

}
/// @nodoc
class _$SensitiveSpotCopyWithImpl<$Res>
    implements $SensitiveSpotCopyWith<$Res> {
  _$SensitiveSpotCopyWithImpl(this._self, this._then);

  final SensitiveSpot _self;
  final $Res Function(SensitiveSpot) _then;

/// Create a copy of SensitiveSpot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? rect = null,}) {
  return _then(SensitiveSpot(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SensitiveKind,rect: null == rect ? _self.rect : rect // ignore: cast_nullable_to_non_nullable
as NRect,
  ));
}
/// Create a copy of SensitiveSpot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NRectCopyWith<$Res> get rect {
  
  return $NRectCopyWith<$Res>(_self.rect, (value) {
    return _then(_self.copyWith(rect: value));
  });
}
}


/// Adds pattern-matching-related methods to [SensitiveSpot].
extension SensitiveSpotPatterns on SensitiveSpot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SensitiveSpot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SensitiveSpot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SensitiveSpot value)  $default,){
final _that = this;
switch (_that) {
case _SensitiveSpot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SensitiveSpot value)?  $default,){
final _that = this;
switch (_that) {
case _SensitiveSpot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SensitiveKind kind,  NRect rect)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SensitiveSpot() when $default != null:
return $default(_that.kind,_that.rect);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SensitiveKind kind,  NRect rect)  $default,) {final _that = this;
switch (_that) {
case _SensitiveSpot():
return $default(_that.kind,_that.rect);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SensitiveKind kind,  NRect rect)?  $default,) {final _that = this;
switch (_that) {
case _SensitiveSpot() when $default != null:
return $default(_that.kind,_that.rect);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SensitiveSpot implements SensitiveSpot {
  const _SensitiveSpot({required this.kind, required this.rect});
  factory _SensitiveSpot.fromJson(Map<String, dynamic> json) => _$SensitiveSpotFromJson(json);

@override final  SensitiveKind kind;
@override final  NRect rect;

/// Create a copy of SensitiveSpot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SensitiveSpotCopyWith<_SensitiveSpot> get copyWith => __$SensitiveSpotCopyWithImpl<_SensitiveSpot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SensitiveSpotToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SensitiveSpot&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.rect, rect) || other.rect == rect));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,rect);
}

@override
String toString() {
    return 'SensitiveSpot(kind: $kind, rect: $rect)';
}


}

/// @nodoc
abstract mixin class _$SensitiveSpotCopyWith<$Res> implements $SensitiveSpotCopyWith<$Res> {
  factory _$SensitiveSpotCopyWith(_SensitiveSpot value, $Res Function(_SensitiveSpot) _then) = __$SensitiveSpotCopyWithImpl;
@override @useResult
$Res call({
 SensitiveKind kind, NRect rect
});


@override $NRectCopyWith<$Res> get rect;

}
/// @nodoc
class __$SensitiveSpotCopyWithImpl<$Res>
    implements _$SensitiveSpotCopyWith<$Res> {
  __$SensitiveSpotCopyWithImpl(this._self, this._then);

  final _SensitiveSpot _self;
  final $Res Function(_SensitiveSpot) _then;

/// Create a copy of SensitiveSpot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? rect = null,}) {
  return _then(_SensitiveSpot(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as SensitiveKind,rect: null == rect ? _self.rect : rect // ignore: cast_nullable_to_non_nullable
as NRect,
  ));
}

/// Create a copy of SensitiveSpot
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
mixin _$PaletteColor {

 int get color; double get weight;
/// Create a copy of PaletteColor
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaletteColorCopyWith<PaletteColor> get copyWith => _$PaletteColorCopyWithImpl<PaletteColor>(this as PaletteColor, _$identity);

  /// Serializes this PaletteColor to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PaletteColor;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaletteColor&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.weight, _this.weight) || other.weight == _this.weight));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PaletteColor;
  return Object.hash(runtimeType,_this.color,_this.weight);
}

@override
String toString() {
  final _this = this as PaletteColor;
  return 'PaletteColor(color: ${_this.color}, weight: ${_this.weight})';
}


}

/// @nodoc
abstract mixin class $PaletteColorCopyWith<$Res>  {
  factory $PaletteColorCopyWith(PaletteColor value, $Res Function(PaletteColor) _then) = _$PaletteColorCopyWithImpl;
@useResult
$Res call({
 int color, double weight
});




}
/// @nodoc
class _$PaletteColorCopyWithImpl<$Res>
    implements $PaletteColorCopyWith<$Res> {
  _$PaletteColorCopyWithImpl(this._self, this._then);

  final PaletteColor _self;
  final $Res Function(PaletteColor) _then;

/// Create a copy of PaletteColor
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? color = null,Object? weight = null,}) {
  return _then(PaletteColor(
null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [PaletteColor].
extension PaletteColorPatterns on PaletteColor {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaletteColor value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaletteColor() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaletteColor value)  $default,){
final _that = this;
switch (_that) {
case _PaletteColor():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaletteColor value)?  $default,){
final _that = this;
switch (_that) {
case _PaletteColor() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int color,  double weight)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaletteColor() when $default != null:
return $default(_that.color,_that.weight);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int color,  double weight)  $default,) {final _that = this;
switch (_that) {
case _PaletteColor():
return $default(_that.color,_that.weight);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int color,  double weight)?  $default,) {final _that = this;
switch (_that) {
case _PaletteColor() when $default != null:
return $default(_that.color,_that.weight);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PaletteColor implements PaletteColor {
  const _PaletteColor(this.color, this.weight);
  factory _PaletteColor.fromJson(Map<String, dynamic> json) => _$PaletteColorFromJson(json);

@override final  int color;
@override final  double weight;

/// Create a copy of PaletteColor
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaletteColorCopyWith<_PaletteColor> get copyWith => __$PaletteColorCopyWithImpl<_PaletteColor>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PaletteColorToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaletteColor&&(identical(other.color, color) || other.color == color)&&(identical(other.weight, weight) || other.weight == weight));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,color,weight);
}

@override
String toString() {
    return 'PaletteColor(color: $color, weight: $weight)';
}


}

/// @nodoc
abstract mixin class _$PaletteColorCopyWith<$Res> implements $PaletteColorCopyWith<$Res> {
  factory _$PaletteColorCopyWith(_PaletteColor value, $Res Function(_PaletteColor) _then) = __$PaletteColorCopyWithImpl;
@override @useResult
$Res call({
 int color, double weight
});




}
/// @nodoc
class __$PaletteColorCopyWithImpl<$Res>
    implements _$PaletteColorCopyWith<$Res> {
  __$PaletteColorCopyWithImpl(this._self, this._then);

  final _PaletteColor _self;
  final $Res Function(_PaletteColor) _then;

/// Create a copy of PaletteColor
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? color = null,Object? weight = null,}) {
  return _then(_PaletteColor(
null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}


/// @nodoc
mixin _$ScreenAnalysis {

 int get width; int get height; bool get dark; List<PaletteColor> get palette;/// Cor de destaque, a mais viva entre as relevantes.
 int get accent;/// Faixas das barras do sistema, em fração da altura (0 = ausente).
 double get statusBar; double get navigationBar; int get statusBarColor;/// Há notificações ou nome de operadora na barra de status.
 bool get statusBarBusy; List<UiBlock> get blocks; List<OcrText> get texts; NRect get focus; FocusReason get focusReason; ScreenType get type; List<SensitiveSpot> get sensitive;/// Falso quando o OCR falhou e só a análise clássica foi usada.
 bool get ocrAvailable;
/// Create a copy of ScreenAnalysis
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScreenAnalysisCopyWith<ScreenAnalysis> get copyWith => _$ScreenAnalysisCopyWithImpl<ScreenAnalysis>(this as ScreenAnalysis, _$identity);

  /// Serializes this ScreenAnalysis to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ScreenAnalysis;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScreenAnalysis&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.dark, _this.dark) || other.dark == _this.dark)&&const DeepCollectionEquality().equals(other.palette, _this.palette)&&(identical(other.accent, _this.accent) || other.accent == _this.accent)&&(identical(other.statusBar, _this.statusBar) || other.statusBar == _this.statusBar)&&(identical(other.navigationBar, _this.navigationBar) || other.navigationBar == _this.navigationBar)&&(identical(other.statusBarColor, _this.statusBarColor) || other.statusBarColor == _this.statusBarColor)&&(identical(other.statusBarBusy, _this.statusBarBusy) || other.statusBarBusy == _this.statusBarBusy)&&const DeepCollectionEquality().equals(other.blocks, _this.blocks)&&const DeepCollectionEquality().equals(other.texts, _this.texts)&&(identical(other.focus, _this.focus) || other.focus == _this.focus)&&(identical(other.focusReason, _this.focusReason) || other.focusReason == _this.focusReason)&&(identical(other.type, _this.type) || other.type == _this.type)&&const DeepCollectionEquality().equals(other.sensitive, _this.sensitive)&&(identical(other.ocrAvailable, _this.ocrAvailable) || other.ocrAvailable == _this.ocrAvailable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ScreenAnalysis;
  return Object.hash(runtimeType,_this.width,_this.height,_this.dark,const DeepCollectionEquality().hash(_this.palette),_this.accent,_this.statusBar,_this.navigationBar,_this.statusBarColor,_this.statusBarBusy,const DeepCollectionEquality().hash(_this.blocks),const DeepCollectionEquality().hash(_this.texts),_this.focus,_this.focusReason,_this.type,const DeepCollectionEquality().hash(_this.sensitive),_this.ocrAvailable);
}

@override
String toString() {
  final _this = this as ScreenAnalysis;
  return 'ScreenAnalysis(width: ${_this.width}, height: ${_this.height}, dark: ${_this.dark}, palette: ${_this.palette}, accent: ${_this.accent}, statusBar: ${_this.statusBar}, navigationBar: ${_this.navigationBar}, statusBarColor: ${_this.statusBarColor}, statusBarBusy: ${_this.statusBarBusy}, blocks: ${_this.blocks}, texts: ${_this.texts}, focus: ${_this.focus}, focusReason: ${_this.focusReason}, type: ${_this.type}, sensitive: ${_this.sensitive}, ocrAvailable: ${_this.ocrAvailable})';
}


}

/// @nodoc
abstract mixin class $ScreenAnalysisCopyWith<$Res>  {
  factory $ScreenAnalysisCopyWith(ScreenAnalysis value, $Res Function(ScreenAnalysis) _then) = _$ScreenAnalysisCopyWithImpl;
@useResult
$Res call({
 int width, int height, bool dark, List<PaletteColor> palette, int accent, double statusBar, double navigationBar, int statusBarColor, bool statusBarBusy, List<UiBlock> blocks, List<OcrText> texts, NRect focus, FocusReason focusReason, ScreenType type, List<SensitiveSpot> sensitive, bool ocrAvailable
});


$NRectCopyWith<$Res> get focus;

}
/// @nodoc
class _$ScreenAnalysisCopyWithImpl<$Res>
    implements $ScreenAnalysisCopyWith<$Res> {
  _$ScreenAnalysisCopyWithImpl(this._self, this._then);

  final ScreenAnalysis _self;
  final $Res Function(ScreenAnalysis) _then;

/// Create a copy of ScreenAnalysis
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? width = null,Object? height = null,Object? dark = null,Object? palette = null,Object? accent = null,Object? statusBar = null,Object? navigationBar = null,Object? statusBarColor = null,Object? statusBarBusy = null,Object? blocks = null,Object? texts = null,Object? focus = null,Object? focusReason = null,Object? type = null,Object? sensitive = null,Object? ocrAvailable = null,}) {
  return _then(ScreenAnalysis(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,dark: null == dark ? _self.dark : dark // ignore: cast_nullable_to_non_nullable
as bool,palette: null == palette ? _self.palette : palette // ignore: cast_nullable_to_non_nullable
as List<PaletteColor>,accent: null == accent ? _self.accent : accent // ignore: cast_nullable_to_non_nullable
as int,statusBar: null == statusBar ? _self.statusBar : statusBar // ignore: cast_nullable_to_non_nullable
as double,navigationBar: null == navigationBar ? _self.navigationBar : navigationBar // ignore: cast_nullable_to_non_nullable
as double,statusBarColor: null == statusBarColor ? _self.statusBarColor : statusBarColor // ignore: cast_nullable_to_non_nullable
as int,statusBarBusy: null == statusBarBusy ? _self.statusBarBusy : statusBarBusy // ignore: cast_nullable_to_non_nullable
as bool,blocks: null == blocks ? _self.blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<UiBlock>,texts: null == texts ? _self.texts : texts // ignore: cast_nullable_to_non_nullable
as List<OcrText>,focus: null == focus ? _self.focus : focus // ignore: cast_nullable_to_non_nullable
as NRect,focusReason: null == focusReason ? _self.focusReason : focusReason // ignore: cast_nullable_to_non_nullable
as FocusReason,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ScreenType,sensitive: null == sensitive ? _self.sensitive : sensitive // ignore: cast_nullable_to_non_nullable
as List<SensitiveSpot>,ocrAvailable: null == ocrAvailable ? _self.ocrAvailable : ocrAvailable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ScreenAnalysis
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NRectCopyWith<$Res> get focus {
  
  return $NRectCopyWith<$Res>(_self.focus, (value) {
    return _then(_self.copyWith(focus: value));
  });
}
}


/// Adds pattern-matching-related methods to [ScreenAnalysis].
extension ScreenAnalysisPatterns on ScreenAnalysis {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScreenAnalysis value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScreenAnalysis() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScreenAnalysis value)  $default,){
final _that = this;
switch (_that) {
case _ScreenAnalysis():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScreenAnalysis value)?  $default,){
final _that = this;
switch (_that) {
case _ScreenAnalysis() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int width,  int height,  bool dark,  List<PaletteColor> palette,  int accent,  double statusBar,  double navigationBar,  int statusBarColor,  bool statusBarBusy,  List<UiBlock> blocks,  List<OcrText> texts,  NRect focus,  FocusReason focusReason,  ScreenType type,  List<SensitiveSpot> sensitive,  bool ocrAvailable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScreenAnalysis() when $default != null:
return $default(_that.width,_that.height,_that.dark,_that.palette,_that.accent,_that.statusBar,_that.navigationBar,_that.statusBarColor,_that.statusBarBusy,_that.blocks,_that.texts,_that.focus,_that.focusReason,_that.type,_that.sensitive,_that.ocrAvailable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int width,  int height,  bool dark,  List<PaletteColor> palette,  int accent,  double statusBar,  double navigationBar,  int statusBarColor,  bool statusBarBusy,  List<UiBlock> blocks,  List<OcrText> texts,  NRect focus,  FocusReason focusReason,  ScreenType type,  List<SensitiveSpot> sensitive,  bool ocrAvailable)  $default,) {final _that = this;
switch (_that) {
case _ScreenAnalysis():
return $default(_that.width,_that.height,_that.dark,_that.palette,_that.accent,_that.statusBar,_that.navigationBar,_that.statusBarColor,_that.statusBarBusy,_that.blocks,_that.texts,_that.focus,_that.focusReason,_that.type,_that.sensitive,_that.ocrAvailable);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int width,  int height,  bool dark,  List<PaletteColor> palette,  int accent,  double statusBar,  double navigationBar,  int statusBarColor,  bool statusBarBusy,  List<UiBlock> blocks,  List<OcrText> texts,  NRect focus,  FocusReason focusReason,  ScreenType type,  List<SensitiveSpot> sensitive,  bool ocrAvailable)?  $default,) {final _that = this;
switch (_that) {
case _ScreenAnalysis() when $default != null:
return $default(_that.width,_that.height,_that.dark,_that.palette,_that.accent,_that.statusBar,_that.navigationBar,_that.statusBarColor,_that.statusBarBusy,_that.blocks,_that.texts,_that.focus,_that.focusReason,_that.type,_that.sensitive,_that.ocrAvailable);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ScreenAnalysis extends ScreenAnalysis {
  const _ScreenAnalysis({required this.width, required this.height, required this.dark, required  List<PaletteColor> palette, required this.accent, this.statusBar = 0.0, this.navigationBar = 0.0, this.statusBarColor = 0xffffffff, this.statusBarBusy = false,  List<UiBlock> blocks = const <UiBlock>[],  List<OcrText> texts = const <OcrText>[], required this.focus, required this.focusReason, this.type = ScreenType.other,  List<SensitiveSpot> sensitive = const <SensitiveSpot>[], this.ocrAvailable = true}): _palette = palette,_blocks = blocks,_texts = texts,_sensitive = sensitive,super._();
  factory _ScreenAnalysis.fromJson(Map<String, dynamic> json) => _$ScreenAnalysisFromJson(json);

@override final  int width;
@override final  int height;
@override final  bool dark;
 final  List<PaletteColor> _palette;
@override List<PaletteColor> get palette {
  if (_palette is EqualUnmodifiableListView) return _palette;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_palette);
}

/// Cor de destaque, a mais viva entre as relevantes.
@override final  int accent;
/// Faixas das barras do sistema, em fração da altura (0 = ausente).
@override@JsonKey() final  double statusBar;
@override@JsonKey() final  double navigationBar;
@override@JsonKey() final  int statusBarColor;
/// Há notificações ou nome de operadora na barra de status.
@override@JsonKey() final  bool statusBarBusy;
 final  List<UiBlock> _blocks;
@override@JsonKey() List<UiBlock> get blocks {
  if (_blocks is EqualUnmodifiableListView) return _blocks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_blocks);
}

 final  List<OcrText> _texts;
@override@JsonKey() List<OcrText> get texts {
  if (_texts is EqualUnmodifiableListView) return _texts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_texts);
}

@override final  NRect focus;
@override final  FocusReason focusReason;
@override@JsonKey() final  ScreenType type;
 final  List<SensitiveSpot> _sensitive;
@override@JsonKey() List<SensitiveSpot> get sensitive {
  if (_sensitive is EqualUnmodifiableListView) return _sensitive;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sensitive);
}

/// Falso quando o OCR falhou e só a análise clássica foi usada.
@override@JsonKey() final  bool ocrAvailable;

/// Create a copy of ScreenAnalysis
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScreenAnalysisCopyWith<_ScreenAnalysis> get copyWith => __$ScreenAnalysisCopyWithImpl<_ScreenAnalysis>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScreenAnalysisToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScreenAnalysis&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.dark, dark) || other.dark == dark)&&const DeepCollectionEquality().equals(other.palette, _palette)&&(identical(other.accent, accent) || other.accent == accent)&&(identical(other.statusBar, statusBar) || other.statusBar == statusBar)&&(identical(other.navigationBar, navigationBar) || other.navigationBar == navigationBar)&&(identical(other.statusBarColor, statusBarColor) || other.statusBarColor == statusBarColor)&&(identical(other.statusBarBusy, statusBarBusy) || other.statusBarBusy == statusBarBusy)&&const DeepCollectionEquality().equals(other.blocks, _blocks)&&const DeepCollectionEquality().equals(other.texts, _texts)&&(identical(other.focus, focus) || other.focus == focus)&&(identical(other.focusReason, focusReason) || other.focusReason == focusReason)&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other.sensitive, _sensitive)&&(identical(other.ocrAvailable, ocrAvailable) || other.ocrAvailable == ocrAvailable));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,width,height,dark,const DeepCollectionEquality().hash(_palette),accent,statusBar,navigationBar,statusBarColor,statusBarBusy,const DeepCollectionEquality().hash(_blocks),const DeepCollectionEquality().hash(_texts),focus,focusReason,type,const DeepCollectionEquality().hash(_sensitive),ocrAvailable);
}

@override
String toString() {
    return 'ScreenAnalysis(width: $width, height: $height, dark: $dark, palette: $palette, accent: $accent, statusBar: $statusBar, navigationBar: $navigationBar, statusBarColor: $statusBarColor, statusBarBusy: $statusBarBusy, blocks: $blocks, texts: $texts, focus: $focus, focusReason: $focusReason, type: $type, sensitive: $sensitive, ocrAvailable: $ocrAvailable)';
}


}

/// @nodoc
abstract mixin class _$ScreenAnalysisCopyWith<$Res> implements $ScreenAnalysisCopyWith<$Res> {
  factory _$ScreenAnalysisCopyWith(_ScreenAnalysis value, $Res Function(_ScreenAnalysis) _then) = __$ScreenAnalysisCopyWithImpl;
@override @useResult
$Res call({
 int width, int height, bool dark, List<PaletteColor> palette, int accent, double statusBar, double navigationBar, int statusBarColor, bool statusBarBusy, List<UiBlock> blocks, List<OcrText> texts, NRect focus, FocusReason focusReason, ScreenType type, List<SensitiveSpot> sensitive, bool ocrAvailable
});


@override $NRectCopyWith<$Res> get focus;

}
/// @nodoc
class __$ScreenAnalysisCopyWithImpl<$Res>
    implements _$ScreenAnalysisCopyWith<$Res> {
  __$ScreenAnalysisCopyWithImpl(this._self, this._then);

  final _ScreenAnalysis _self;
  final $Res Function(_ScreenAnalysis) _then;

/// Create a copy of ScreenAnalysis
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? width = null,Object? height = null,Object? dark = null,Object? palette = null,Object? accent = null,Object? statusBar = null,Object? navigationBar = null,Object? statusBarColor = null,Object? statusBarBusy = null,Object? blocks = null,Object? texts = null,Object? focus = null,Object? focusReason = null,Object? type = null,Object? sensitive = null,Object? ocrAvailable = null,}) {
  return _then(_ScreenAnalysis(
width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,dark: null == dark ? _self.dark : dark // ignore: cast_nullable_to_non_nullable
as bool,palette: null == palette ? _self._palette : palette // ignore: cast_nullable_to_non_nullable
as List<PaletteColor>,accent: null == accent ? _self.accent : accent // ignore: cast_nullable_to_non_nullable
as int,statusBar: null == statusBar ? _self.statusBar : statusBar // ignore: cast_nullable_to_non_nullable
as double,navigationBar: null == navigationBar ? _self.navigationBar : navigationBar // ignore: cast_nullable_to_non_nullable
as double,statusBarColor: null == statusBarColor ? _self.statusBarColor : statusBarColor // ignore: cast_nullable_to_non_nullable
as int,statusBarBusy: null == statusBarBusy ? _self.statusBarBusy : statusBarBusy // ignore: cast_nullable_to_non_nullable
as bool,blocks: null == blocks ? _self._blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<UiBlock>,texts: null == texts ? _self._texts : texts // ignore: cast_nullable_to_non_nullable
as List<OcrText>,focus: null == focus ? _self.focus : focus // ignore: cast_nullable_to_non_nullable
as NRect,focusReason: null == focusReason ? _self.focusReason : focusReason // ignore: cast_nullable_to_non_nullable
as FocusReason,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as ScreenType,sensitive: null == sensitive ? _self._sensitive : sensitive // ignore: cast_nullable_to_non_nullable
as List<SensitiveSpot>,ocrAvailable: null == ocrAvailable ? _self.ocrAvailable : ocrAvailable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ScreenAnalysis
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NRectCopyWith<$Res> get focus {
  
  return $NRectCopyWith<$Res>(_self.focus, (value) {
    return _then(_self.copyWith(focus: value));
  });
}
}

// dart format on
