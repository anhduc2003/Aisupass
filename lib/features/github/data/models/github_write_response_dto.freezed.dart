// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_write_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GithubWriteResponseDto {

 GithubContentDto? get content; GithubCommitRefDto? get commit;
/// Create a copy of GithubWriteResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubWriteResponseDtoCopyWith<GithubWriteResponseDto> get copyWith => _$GithubWriteResponseDtoCopyWithImpl<GithubWriteResponseDto>(this as GithubWriteResponseDto, _$identity);

  /// Serializes this GithubWriteResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubWriteResponseDto&&(identical(other.content, content) || other.content == content)&&(identical(other.commit, commit) || other.commit == commit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,content,commit);

@override
String toString() {
  return 'GithubWriteResponseDto(content: $content, commit: $commit)';
}


}

/// @nodoc
abstract mixin class $GithubWriteResponseDtoCopyWith<$Res>  {
  factory $GithubWriteResponseDtoCopyWith(GithubWriteResponseDto value, $Res Function(GithubWriteResponseDto) _then) = _$GithubWriteResponseDtoCopyWithImpl;
@useResult
$Res call({
 GithubContentDto? content, GithubCommitRefDto? commit
});


$GithubContentDtoCopyWith<$Res>? get content;$GithubCommitRefDtoCopyWith<$Res>? get commit;

}
/// @nodoc
class _$GithubWriteResponseDtoCopyWithImpl<$Res>
    implements $GithubWriteResponseDtoCopyWith<$Res> {
  _$GithubWriteResponseDtoCopyWithImpl(this._self, this._then);

  final GithubWriteResponseDto _self;
  final $Res Function(GithubWriteResponseDto) _then;

/// Create a copy of GithubWriteResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? content = freezed,Object? commit = freezed,}) {
  return _then(_self.copyWith(
content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as GithubContentDto?,commit: freezed == commit ? _self.commit : commit // ignore: cast_nullable_to_non_nullable
as GithubCommitRefDto?,
  ));
}
/// Create a copy of GithubWriteResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubContentDtoCopyWith<$Res>? get content {
    if (_self.content == null) {
    return null;
  }

  return $GithubContentDtoCopyWith<$Res>(_self.content!, (value) {
    return _then(_self.copyWith(content: value));
  });
}/// Create a copy of GithubWriteResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubCommitRefDtoCopyWith<$Res>? get commit {
    if (_self.commit == null) {
    return null;
  }

  return $GithubCommitRefDtoCopyWith<$Res>(_self.commit!, (value) {
    return _then(_self.copyWith(commit: value));
  });
}
}


/// Adds pattern-matching-related methods to [GithubWriteResponseDto].
extension GithubWriteResponseDtoPatterns on GithubWriteResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubWriteResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubWriteResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubWriteResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _GithubWriteResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubWriteResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _GithubWriteResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GithubContentDto? content,  GithubCommitRefDto? commit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubWriteResponseDto() when $default != null:
return $default(_that.content,_that.commit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GithubContentDto? content,  GithubCommitRefDto? commit)  $default,) {final _that = this;
switch (_that) {
case _GithubWriteResponseDto():
return $default(_that.content,_that.commit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GithubContentDto? content,  GithubCommitRefDto? commit)?  $default,) {final _that = this;
switch (_that) {
case _GithubWriteResponseDto() when $default != null:
return $default(_that.content,_that.commit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubWriteResponseDto extends GithubWriteResponseDto {
  const _GithubWriteResponseDto({this.content, this.commit}): super._();
  factory _GithubWriteResponseDto.fromJson(Map<String, dynamic> json) => _$GithubWriteResponseDtoFromJson(json);

@override final  GithubContentDto? content;
@override final  GithubCommitRefDto? commit;

/// Create a copy of GithubWriteResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubWriteResponseDtoCopyWith<_GithubWriteResponseDto> get copyWith => __$GithubWriteResponseDtoCopyWithImpl<_GithubWriteResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubWriteResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubWriteResponseDto&&(identical(other.content, content) || other.content == content)&&(identical(other.commit, commit) || other.commit == commit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,content,commit);

@override
String toString() {
  return 'GithubWriteResponseDto(content: $content, commit: $commit)';
}


}

/// @nodoc
abstract mixin class _$GithubWriteResponseDtoCopyWith<$Res> implements $GithubWriteResponseDtoCopyWith<$Res> {
  factory _$GithubWriteResponseDtoCopyWith(_GithubWriteResponseDto value, $Res Function(_GithubWriteResponseDto) _then) = __$GithubWriteResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 GithubContentDto? content, GithubCommitRefDto? commit
});


@override $GithubContentDtoCopyWith<$Res>? get content;@override $GithubCommitRefDtoCopyWith<$Res>? get commit;

}
/// @nodoc
class __$GithubWriteResponseDtoCopyWithImpl<$Res>
    implements _$GithubWriteResponseDtoCopyWith<$Res> {
  __$GithubWriteResponseDtoCopyWithImpl(this._self, this._then);

  final _GithubWriteResponseDto _self;
  final $Res Function(_GithubWriteResponseDto) _then;

/// Create a copy of GithubWriteResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? content = freezed,Object? commit = freezed,}) {
  return _then(_GithubWriteResponseDto(
content: freezed == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as GithubContentDto?,commit: freezed == commit ? _self.commit : commit // ignore: cast_nullable_to_non_nullable
as GithubCommitRefDto?,
  ));
}

/// Create a copy of GithubWriteResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubContentDtoCopyWith<$Res>? get content {
    if (_self.content == null) {
    return null;
  }

  return $GithubContentDtoCopyWith<$Res>(_self.content!, (value) {
    return _then(_self.copyWith(content: value));
  });
}/// Create a copy of GithubWriteResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubCommitRefDtoCopyWith<$Res>? get commit {
    if (_self.commit == null) {
    return null;
  }

  return $GithubCommitRefDtoCopyWith<$Res>(_self.commit!, (value) {
    return _then(_self.copyWith(commit: value));
  });
}
}


/// @nodoc
mixin _$GithubCommitRefDto {

@JsonKey(fromJson: _asString) String get sha;@JsonKey(name: 'html_url', fromJson: _asString) String get htmlUrl;@JsonKey(fromJson: _asString) String get message;
/// Create a copy of GithubCommitRefDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubCommitRefDtoCopyWith<GithubCommitRefDto> get copyWith => _$GithubCommitRefDtoCopyWithImpl<GithubCommitRefDto>(this as GithubCommitRefDto, _$identity);

  /// Serializes this GithubCommitRefDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubCommitRefDto&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sha,htmlUrl,message);

@override
String toString() {
  return 'GithubCommitRefDto(sha: $sha, htmlUrl: $htmlUrl, message: $message)';
}


}

/// @nodoc
abstract mixin class $GithubCommitRefDtoCopyWith<$Res>  {
  factory $GithubCommitRefDtoCopyWith(GithubCommitRefDto value, $Res Function(GithubCommitRefDto) _then) = _$GithubCommitRefDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _asString) String sha,@JsonKey(name: 'html_url', fromJson: _asString) String htmlUrl,@JsonKey(fromJson: _asString) String message
});




}
/// @nodoc
class _$GithubCommitRefDtoCopyWithImpl<$Res>
    implements $GithubCommitRefDtoCopyWith<$Res> {
  _$GithubCommitRefDtoCopyWithImpl(this._self, this._then);

  final GithubCommitRefDto _self;
  final $Res Function(GithubCommitRefDto) _then;

/// Create a copy of GithubCommitRefDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sha = null,Object? htmlUrl = null,Object? message = null,}) {
  return _then(_self.copyWith(
sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubCommitRefDto].
extension GithubCommitRefDtoPatterns on GithubCommitRefDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubCommitRefDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubCommitRefDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubCommitRefDto value)  $default,){
final _that = this;
switch (_that) {
case _GithubCommitRefDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubCommitRefDto value)?  $default,){
final _that = this;
switch (_that) {
case _GithubCommitRefDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String sha, @JsonKey(name: 'html_url', fromJson: _asString)  String htmlUrl, @JsonKey(fromJson: _asString)  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubCommitRefDto() when $default != null:
return $default(_that.sha,_that.htmlUrl,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String sha, @JsonKey(name: 'html_url', fromJson: _asString)  String htmlUrl, @JsonKey(fromJson: _asString)  String message)  $default,) {final _that = this;
switch (_that) {
case _GithubCommitRefDto():
return $default(_that.sha,_that.htmlUrl,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _asString)  String sha, @JsonKey(name: 'html_url', fromJson: _asString)  String htmlUrl, @JsonKey(fromJson: _asString)  String message)?  $default,) {final _that = this;
switch (_that) {
case _GithubCommitRefDto() when $default != null:
return $default(_that.sha,_that.htmlUrl,_that.message);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubCommitRefDto implements GithubCommitRefDto {
  const _GithubCommitRefDto({@JsonKey(fromJson: _asString) this.sha = '', @JsonKey(name: 'html_url', fromJson: _asString) this.htmlUrl = '', @JsonKey(fromJson: _asString) this.message = ''});
  factory _GithubCommitRefDto.fromJson(Map<String, dynamic> json) => _$GithubCommitRefDtoFromJson(json);

@override@JsonKey(fromJson: _asString) final  String sha;
@override@JsonKey(name: 'html_url', fromJson: _asString) final  String htmlUrl;
@override@JsonKey(fromJson: _asString) final  String message;

/// Create a copy of GithubCommitRefDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubCommitRefDtoCopyWith<_GithubCommitRefDto> get copyWith => __$GithubCommitRefDtoCopyWithImpl<_GithubCommitRefDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubCommitRefDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubCommitRefDto&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.message, message) || other.message == message));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sha,htmlUrl,message);

@override
String toString() {
  return 'GithubCommitRefDto(sha: $sha, htmlUrl: $htmlUrl, message: $message)';
}


}

/// @nodoc
abstract mixin class _$GithubCommitRefDtoCopyWith<$Res> implements $GithubCommitRefDtoCopyWith<$Res> {
  factory _$GithubCommitRefDtoCopyWith(_GithubCommitRefDto value, $Res Function(_GithubCommitRefDto) _then) = __$GithubCommitRefDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _asString) String sha,@JsonKey(name: 'html_url', fromJson: _asString) String htmlUrl,@JsonKey(fromJson: _asString) String message
});




}
/// @nodoc
class __$GithubCommitRefDtoCopyWithImpl<$Res>
    implements _$GithubCommitRefDtoCopyWith<$Res> {
  __$GithubCommitRefDtoCopyWithImpl(this._self, this._then);

  final _GithubCommitRefDto _self;
  final $Res Function(_GithubCommitRefDto) _then;

/// Create a copy of GithubCommitRefDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sha = null,Object? htmlUrl = null,Object? message = null,}) {
  return _then(_GithubCommitRefDto(
sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
