// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_branch_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GithubBranchDto {

@JsonKey(fromJson: _asString) String get name;@JsonKey(name: 'protected', fromJson: _asBool) bool get isProtected; GithubBranchCommitDto? get commit;
/// Create a copy of GithubBranchDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubBranchDtoCopyWith<GithubBranchDto> get copyWith => _$GithubBranchDtoCopyWithImpl<GithubBranchDto>(this as GithubBranchDto, _$identity);

  /// Serializes this GithubBranchDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubBranchDto&&(identical(other.name, name) || other.name == name)&&(identical(other.isProtected, isProtected) || other.isProtected == isProtected)&&(identical(other.commit, commit) || other.commit == commit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,isProtected,commit);

@override
String toString() {
  return 'GithubBranchDto(name: $name, isProtected: $isProtected, commit: $commit)';
}


}

/// @nodoc
abstract mixin class $GithubBranchDtoCopyWith<$Res>  {
  factory $GithubBranchDtoCopyWith(GithubBranchDto value, $Res Function(GithubBranchDto) _then) = _$GithubBranchDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _asString) String name,@JsonKey(name: 'protected', fromJson: _asBool) bool isProtected, GithubBranchCommitDto? commit
});


$GithubBranchCommitDtoCopyWith<$Res>? get commit;

}
/// @nodoc
class _$GithubBranchDtoCopyWithImpl<$Res>
    implements $GithubBranchDtoCopyWith<$Res> {
  _$GithubBranchDtoCopyWithImpl(this._self, this._then);

  final GithubBranchDto _self;
  final $Res Function(GithubBranchDto) _then;

/// Create a copy of GithubBranchDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? isProtected = null,Object? commit = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isProtected: null == isProtected ? _self.isProtected : isProtected // ignore: cast_nullable_to_non_nullable
as bool,commit: freezed == commit ? _self.commit : commit // ignore: cast_nullable_to_non_nullable
as GithubBranchCommitDto?,
  ));
}
/// Create a copy of GithubBranchDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubBranchCommitDtoCopyWith<$Res>? get commit {
    if (_self.commit == null) {
    return null;
  }

  return $GithubBranchCommitDtoCopyWith<$Res>(_self.commit!, (value) {
    return _then(_self.copyWith(commit: value));
  });
}
}


/// Adds pattern-matching-related methods to [GithubBranchDto].
extension GithubBranchDtoPatterns on GithubBranchDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubBranchDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubBranchDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubBranchDto value)  $default,){
final _that = this;
switch (_that) {
case _GithubBranchDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubBranchDto value)?  $default,){
final _that = this;
switch (_that) {
case _GithubBranchDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String name, @JsonKey(name: 'protected', fromJson: _asBool)  bool isProtected,  GithubBranchCommitDto? commit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubBranchDto() when $default != null:
return $default(_that.name,_that.isProtected,_that.commit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String name, @JsonKey(name: 'protected', fromJson: _asBool)  bool isProtected,  GithubBranchCommitDto? commit)  $default,) {final _that = this;
switch (_that) {
case _GithubBranchDto():
return $default(_that.name,_that.isProtected,_that.commit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _asString)  String name, @JsonKey(name: 'protected', fromJson: _asBool)  bool isProtected,  GithubBranchCommitDto? commit)?  $default,) {final _that = this;
switch (_that) {
case _GithubBranchDto() when $default != null:
return $default(_that.name,_that.isProtected,_that.commit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubBranchDto extends GithubBranchDto {
  const _GithubBranchDto({@JsonKey(fromJson: _asString) this.name = '', @JsonKey(name: 'protected', fromJson: _asBool) this.isProtected = false, this.commit}): super._();
  factory _GithubBranchDto.fromJson(Map<String, dynamic> json) => _$GithubBranchDtoFromJson(json);

@override@JsonKey(fromJson: _asString) final  String name;
@override@JsonKey(name: 'protected', fromJson: _asBool) final  bool isProtected;
@override final  GithubBranchCommitDto? commit;

/// Create a copy of GithubBranchDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubBranchDtoCopyWith<_GithubBranchDto> get copyWith => __$GithubBranchDtoCopyWithImpl<_GithubBranchDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubBranchDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubBranchDto&&(identical(other.name, name) || other.name == name)&&(identical(other.isProtected, isProtected) || other.isProtected == isProtected)&&(identical(other.commit, commit) || other.commit == commit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,isProtected,commit);

@override
String toString() {
  return 'GithubBranchDto(name: $name, isProtected: $isProtected, commit: $commit)';
}


}

/// @nodoc
abstract mixin class _$GithubBranchDtoCopyWith<$Res> implements $GithubBranchDtoCopyWith<$Res> {
  factory _$GithubBranchDtoCopyWith(_GithubBranchDto value, $Res Function(_GithubBranchDto) _then) = __$GithubBranchDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _asString) String name,@JsonKey(name: 'protected', fromJson: _asBool) bool isProtected, GithubBranchCommitDto? commit
});


@override $GithubBranchCommitDtoCopyWith<$Res>? get commit;

}
/// @nodoc
class __$GithubBranchDtoCopyWithImpl<$Res>
    implements _$GithubBranchDtoCopyWith<$Res> {
  __$GithubBranchDtoCopyWithImpl(this._self, this._then);

  final _GithubBranchDto _self;
  final $Res Function(_GithubBranchDto) _then;

/// Create a copy of GithubBranchDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? isProtected = null,Object? commit = freezed,}) {
  return _then(_GithubBranchDto(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,isProtected: null == isProtected ? _self.isProtected : isProtected // ignore: cast_nullable_to_non_nullable
as bool,commit: freezed == commit ? _self.commit : commit // ignore: cast_nullable_to_non_nullable
as GithubBranchCommitDto?,
  ));
}

/// Create a copy of GithubBranchDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubBranchCommitDtoCopyWith<$Res>? get commit {
    if (_self.commit == null) {
    return null;
  }

  return $GithubBranchCommitDtoCopyWith<$Res>(_self.commit!, (value) {
    return _then(_self.copyWith(commit: value));
  });
}
}


/// @nodoc
mixin _$GithubBranchCommitDto {

@JsonKey(fromJson: _asString) String get sha;
/// Create a copy of GithubBranchCommitDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubBranchCommitDtoCopyWith<GithubBranchCommitDto> get copyWith => _$GithubBranchCommitDtoCopyWithImpl<GithubBranchCommitDto>(this as GithubBranchCommitDto, _$identity);

  /// Serializes this GithubBranchCommitDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubBranchCommitDto&&(identical(other.sha, sha) || other.sha == sha));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sha);

@override
String toString() {
  return 'GithubBranchCommitDto(sha: $sha)';
}


}

/// @nodoc
abstract mixin class $GithubBranchCommitDtoCopyWith<$Res>  {
  factory $GithubBranchCommitDtoCopyWith(GithubBranchCommitDto value, $Res Function(GithubBranchCommitDto) _then) = _$GithubBranchCommitDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _asString) String sha
});




}
/// @nodoc
class _$GithubBranchCommitDtoCopyWithImpl<$Res>
    implements $GithubBranchCommitDtoCopyWith<$Res> {
  _$GithubBranchCommitDtoCopyWithImpl(this._self, this._then);

  final GithubBranchCommitDto _self;
  final $Res Function(GithubBranchCommitDto) _then;

/// Create a copy of GithubBranchCommitDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sha = null,}) {
  return _then(_self.copyWith(
sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubBranchCommitDto].
extension GithubBranchCommitDtoPatterns on GithubBranchCommitDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubBranchCommitDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubBranchCommitDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubBranchCommitDto value)  $default,){
final _that = this;
switch (_that) {
case _GithubBranchCommitDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubBranchCommitDto value)?  $default,){
final _that = this;
switch (_that) {
case _GithubBranchCommitDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String sha)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubBranchCommitDto() when $default != null:
return $default(_that.sha);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String sha)  $default,) {final _that = this;
switch (_that) {
case _GithubBranchCommitDto():
return $default(_that.sha);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _asString)  String sha)?  $default,) {final _that = this;
switch (_that) {
case _GithubBranchCommitDto() when $default != null:
return $default(_that.sha);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubBranchCommitDto implements GithubBranchCommitDto {
  const _GithubBranchCommitDto({@JsonKey(fromJson: _asString) this.sha = ''});
  factory _GithubBranchCommitDto.fromJson(Map<String, dynamic> json) => _$GithubBranchCommitDtoFromJson(json);

@override@JsonKey(fromJson: _asString) final  String sha;

/// Create a copy of GithubBranchCommitDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubBranchCommitDtoCopyWith<_GithubBranchCommitDto> get copyWith => __$GithubBranchCommitDtoCopyWithImpl<_GithubBranchCommitDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubBranchCommitDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubBranchCommitDto&&(identical(other.sha, sha) || other.sha == sha));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sha);

@override
String toString() {
  return 'GithubBranchCommitDto(sha: $sha)';
}


}

/// @nodoc
abstract mixin class _$GithubBranchCommitDtoCopyWith<$Res> implements $GithubBranchCommitDtoCopyWith<$Res> {
  factory _$GithubBranchCommitDtoCopyWith(_GithubBranchCommitDto value, $Res Function(_GithubBranchCommitDto) _then) = __$GithubBranchCommitDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _asString) String sha
});




}
/// @nodoc
class __$GithubBranchCommitDtoCopyWithImpl<$Res>
    implements _$GithubBranchCommitDtoCopyWith<$Res> {
  __$GithubBranchCommitDtoCopyWithImpl(this._self, this._then);

  final _GithubBranchCommitDto _self;
  final $Res Function(_GithubBranchCommitDto) _then;

/// Create a copy of GithubBranchCommitDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sha = null,}) {
  return _then(_GithubBranchCommitDto(
sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
