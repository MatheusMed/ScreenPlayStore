// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'project.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppInfo {

 String get name; String get description; AppCategory? get category; PhraseLanguage? get language; int? get brandColor;
/// Create a copy of AppInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppInfoCopyWith<AppInfo> get copyWith => _$AppInfoCopyWithImpl<AppInfo>(this as AppInfo, _$identity);

  /// Serializes this AppInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AppInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppInfo&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.brandColor, _this.brandColor) || other.brandColor == _this.brandColor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AppInfo;
  return Object.hash(runtimeType,_this.name,_this.description,_this.category,_this.language,_this.brandColor);
}

@override
String toString() {
  final _this = this as AppInfo;
  return 'AppInfo(name: ${_this.name}, description: ${_this.description}, category: ${_this.category}, language: ${_this.language}, brandColor: ${_this.brandColor})';
}


}

/// @nodoc
abstract mixin class $AppInfoCopyWith<$Res>  {
  factory $AppInfoCopyWith(AppInfo value, $Res Function(AppInfo) _then) = _$AppInfoCopyWithImpl;
@useResult
$Res call({
 String name, String description, AppCategory? category, PhraseLanguage? language, int? brandColor
});




}
/// @nodoc
class _$AppInfoCopyWithImpl<$Res>
    implements $AppInfoCopyWith<$Res> {
  _$AppInfoCopyWithImpl(this._self, this._then);

  final AppInfo _self;
  final $Res Function(AppInfo) _then;

/// Create a copy of AppInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? description = null,Object? category = freezed,Object? language = freezed,Object? brandColor = freezed,}) {
  return _then(AppInfo(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as AppCategory?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as PhraseLanguage?,brandColor: freezed == brandColor ? _self.brandColor : brandColor // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppInfo].
extension AppInfoPatterns on AppInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppInfo value)  $default,){
final _that = this;
switch (_that) {
case _AppInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppInfo value)?  $default,){
final _that = this;
switch (_that) {
case _AppInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String description,  AppCategory? category,  PhraseLanguage? language,  int? brandColor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppInfo() when $default != null:
return $default(_that.name,_that.description,_that.category,_that.language,_that.brandColor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String description,  AppCategory? category,  PhraseLanguage? language,  int? brandColor)  $default,) {final _that = this;
switch (_that) {
case _AppInfo():
return $default(_that.name,_that.description,_that.category,_that.language,_that.brandColor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String description,  AppCategory? category,  PhraseLanguage? language,  int? brandColor)?  $default,) {final _that = this;
switch (_that) {
case _AppInfo() when $default != null:
return $default(_that.name,_that.description,_that.category,_that.language,_that.brandColor);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppInfo implements AppInfo {
  const _AppInfo({required this.name, this.description = '', this.category, this.language, this.brandColor});
  factory _AppInfo.fromJson(Map<String, dynamic> json) => _$AppInfoFromJson(json);

@override final  String name;
@override@JsonKey() final  String description;
@override final  AppCategory? category;
@override final  PhraseLanguage? language;
@override final  int? brandColor;

/// Create a copy of AppInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppInfoCopyWith<_AppInfo> get copyWith => __$AppInfoCopyWithImpl<_AppInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppInfo&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&(identical(other.language, language) || other.language == language)&&(identical(other.brandColor, brandColor) || other.brandColor == brandColor));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,description,category,language,brandColor);
}

@override
String toString() {
    return 'AppInfo(name: $name, description: $description, category: $category, language: $language, brandColor: $brandColor)';
}


}

/// @nodoc
abstract mixin class _$AppInfoCopyWith<$Res> implements $AppInfoCopyWith<$Res> {
  factory _$AppInfoCopyWith(_AppInfo value, $Res Function(_AppInfo) _then) = __$AppInfoCopyWithImpl;
@override @useResult
$Res call({
 String name, String description, AppCategory? category, PhraseLanguage? language, int? brandColor
});




}
/// @nodoc
class __$AppInfoCopyWithImpl<$Res>
    implements _$AppInfoCopyWith<$Res> {
  __$AppInfoCopyWithImpl(this._self, this._then);

  final _AppInfo _self;
  final $Res Function(_AppInfo) _then;

/// Create a copy of AppInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? description = null,Object? category = freezed,Object? language = freezed,Object? brandColor = freezed,}) {
  return _then(_AppInfo(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as AppCategory?,language: freezed == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as PhraseLanguage?,brandColor: freezed == brandColor ? _self.brandColor : brandColor // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$ShotItem {

 String get id; String get assetId; String get fileName; int get width; int get height; ScreenAnalysis? get analysis;/// Documento atual, com as edições do usuário.
@JsonKey(fromJson: _docFromJson, toJson: _docToJson) ShotDocument? get document;/// Última versão gerada pelo app, usada para restaurar e comparar.
@JsonKey(fromJson: _docFromJson, toJson: _docToJson) ShotDocument? get generated; List<String> get phrases; int get seed;/// O processamento falhou por completo nesta imagem.
 bool get failed;
/// Create a copy of ShotItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShotItemCopyWith<ShotItem> get copyWith => _$ShotItemCopyWithImpl<ShotItem>(this as ShotItem, _$identity);

  /// Serializes this ShotItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShotItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShotItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.assetId, _this.assetId) || other.assetId == _this.assetId)&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&(identical(other.width, _this.width) || other.width == _this.width)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.analysis, _this.analysis) || other.analysis == _this.analysis)&&(identical(other.document, _this.document) || other.document == _this.document)&&(identical(other.generated, _this.generated) || other.generated == _this.generated)&&const DeepCollectionEquality().equals(other.phrases, _this.phrases)&&(identical(other.seed, _this.seed) || other.seed == _this.seed)&&(identical(other.failed, _this.failed) || other.failed == _this.failed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShotItem;
  return Object.hash(runtimeType,_this.id,_this.assetId,_this.fileName,_this.width,_this.height,_this.analysis,_this.document,_this.generated,const DeepCollectionEquality().hash(_this.phrases),_this.seed,_this.failed);
}

@override
String toString() {
  final _this = this as ShotItem;
  return 'ShotItem(id: ${_this.id}, assetId: ${_this.assetId}, fileName: ${_this.fileName}, width: ${_this.width}, height: ${_this.height}, analysis: ${_this.analysis}, document: ${_this.document}, generated: ${_this.generated}, phrases: ${_this.phrases}, seed: ${_this.seed}, failed: ${_this.failed})';
}


}

/// @nodoc
abstract mixin class $ShotItemCopyWith<$Res>  {
  factory $ShotItemCopyWith(ShotItem value, $Res Function(ShotItem) _then) = _$ShotItemCopyWithImpl;
@useResult
$Res call({
 String id, String assetId, String fileName, int width, int height, ScreenAnalysis? analysis,@JsonKey(fromJson: _docFromJson, toJson: _docToJson) ShotDocument? document,@JsonKey(fromJson: _docFromJson, toJson: _docToJson) ShotDocument? generated, List<String> phrases, int seed, bool failed
});


$ScreenAnalysisCopyWith<$Res>? get analysis;$ShotDocumentCopyWith<$Res>? get document;$ShotDocumentCopyWith<$Res>? get generated;

}
/// @nodoc
class _$ShotItemCopyWithImpl<$Res>
    implements $ShotItemCopyWith<$Res> {
  _$ShotItemCopyWithImpl(this._self, this._then);

  final ShotItem _self;
  final $Res Function(ShotItem) _then;

/// Create a copy of ShotItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? assetId = null,Object? fileName = null,Object? width = null,Object? height = null,Object? analysis = freezed,Object? document = freezed,Object? generated = freezed,Object? phrases = null,Object? seed = null,Object? failed = null,}) {
  return _then(ShotItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,assetId: null == assetId ? _self.assetId : assetId // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,analysis: freezed == analysis ? _self.analysis : analysis // ignore: cast_nullable_to_non_nullable
as ScreenAnalysis?,document: freezed == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as ShotDocument?,generated: freezed == generated ? _self.generated : generated // ignore: cast_nullable_to_non_nullable
as ShotDocument?,phrases: null == phrases ? _self.phrases : phrases // ignore: cast_nullable_to_non_nullable
as List<String>,seed: null == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as int,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ShotItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenAnalysisCopyWith<$Res>? get analysis {
    if (_self.analysis == null) {
    return null;
  }

  return $ScreenAnalysisCopyWith<$Res>(_self.analysis!, (value) {
    return _then(_self.copyWith(analysis: value));
  });
}/// Create a copy of ShotItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShotDocumentCopyWith<$Res>? get document {
    if (_self.document == null) {
    return null;
  }

  return $ShotDocumentCopyWith<$Res>(_self.document!, (value) {
    return _then(_self.copyWith(document: value));
  });
}/// Create a copy of ShotItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShotDocumentCopyWith<$Res>? get generated {
    if (_self.generated == null) {
    return null;
  }

  return $ShotDocumentCopyWith<$Res>(_self.generated!, (value) {
    return _then(_self.copyWith(generated: value));
  });
}
}


/// Adds pattern-matching-related methods to [ShotItem].
extension ShotItemPatterns on ShotItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShotItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShotItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShotItem value)  $default,){
final _that = this;
switch (_that) {
case _ShotItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShotItem value)?  $default,){
final _that = this;
switch (_that) {
case _ShotItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String assetId,  String fileName,  int width,  int height,  ScreenAnalysis? analysis, @JsonKey(fromJson: _docFromJson, toJson: _docToJson)  ShotDocument? document, @JsonKey(fromJson: _docFromJson, toJson: _docToJson)  ShotDocument? generated,  List<String> phrases,  int seed,  bool failed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShotItem() when $default != null:
return $default(_that.id,_that.assetId,_that.fileName,_that.width,_that.height,_that.analysis,_that.document,_that.generated,_that.phrases,_that.seed,_that.failed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String assetId,  String fileName,  int width,  int height,  ScreenAnalysis? analysis, @JsonKey(fromJson: _docFromJson, toJson: _docToJson)  ShotDocument? document, @JsonKey(fromJson: _docFromJson, toJson: _docToJson)  ShotDocument? generated,  List<String> phrases,  int seed,  bool failed)  $default,) {final _that = this;
switch (_that) {
case _ShotItem():
return $default(_that.id,_that.assetId,_that.fileName,_that.width,_that.height,_that.analysis,_that.document,_that.generated,_that.phrases,_that.seed,_that.failed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String assetId,  String fileName,  int width,  int height,  ScreenAnalysis? analysis, @JsonKey(fromJson: _docFromJson, toJson: _docToJson)  ShotDocument? document, @JsonKey(fromJson: _docFromJson, toJson: _docToJson)  ShotDocument? generated,  List<String> phrases,  int seed,  bool failed)?  $default,) {final _that = this;
switch (_that) {
case _ShotItem() when $default != null:
return $default(_that.id,_that.assetId,_that.fileName,_that.width,_that.height,_that.analysis,_that.document,_that.generated,_that.phrases,_that.seed,_that.failed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShotItem extends ShotItem {
  const _ShotItem({required this.id, required this.assetId, required this.fileName, required this.width, required this.height, this.analysis, @JsonKey(fromJson: _docFromJson, toJson: _docToJson) this.document, @JsonKey(fromJson: _docFromJson, toJson: _docToJson) this.generated,  List<String> phrases = const <String>[], this.seed = 0, this.failed = false}): _phrases = phrases,super._();
  factory _ShotItem.fromJson(Map<String, dynamic> json) => _$ShotItemFromJson(json);

@override final  String id;
@override final  String assetId;
@override final  String fileName;
@override final  int width;
@override final  int height;
@override final  ScreenAnalysis? analysis;
/// Documento atual, com as edições do usuário.
@override@JsonKey(fromJson: _docFromJson, toJson: _docToJson) final  ShotDocument? document;
/// Última versão gerada pelo app, usada para restaurar e comparar.
@override@JsonKey(fromJson: _docFromJson, toJson: _docToJson) final  ShotDocument? generated;
 final  List<String> _phrases;
@override@JsonKey() List<String> get phrases {
  if (_phrases is EqualUnmodifiableListView) return _phrases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_phrases);
}

@override@JsonKey() final  int seed;
/// O processamento falhou por completo nesta imagem.
@override@JsonKey() final  bool failed;

/// Create a copy of ShotItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShotItemCopyWith<_ShotItem> get copyWith => __$ShotItemCopyWithImpl<_ShotItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShotItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShotItem&&(identical(other.id, id) || other.id == id)&&(identical(other.assetId, assetId) || other.assetId == assetId)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.width, width) || other.width == width)&&(identical(other.height, height) || other.height == height)&&(identical(other.analysis, analysis) || other.analysis == analysis)&&(identical(other.document, document) || other.document == document)&&(identical(other.generated, generated) || other.generated == generated)&&const DeepCollectionEquality().equals(other.phrases, _phrases)&&(identical(other.seed, seed) || other.seed == seed)&&(identical(other.failed, failed) || other.failed == failed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,assetId,fileName,width,height,analysis,document,generated,const DeepCollectionEquality().hash(_phrases),seed,failed);
}

@override
String toString() {
    return 'ShotItem(id: $id, assetId: $assetId, fileName: $fileName, width: $width, height: $height, analysis: $analysis, document: $document, generated: $generated, phrases: $phrases, seed: $seed, failed: $failed)';
}


}

/// @nodoc
abstract mixin class _$ShotItemCopyWith<$Res> implements $ShotItemCopyWith<$Res> {
  factory _$ShotItemCopyWith(_ShotItem value, $Res Function(_ShotItem) _then) = __$ShotItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String assetId, String fileName, int width, int height, ScreenAnalysis? analysis,@JsonKey(fromJson: _docFromJson, toJson: _docToJson) ShotDocument? document,@JsonKey(fromJson: _docFromJson, toJson: _docToJson) ShotDocument? generated, List<String> phrases, int seed, bool failed
});


@override $ScreenAnalysisCopyWith<$Res>? get analysis;@override $ShotDocumentCopyWith<$Res>? get document;@override $ShotDocumentCopyWith<$Res>? get generated;

}
/// @nodoc
class __$ShotItemCopyWithImpl<$Res>
    implements _$ShotItemCopyWith<$Res> {
  __$ShotItemCopyWithImpl(this._self, this._then);

  final _ShotItem _self;
  final $Res Function(_ShotItem) _then;

/// Create a copy of ShotItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? assetId = null,Object? fileName = null,Object? width = null,Object? height = null,Object? analysis = freezed,Object? document = freezed,Object? generated = freezed,Object? phrases = null,Object? seed = null,Object? failed = null,}) {
  return _then(_ShotItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,assetId: null == assetId ? _self.assetId : assetId // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,width: null == width ? _self.width : width // ignore: cast_nullable_to_non_nullable
as int,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as int,analysis: freezed == analysis ? _self.analysis : analysis // ignore: cast_nullable_to_non_nullable
as ScreenAnalysis?,document: freezed == document ? _self.document : document // ignore: cast_nullable_to_non_nullable
as ShotDocument?,generated: freezed == generated ? _self.generated : generated // ignore: cast_nullable_to_non_nullable
as ShotDocument?,phrases: null == phrases ? _self._phrases : phrases // ignore: cast_nullable_to_non_nullable
as List<String>,seed: null == seed ? _self.seed : seed // ignore: cast_nullable_to_non_nullable
as int,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ShotItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScreenAnalysisCopyWith<$Res>? get analysis {
    if (_self.analysis == null) {
    return null;
  }

  return $ScreenAnalysisCopyWith<$Res>(_self.analysis!, (value) {
    return _then(_self.copyWith(analysis: value));
  });
}/// Create a copy of ShotItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShotDocumentCopyWith<$Res>? get document {
    if (_self.document == null) {
    return null;
  }

  return $ShotDocumentCopyWith<$Res>(_self.document!, (value) {
    return _then(_self.copyWith(document: value));
  });
}/// Create a copy of ShotItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ShotDocumentCopyWith<$Res>? get generated {
    if (_self.generated == null) {
    return null;
  }

  return $ShotDocumentCopyWith<$Res>(_self.generated!, (value) {
    return _then(_self.copyWith(generated: value));
  });
}
}


/// @nodoc
mixin _$Project {

 String get id; AppInfo get app; StoreFormat get format; ComposeMode get mode; List<ShotItem> get items;/// Semente do estilo comum a todas as imagens.
 int get styleSeed; DateTime get updatedAt;
/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProjectCopyWith<Project> get copyWith => _$ProjectCopyWithImpl<Project>(this as Project, _$identity);

  /// Serializes this Project to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Project;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Project&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.app, _this.app) || other.app == _this.app)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.styleSeed, _this.styleSeed) || other.styleSeed == _this.styleSeed)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Project;
  return Object.hash(runtimeType,_this.id,_this.app,_this.format,_this.mode,const DeepCollectionEquality().hash(_this.items),_this.styleSeed,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Project;
  return 'Project(id: ${_this.id}, app: ${_this.app}, format: ${_this.format}, mode: ${_this.mode}, items: ${_this.items}, styleSeed: ${_this.styleSeed}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ProjectCopyWith<$Res>  {
  factory $ProjectCopyWith(Project value, $Res Function(Project) _then) = _$ProjectCopyWithImpl;
@useResult
$Res call({
 String id, AppInfo app, StoreFormat format, ComposeMode mode, List<ShotItem> items, int styleSeed, DateTime updatedAt
});


$AppInfoCopyWith<$Res> get app;

}
/// @nodoc
class _$ProjectCopyWithImpl<$Res>
    implements $ProjectCopyWith<$Res> {
  _$ProjectCopyWithImpl(this._self, this._then);

  final Project _self;
  final $Res Function(Project) _then;

/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? app = null,Object? format = null,Object? mode = null,Object? items = null,Object? styleSeed = null,Object? updatedAt = null,}) {
  return _then(Project(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,app: null == app ? _self.app : app // ignore: cast_nullable_to_non_nullable
as AppInfo,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as StoreFormat,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ComposeMode,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ShotItem>,styleSeed: null == styleSeed ? _self.styleSeed : styleSeed // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppInfoCopyWith<$Res> get app {
  
  return $AppInfoCopyWith<$Res>(_self.app, (value) {
    return _then(_self.copyWith(app: value));
  });
}
}


/// Adds pattern-matching-related methods to [Project].
extension ProjectPatterns on Project {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Project value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Project() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Project value)  $default,){
final _that = this;
switch (_that) {
case _Project():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Project value)?  $default,){
final _that = this;
switch (_that) {
case _Project() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  AppInfo app,  StoreFormat format,  ComposeMode mode,  List<ShotItem> items,  int styleSeed,  DateTime updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Project() when $default != null:
return $default(_that.id,_that.app,_that.format,_that.mode,_that.items,_that.styleSeed,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  AppInfo app,  StoreFormat format,  ComposeMode mode,  List<ShotItem> items,  int styleSeed,  DateTime updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Project():
return $default(_that.id,_that.app,_that.format,_that.mode,_that.items,_that.styleSeed,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  AppInfo app,  StoreFormat format,  ComposeMode mode,  List<ShotItem> items,  int styleSeed,  DateTime updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Project() when $default != null:
return $default(_that.id,_that.app,_that.format,_that.mode,_that.items,_that.styleSeed,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Project extends Project {
  const _Project({required this.id, required this.app, this.format = StoreFormat.phonePortrait, this.mode = ComposeMode.automatic,  List<ShotItem> items = const <ShotItem>[], this.styleSeed = 0, required this.updatedAt}): _items = items,super._();
  factory _Project.fromJson(Map<String, dynamic> json) => _$ProjectFromJson(json);

@override final  String id;
@override final  AppInfo app;
@override@JsonKey() final  StoreFormat format;
@override@JsonKey() final  ComposeMode mode;
 final  List<ShotItem> _items;
@override@JsonKey() List<ShotItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// Semente do estilo comum a todas as imagens.
@override@JsonKey() final  int styleSeed;
@override final  DateTime updatedAt;

/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProjectCopyWith<_Project> get copyWith => __$ProjectCopyWithImpl<_Project>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProjectToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Project&&(identical(other.id, id) || other.id == id)&&(identical(other.app, app) || other.app == app)&&(identical(other.format, format) || other.format == format)&&(identical(other.mode, mode) || other.mode == mode)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.styleSeed, styleSeed) || other.styleSeed == styleSeed)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,app,format,mode,const DeepCollectionEquality().hash(_items),styleSeed,updatedAt);
}

@override
String toString() {
    return 'Project(id: $id, app: $app, format: $format, mode: $mode, items: $items, styleSeed: $styleSeed, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ProjectCopyWith<$Res> implements $ProjectCopyWith<$Res> {
  factory _$ProjectCopyWith(_Project value, $Res Function(_Project) _then) = __$ProjectCopyWithImpl;
@override @useResult
$Res call({
 String id, AppInfo app, StoreFormat format, ComposeMode mode, List<ShotItem> items, int styleSeed, DateTime updatedAt
});


@override $AppInfoCopyWith<$Res> get app;

}
/// @nodoc
class __$ProjectCopyWithImpl<$Res>
    implements _$ProjectCopyWith<$Res> {
  __$ProjectCopyWithImpl(this._self, this._then);

  final _Project _self;
  final $Res Function(_Project) _then;

/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? app = null,Object? format = null,Object? mode = null,Object? items = null,Object? styleSeed = null,Object? updatedAt = null,}) {
  return _then(_Project(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,app: null == app ? _self.app : app // ignore: cast_nullable_to_non_nullable
as AppInfo,format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as StoreFormat,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as ComposeMode,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ShotItem>,styleSeed: null == styleSeed ? _self.styleSeed : styleSeed // ignore: cast_nullable_to_non_nullable
as int,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of Project
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppInfoCopyWith<$Res> get app {
  
  return $AppInfoCopyWith<$Res>(_self.app, (value) {
    return _then(_self.copyWith(app: value));
  });
}
}

// dart format on
