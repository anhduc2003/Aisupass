// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_content_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GithubContentDto {

@JsonKey(fromJson: _asString) String get name;@JsonKey(fromJson: _asString) String get path;@JsonKey(fromJson: _asString) String get sha;@JsonKey(fromJson: _asInt) int get size;@JsonKey(fromJson: _asString) String get type; String? get content;@JsonKey(fromJson: _asString) String get encoding;@JsonKey(name: 'html_url', fromJson: _asString) String get htmlUrl;@JsonKey(name: 'download_url') String? get downloadUrl;
/// Create a copy of GithubContentDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubContentDtoCopyWith<GithubContentDto> get copyWith => _$GithubContentDtoCopyWithImpl<GithubContentDto>(this as GithubContentDto, _$identity);

  /// Serializes this GithubContentDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubContentDto&&(identical(other.name, name) || other.name == name)&&(identical(other.path, path) || other.path == path)&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.size, size) || other.size == size)&&(identical(other.type, type) || other.type == type)&&(identical(other.content, content) || other.content == content)&&(identical(other.encoding, encoding) || other.encoding == encoding)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.downloadUrl, downloadUrl) || other.downloadUrl == downloadUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,path,sha,size,type,content,encoding,htmlUrl,downloadUrl);

@override
String toString() {
  return 'GithubContentDto(name: $name, path: $path, sha: $sha, size: $size, type: $type, content: $content, encoding: $encoding, htmlUrl: $htmlUrl, downloadUrl: $downloadUrl)';
}


}

/// @nodoc
abstract mixin class $GithubContentDtoCopyWith<$Res>  {
  factory $GithubContentDtoCopyWith(GithubContentDto value, $Res Function(GithubContentDto) _then) = _$GithubContentDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _asString) String name,@JsonKey(fromJson: _asString) String path,@JsonKey(fromJson: _asString) String sha,@JsonKey(fromJson: _asInt) int size,@JsonKey(fromJson: _asString) String type, String? content,@JsonKey(fromJson: _asString) String encoding,@JsonKey(name: 'html_url', fromJson: _asString) String htmlUrl,@JsonKey(name: 'download_url') String? downloadUrl
});




}
/// @nodoc
class _$GithubContentDtoCopyWithImpl<$Res>
    implements $GithubContentDtoCopyWith<$Res> {
  _$GithubContentDtoCopyWithImpl(this._self, this._then);

  final GithubContentDto _self;
  final $Res Function(GithubContentDto) _then;

/// Create a copy of GithubContentDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? path = null,Object? sha = null,Object? size = null,Object? type = null,Object? content = freezed,Object? encoding = null,Object? htmlUrl = null,Object? downloadUrl = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,encoding: null == encoding ? _self.encoding : encoding // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,downloadUrl: freezed == downloadUrl ? _self.downloadUrl : downloadUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubContentDto].
extension GithubContentDtoPatterns on GithubContentDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubContentDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubContentDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubContentDto value)  $default,){
final _that = this;
switch (_that) {
case _GithubContentDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubContentDto value)?  $default,){
final _that = this;
switch (_that) {
case _GithubContentDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String name, @JsonKey(fromJson: _asString)  String path, @JsonKey(fromJson: _asString)  String sha, @JsonKey(fromJson: _asInt)  int size, @JsonKey(fromJson: _asString)  String type,  String? content, @JsonKey(fromJson: _asString)  String encoding, @JsonKey(name: 'html_url', fromJson: _asString)  String htmlUrl, @JsonKey(name: 'download_url')  String? downloadUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubContentDto() when $default != null:
return $default(_that.name,_that.path,_that.sha,_that.size,_that.type,_that.content,_that.encoding,_that.htmlUrl,_that.downloadUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String name, @JsonKey(fromJson: _asString)  String path, @JsonKey(fromJson: _asString)  String sha, @JsonKey(fromJson: _asInt)  int size, @JsonKey(fromJson: _asString)  String type,  String? content, @JsonKey(fromJson: _asString)  String encoding, @JsonKey(name: 'html_url', fromJson: _asString)  String htmlUrl, @JsonKey(name: 'download_url')  String? downloadUrl)  $default,) {final _that = this;
switch (_that) {
case _GithubContentDto():
return $default(_that.name,_that.path,_that.sha,_that.size,_that.type,_that.content,_that.encoding,_that.htmlUrl,_that.downloadUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _asString)  String name, @JsonKey(fromJson: _asString)  String path, @JsonKey(fromJson: _asString)  String sha, @JsonKey(fromJson: _asInt)  int size, @JsonKey(fromJson: _asString)  String type,  String? content, @JsonKey(fromJson: _asString)  String encoding, @JsonKey(name: 'html_url', fromJson: _asString)  String htmlUrl, @JsonKey(name: 'download_url')  String? downloadUrl)?  $default,) {final _that = this;
switch (_that) {
case _GithubContentDto() when $default != null:
return $default(_that.name,_that.path,_that.sha,_that.size,_that.type,_that.content,_that.encoding,_that.htmlUrl,_that.downloadUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubContentDto extends GithubContentDto {
  const _GithubContentDto({@JsonKey(fromJson: _asString) this.name = '', @JsonKey(fromJson: _asString) this.path = '', @JsonKey(fromJson: _asString) this.sha = '', @JsonKey(fromJson: _asInt) this.size = 0, @JsonKey(fromJson: _asString) this.type = '', this.content, @JsonKey(fromJson: _asString) this.encoding = '', @JsonKey(name: 'html_url', fromJson: _asString) this.htmlUrl = '', @JsonKey(name: 'download_url') this.downloadUrl}): super._();
  factory _GithubContentDto.fromJson(Map<String, dynamic> json) => _$GithubContentDtoFromJson(json);

@override@JsonKey(fromJson: _asString) final  String name;
@override@JsonKey(fromJson: _asString) final  String path;
@override@JsonKey(fromJson: _asString) final  String sha;
@override@JsonKey(fromJson: _asInt) final  int size;
@override@JsonKey(fromJson: _asString) final  String type;
@override final  String? content;
@override@JsonKey(fromJson: _asString) final  String encoding;
@override@JsonKey(name: 'html_url', fromJson: _asString) final  String htmlUrl;
@override@JsonKey(name: 'download_url') final  String? downloadUrl;

/// Create a copy of GithubContentDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubContentDtoCopyWith<_GithubContentDto> get copyWith => __$GithubContentDtoCopyWithImpl<_GithubContentDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubContentDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubContentDto&&(identical(other.name, name) || other.name == name)&&(identical(other.path, path) || other.path == path)&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.size, size) || other.size == size)&&(identical(other.type, type) || other.type == type)&&(identical(other.content, content) || other.content == content)&&(identical(other.encoding, encoding) || other.encoding == encoding)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.downloadUrl, downloadUrl) || other.downloadUrl == downloadUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,path,sha,size,type,content,encoding,htmlUrl,downloadUrl);

@override
String toString() {
  return 'GithubContentDto(name: $name, path: $path, sha: $sha, size: $size, type: $type, content: $content, encoding: $encoding, htmlUrl: $htmlUrl, downloadUrl: $downloadUrl)';
}


}

/// @nodoc
abstract mixin class _$GithubContentDtoCopyWith<$Res> implements $GithubContentDtoCopyWith<$Res> {
  factory _$GithubContentDtoCopyWith(_GithubContentDto value, $Res Function(_GithubContentDto) _then) = __$GithubContentDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _asString) String name,@JsonKey(fromJson: _asString) String path,@JsonKey(fromJson: _asString) String sha,@JsonKey(fromJson: _asInt) int size,@JsonKey(fromJson: _asString) String type, String? content,@JsonKey(fromJson: _asString) String encoding,@JsonKey(name: 'html_url', fromJson: _asString) String htmlUrl,@JsonKey(name: 'download_url') String? downloadUrl
});




}
/// @nodoc
class __$GithubContentDtoCopyWithImpl<$Res>
    implements _$GithubContentDtoCopyWith<$Res> {
  __$GithubContentDtoCopyWithImpl(this._self, this._then);

  final _GithubContentDto _self;
  final $Res Function(_GithubContentDto) _then;

/// Create a copy of GithubContentDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? path = null,Object? sha = null,Object? size = null,Object? type = null,Object? content = freezed,Object? encoding = null,Object? htmlUrl = null,Object? downloadUrl = freezed,}) {
  return _then(_GithubContentDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String?,encoding: null == encoding ? _self.encoding : encoding // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,downloadUrl: freezed == downloadUrl ? _self.downloadUrl : downloadUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
