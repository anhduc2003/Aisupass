// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_commit_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GithubCommitDto {

@JsonKey(fromJson: _asString) String get sha;@JsonKey(name: 'html_url', fromJson: _asString) String get htmlUrl; GithubCommitInfoDto? get commit; GithubCommitUserDto? get author;
/// Create a copy of GithubCommitDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubCommitDtoCopyWith<GithubCommitDto> get copyWith => _$GithubCommitDtoCopyWithImpl<GithubCommitDto>(this as GithubCommitDto, _$identity);

  /// Serializes this GithubCommitDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubCommitDto&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.commit, commit) || other.commit == commit)&&(identical(other.author, author) || other.author == author));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sha,htmlUrl,commit,author);

@override
String toString() {
  return 'GithubCommitDto(sha: $sha, htmlUrl: $htmlUrl, commit: $commit, author: $author)';
}


}

/// @nodoc
abstract mixin class $GithubCommitDtoCopyWith<$Res>  {
  factory $GithubCommitDtoCopyWith(GithubCommitDto value, $Res Function(GithubCommitDto) _then) = _$GithubCommitDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _asString) String sha,@JsonKey(name: 'html_url', fromJson: _asString) String htmlUrl, GithubCommitInfoDto? commit, GithubCommitUserDto? author
});


$GithubCommitInfoDtoCopyWith<$Res>? get commit;$GithubCommitUserDtoCopyWith<$Res>? get author;

}
/// @nodoc
class _$GithubCommitDtoCopyWithImpl<$Res>
    implements $GithubCommitDtoCopyWith<$Res> {
  _$GithubCommitDtoCopyWithImpl(this._self, this._then);

  final GithubCommitDto _self;
  final $Res Function(GithubCommitDto) _then;

/// Create a copy of GithubCommitDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sha = null,Object? htmlUrl = null,Object? commit = freezed,Object? author = freezed,}) {
  return _then(_self.copyWith(
sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,commit: freezed == commit ? _self.commit : commit // ignore: cast_nullable_to_non_nullable
as GithubCommitInfoDto?,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as GithubCommitUserDto?,
  ));
}
/// Create a copy of GithubCommitDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubCommitInfoDtoCopyWith<$Res>? get commit {
    if (_self.commit == null) {
    return null;
  }

  return $GithubCommitInfoDtoCopyWith<$Res>(_self.commit!, (value) {
    return _then(_self.copyWith(commit: value));
  });
}/// Create a copy of GithubCommitDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubCommitUserDtoCopyWith<$Res>? get author {
    if (_self.author == null) {
    return null;
  }

  return $GithubCommitUserDtoCopyWith<$Res>(_self.author!, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}


/// Adds pattern-matching-related methods to [GithubCommitDto].
extension GithubCommitDtoPatterns on GithubCommitDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubCommitDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubCommitDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubCommitDto value)  $default,){
final _that = this;
switch (_that) {
case _GithubCommitDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubCommitDto value)?  $default,){
final _that = this;
switch (_that) {
case _GithubCommitDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String sha, @JsonKey(name: 'html_url', fromJson: _asString)  String htmlUrl,  GithubCommitInfoDto? commit,  GithubCommitUserDto? author)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubCommitDto() when $default != null:
return $default(_that.sha,_that.htmlUrl,_that.commit,_that.author);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String sha, @JsonKey(name: 'html_url', fromJson: _asString)  String htmlUrl,  GithubCommitInfoDto? commit,  GithubCommitUserDto? author)  $default,) {final _that = this;
switch (_that) {
case _GithubCommitDto():
return $default(_that.sha,_that.htmlUrl,_that.commit,_that.author);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _asString)  String sha, @JsonKey(name: 'html_url', fromJson: _asString)  String htmlUrl,  GithubCommitInfoDto? commit,  GithubCommitUserDto? author)?  $default,) {final _that = this;
switch (_that) {
case _GithubCommitDto() when $default != null:
return $default(_that.sha,_that.htmlUrl,_that.commit,_that.author);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubCommitDto extends GithubCommitDto {
  const _GithubCommitDto({@JsonKey(fromJson: _asString) this.sha = '', @JsonKey(name: 'html_url', fromJson: _asString) this.htmlUrl = '', this.commit, this.author}): super._();
  factory _GithubCommitDto.fromJson(Map<String, dynamic> json) => _$GithubCommitDtoFromJson(json);

@override@JsonKey(fromJson: _asString) final  String sha;
@override@JsonKey(name: 'html_url', fromJson: _asString) final  String htmlUrl;
@override final  GithubCommitInfoDto? commit;
@override final  GithubCommitUserDto? author;

/// Create a copy of GithubCommitDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubCommitDtoCopyWith<_GithubCommitDto> get copyWith => __$GithubCommitDtoCopyWithImpl<_GithubCommitDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubCommitDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubCommitDto&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.commit, commit) || other.commit == commit)&&(identical(other.author, author) || other.author == author));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sha,htmlUrl,commit,author);

@override
String toString() {
  return 'GithubCommitDto(sha: $sha, htmlUrl: $htmlUrl, commit: $commit, author: $author)';
}


}

/// @nodoc
abstract mixin class _$GithubCommitDtoCopyWith<$Res> implements $GithubCommitDtoCopyWith<$Res> {
  factory _$GithubCommitDtoCopyWith(_GithubCommitDto value, $Res Function(_GithubCommitDto) _then) = __$GithubCommitDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _asString) String sha,@JsonKey(name: 'html_url', fromJson: _asString) String htmlUrl, GithubCommitInfoDto? commit, GithubCommitUserDto? author
});


@override $GithubCommitInfoDtoCopyWith<$Res>? get commit;@override $GithubCommitUserDtoCopyWith<$Res>? get author;

}
/// @nodoc
class __$GithubCommitDtoCopyWithImpl<$Res>
    implements _$GithubCommitDtoCopyWith<$Res> {
  __$GithubCommitDtoCopyWithImpl(this._self, this._then);

  final _GithubCommitDto _self;
  final $Res Function(_GithubCommitDto) _then;

/// Create a copy of GithubCommitDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sha = null,Object? htmlUrl = null,Object? commit = freezed,Object? author = freezed,}) {
  return _then(_GithubCommitDto(
sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,commit: freezed == commit ? _self.commit : commit // ignore: cast_nullable_to_non_nullable
as GithubCommitInfoDto?,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as GithubCommitUserDto?,
  ));
}

/// Create a copy of GithubCommitDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubCommitInfoDtoCopyWith<$Res>? get commit {
    if (_self.commit == null) {
    return null;
  }

  return $GithubCommitInfoDtoCopyWith<$Res>(_self.commit!, (value) {
    return _then(_self.copyWith(commit: value));
  });
}/// Create a copy of GithubCommitDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubCommitUserDtoCopyWith<$Res>? get author {
    if (_self.author == null) {
    return null;
  }

  return $GithubCommitUserDtoCopyWith<$Res>(_self.author!, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}


/// @nodoc
mixin _$GithubCommitInfoDto {

@JsonKey(fromJson: _asString) String get message; GithubCommitAuthorDto? get author;
/// Create a copy of GithubCommitInfoDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubCommitInfoDtoCopyWith<GithubCommitInfoDto> get copyWith => _$GithubCommitInfoDtoCopyWithImpl<GithubCommitInfoDto>(this as GithubCommitInfoDto, _$identity);

  /// Serializes this GithubCommitInfoDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubCommitInfoDto&&(identical(other.message, message) || other.message == message)&&(identical(other.author, author) || other.author == author));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,message,author);

@override
String toString() {
  return 'GithubCommitInfoDto(message: $message, author: $author)';
}


}

/// @nodoc
abstract mixin class $GithubCommitInfoDtoCopyWith<$Res>  {
  factory $GithubCommitInfoDtoCopyWith(GithubCommitInfoDto value, $Res Function(GithubCommitInfoDto) _then) = _$GithubCommitInfoDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _asString) String message, GithubCommitAuthorDto? author
});


$GithubCommitAuthorDtoCopyWith<$Res>? get author;

}
/// @nodoc
class _$GithubCommitInfoDtoCopyWithImpl<$Res>
    implements $GithubCommitInfoDtoCopyWith<$Res> {
  _$GithubCommitInfoDtoCopyWithImpl(this._self, this._then);

  final GithubCommitInfoDto _self;
  final $Res Function(GithubCommitInfoDto) _then;

/// Create a copy of GithubCommitInfoDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? message = null,Object? author = freezed,}) {
  return _then(_self.copyWith(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as GithubCommitAuthorDto?,
  ));
}
/// Create a copy of GithubCommitInfoDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubCommitAuthorDtoCopyWith<$Res>? get author {
    if (_self.author == null) {
    return null;
  }

  return $GithubCommitAuthorDtoCopyWith<$Res>(_self.author!, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}


/// Adds pattern-matching-related methods to [GithubCommitInfoDto].
extension GithubCommitInfoDtoPatterns on GithubCommitInfoDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubCommitInfoDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubCommitInfoDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubCommitInfoDto value)  $default,){
final _that = this;
switch (_that) {
case _GithubCommitInfoDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubCommitInfoDto value)?  $default,){
final _that = this;
switch (_that) {
case _GithubCommitInfoDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String message,  GithubCommitAuthorDto? author)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubCommitInfoDto() when $default != null:
return $default(_that.message,_that.author);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String message,  GithubCommitAuthorDto? author)  $default,) {final _that = this;
switch (_that) {
case _GithubCommitInfoDto():
return $default(_that.message,_that.author);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _asString)  String message,  GithubCommitAuthorDto? author)?  $default,) {final _that = this;
switch (_that) {
case _GithubCommitInfoDto() when $default != null:
return $default(_that.message,_that.author);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubCommitInfoDto implements GithubCommitInfoDto {
  const _GithubCommitInfoDto({@JsonKey(fromJson: _asString) this.message = '', this.author});
  factory _GithubCommitInfoDto.fromJson(Map<String, dynamic> json) => _$GithubCommitInfoDtoFromJson(json);

@override@JsonKey(fromJson: _asString) final  String message;
@override final  GithubCommitAuthorDto? author;

/// Create a copy of GithubCommitInfoDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubCommitInfoDtoCopyWith<_GithubCommitInfoDto> get copyWith => __$GithubCommitInfoDtoCopyWithImpl<_GithubCommitInfoDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubCommitInfoDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubCommitInfoDto&&(identical(other.message, message) || other.message == message)&&(identical(other.author, author) || other.author == author));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,message,author);

@override
String toString() {
  return 'GithubCommitInfoDto(message: $message, author: $author)';
}


}

/// @nodoc
abstract mixin class _$GithubCommitInfoDtoCopyWith<$Res> implements $GithubCommitInfoDtoCopyWith<$Res> {
  factory _$GithubCommitInfoDtoCopyWith(_GithubCommitInfoDto value, $Res Function(_GithubCommitInfoDto) _then) = __$GithubCommitInfoDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _asString) String message, GithubCommitAuthorDto? author
});


@override $GithubCommitAuthorDtoCopyWith<$Res>? get author;

}
/// @nodoc
class __$GithubCommitInfoDtoCopyWithImpl<$Res>
    implements _$GithubCommitInfoDtoCopyWith<$Res> {
  __$GithubCommitInfoDtoCopyWithImpl(this._self, this._then);

  final _GithubCommitInfoDto _self;
  final $Res Function(_GithubCommitInfoDto) _then;

/// Create a copy of GithubCommitInfoDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? message = null,Object? author = freezed,}) {
  return _then(_GithubCommitInfoDto(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as GithubCommitAuthorDto?,
  ));
}

/// Create a copy of GithubCommitInfoDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubCommitAuthorDtoCopyWith<$Res>? get author {
    if (_self.author == null) {
    return null;
  }

  return $GithubCommitAuthorDtoCopyWith<$Res>(_self.author!, (value) {
    return _then(_self.copyWith(author: value));
  });
}
}


/// @nodoc
mixin _$GithubCommitAuthorDto {

@JsonKey(fromJson: _asString) String get name;@JsonKey(fromJson: _asString) String get date;
/// Create a copy of GithubCommitAuthorDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubCommitAuthorDtoCopyWith<GithubCommitAuthorDto> get copyWith => _$GithubCommitAuthorDtoCopyWithImpl<GithubCommitAuthorDto>(this as GithubCommitAuthorDto, _$identity);

  /// Serializes this GithubCommitAuthorDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubCommitAuthorDto&&(identical(other.name, name) || other.name == name)&&(identical(other.date, date) || other.date == date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,date);

@override
String toString() {
  return 'GithubCommitAuthorDto(name: $name, date: $date)';
}


}

/// @nodoc
abstract mixin class $GithubCommitAuthorDtoCopyWith<$Res>  {
  factory $GithubCommitAuthorDtoCopyWith(GithubCommitAuthorDto value, $Res Function(GithubCommitAuthorDto) _then) = _$GithubCommitAuthorDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _asString) String name,@JsonKey(fromJson: _asString) String date
});




}
/// @nodoc
class _$GithubCommitAuthorDtoCopyWithImpl<$Res>
    implements $GithubCommitAuthorDtoCopyWith<$Res> {
  _$GithubCommitAuthorDtoCopyWithImpl(this._self, this._then);

  final GithubCommitAuthorDto _self;
  final $Res Function(GithubCommitAuthorDto) _then;

/// Create a copy of GithubCommitAuthorDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? date = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubCommitAuthorDto].
extension GithubCommitAuthorDtoPatterns on GithubCommitAuthorDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubCommitAuthorDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubCommitAuthorDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubCommitAuthorDto value)  $default,){
final _that = this;
switch (_that) {
case _GithubCommitAuthorDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubCommitAuthorDto value)?  $default,){
final _that = this;
switch (_that) {
case _GithubCommitAuthorDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String name, @JsonKey(fromJson: _asString)  String date)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubCommitAuthorDto() when $default != null:
return $default(_that.name,_that.date);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String name, @JsonKey(fromJson: _asString)  String date)  $default,) {final _that = this;
switch (_that) {
case _GithubCommitAuthorDto():
return $default(_that.name,_that.date);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _asString)  String name, @JsonKey(fromJson: _asString)  String date)?  $default,) {final _that = this;
switch (_that) {
case _GithubCommitAuthorDto() when $default != null:
return $default(_that.name,_that.date);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubCommitAuthorDto implements GithubCommitAuthorDto {
  const _GithubCommitAuthorDto({@JsonKey(fromJson: _asString) this.name = '', @JsonKey(fromJson: _asString) this.date = ''});
  factory _GithubCommitAuthorDto.fromJson(Map<String, dynamic> json) => _$GithubCommitAuthorDtoFromJson(json);

@override@JsonKey(fromJson: _asString) final  String name;
@override@JsonKey(fromJson: _asString) final  String date;

/// Create a copy of GithubCommitAuthorDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubCommitAuthorDtoCopyWith<_GithubCommitAuthorDto> get copyWith => __$GithubCommitAuthorDtoCopyWithImpl<_GithubCommitAuthorDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubCommitAuthorDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubCommitAuthorDto&&(identical(other.name, name) || other.name == name)&&(identical(other.date, date) || other.date == date));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,date);

@override
String toString() {
  return 'GithubCommitAuthorDto(name: $name, date: $date)';
}


}

/// @nodoc
abstract mixin class _$GithubCommitAuthorDtoCopyWith<$Res> implements $GithubCommitAuthorDtoCopyWith<$Res> {
  factory _$GithubCommitAuthorDtoCopyWith(_GithubCommitAuthorDto value, $Res Function(_GithubCommitAuthorDto) _then) = __$GithubCommitAuthorDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _asString) String name,@JsonKey(fromJson: _asString) String date
});




}
/// @nodoc
class __$GithubCommitAuthorDtoCopyWithImpl<$Res>
    implements _$GithubCommitAuthorDtoCopyWith<$Res> {
  __$GithubCommitAuthorDtoCopyWithImpl(this._self, this._then);

  final _GithubCommitAuthorDto _self;
  final $Res Function(_GithubCommitAuthorDto) _then;

/// Create a copy of GithubCommitAuthorDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? date = null,}) {
  return _then(_GithubCommitAuthorDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$GithubCommitUserDto {

@JsonKey(fromJson: _asString) String get login;@JsonKey(name: 'avatar_url', fromJson: _asString) String get avatarUrl;
/// Create a copy of GithubCommitUserDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubCommitUserDtoCopyWith<GithubCommitUserDto> get copyWith => _$GithubCommitUserDtoCopyWithImpl<GithubCommitUserDto>(this as GithubCommitUserDto, _$identity);

  /// Serializes this GithubCommitUserDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubCommitUserDto&&(identical(other.login, login) || other.login == login)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,login,avatarUrl);

@override
String toString() {
  return 'GithubCommitUserDto(login: $login, avatarUrl: $avatarUrl)';
}


}

/// @nodoc
abstract mixin class $GithubCommitUserDtoCopyWith<$Res>  {
  factory $GithubCommitUserDtoCopyWith(GithubCommitUserDto value, $Res Function(GithubCommitUserDto) _then) = _$GithubCommitUserDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _asString) String login,@JsonKey(name: 'avatar_url', fromJson: _asString) String avatarUrl
});




}
/// @nodoc
class _$GithubCommitUserDtoCopyWithImpl<$Res>
    implements $GithubCommitUserDtoCopyWith<$Res> {
  _$GithubCommitUserDtoCopyWithImpl(this._self, this._then);

  final GithubCommitUserDto _self;
  final $Res Function(GithubCommitUserDto) _then;

/// Create a copy of GithubCommitUserDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? login = null,Object? avatarUrl = null,}) {
  return _then(_self.copyWith(
login: null == login ? _self.login : login // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: null == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubCommitUserDto].
extension GithubCommitUserDtoPatterns on GithubCommitUserDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubCommitUserDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubCommitUserDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubCommitUserDto value)  $default,){
final _that = this;
switch (_that) {
case _GithubCommitUserDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubCommitUserDto value)?  $default,){
final _that = this;
switch (_that) {
case _GithubCommitUserDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String login, @JsonKey(name: 'avatar_url', fromJson: _asString)  String avatarUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubCommitUserDto() when $default != null:
return $default(_that.login,_that.avatarUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String login, @JsonKey(name: 'avatar_url', fromJson: _asString)  String avatarUrl)  $default,) {final _that = this;
switch (_that) {
case _GithubCommitUserDto():
return $default(_that.login,_that.avatarUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _asString)  String login, @JsonKey(name: 'avatar_url', fromJson: _asString)  String avatarUrl)?  $default,) {final _that = this;
switch (_that) {
case _GithubCommitUserDto() when $default != null:
return $default(_that.login,_that.avatarUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubCommitUserDto implements GithubCommitUserDto {
  const _GithubCommitUserDto({@JsonKey(fromJson: _asString) this.login = '', @JsonKey(name: 'avatar_url', fromJson: _asString) this.avatarUrl = ''});
  factory _GithubCommitUserDto.fromJson(Map<String, dynamic> json) => _$GithubCommitUserDtoFromJson(json);

@override@JsonKey(fromJson: _asString) final  String login;
@override@JsonKey(name: 'avatar_url', fromJson: _asString) final  String avatarUrl;

/// Create a copy of GithubCommitUserDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubCommitUserDtoCopyWith<_GithubCommitUserDto> get copyWith => __$GithubCommitUserDtoCopyWithImpl<_GithubCommitUserDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubCommitUserDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubCommitUserDto&&(identical(other.login, login) || other.login == login)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,login,avatarUrl);

@override
String toString() {
  return 'GithubCommitUserDto(login: $login, avatarUrl: $avatarUrl)';
}


}

/// @nodoc
abstract mixin class _$GithubCommitUserDtoCopyWith<$Res> implements $GithubCommitUserDtoCopyWith<$Res> {
  factory _$GithubCommitUserDtoCopyWith(_GithubCommitUserDto value, $Res Function(_GithubCommitUserDto) _then) = __$GithubCommitUserDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _asString) String login,@JsonKey(name: 'avatar_url', fromJson: _asString) String avatarUrl
});




}
/// @nodoc
class __$GithubCommitUserDtoCopyWithImpl<$Res>
    implements _$GithubCommitUserDtoCopyWith<$Res> {
  __$GithubCommitUserDtoCopyWithImpl(this._self, this._then);

  final _GithubCommitUserDto _self;
  final $Res Function(_GithubCommitUserDto) _then;

/// Create a copy of GithubCommitUserDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? login = null,Object? avatarUrl = null,}) {
  return _then(_GithubCommitUserDto(
login: null == login ? _self.login : login // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: null == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
