// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_branch.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GithubBranch {

 String get name; String get sha; bool get isProtected;
/// Create a copy of GithubBranch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubBranchCopyWith<GithubBranch> get copyWith => _$GithubBranchCopyWithImpl<GithubBranch>(this as GithubBranch, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubBranch&&(identical(other.name, name) || other.name == name)&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.isProtected, isProtected) || other.isProtected == isProtected));
}


@override
int get hashCode => Object.hash(runtimeType,name,sha,isProtected);

@override
String toString() {
  return 'GithubBranch(name: $name, sha: $sha, isProtected: $isProtected)';
}


}

/// @nodoc
abstract mixin class $GithubBranchCopyWith<$Res>  {
  factory $GithubBranchCopyWith(GithubBranch value, $Res Function(GithubBranch) _then) = _$GithubBranchCopyWithImpl;
@useResult
$Res call({
 String name, String sha, bool isProtected
});




}
/// @nodoc
class _$GithubBranchCopyWithImpl<$Res>
    implements $GithubBranchCopyWith<$Res> {
  _$GithubBranchCopyWithImpl(this._self, this._then);

  final GithubBranch _self;
  final $Res Function(GithubBranch) _then;

/// Create a copy of GithubBranch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? sha = null,Object? isProtected = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,isProtected: null == isProtected ? _self.isProtected : isProtected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubBranch].
extension GithubBranchPatterns on GithubBranch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubBranch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubBranch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubBranch value)  $default,){
final _that = this;
switch (_that) {
case _GithubBranch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubBranch value)?  $default,){
final _that = this;
switch (_that) {
case _GithubBranch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String sha,  bool isProtected)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubBranch() when $default != null:
return $default(_that.name,_that.sha,_that.isProtected);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String sha,  bool isProtected)  $default,) {final _that = this;
switch (_that) {
case _GithubBranch():
return $default(_that.name,_that.sha,_that.isProtected);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String sha,  bool isProtected)?  $default,) {final _that = this;
switch (_that) {
case _GithubBranch() when $default != null:
return $default(_that.name,_that.sha,_that.isProtected);case _:
  return null;

}
}

}

/// @nodoc


class _GithubBranch implements GithubBranch {
  const _GithubBranch({required this.name, this.sha = '', this.isProtected = false});
  

@override final  String name;
@override@JsonKey() final  String sha;
@override@JsonKey() final  bool isProtected;

/// Create a copy of GithubBranch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubBranchCopyWith<_GithubBranch> get copyWith => __$GithubBranchCopyWithImpl<_GithubBranch>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubBranch&&(identical(other.name, name) || other.name == name)&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.isProtected, isProtected) || other.isProtected == isProtected));
}


@override
int get hashCode => Object.hash(runtimeType,name,sha,isProtected);

@override
String toString() {
  return 'GithubBranch(name: $name, sha: $sha, isProtected: $isProtected)';
}


}

/// @nodoc
abstract mixin class _$GithubBranchCopyWith<$Res> implements $GithubBranchCopyWith<$Res> {
  factory _$GithubBranchCopyWith(_GithubBranch value, $Res Function(_GithubBranch) _then) = __$GithubBranchCopyWithImpl;
@override @useResult
$Res call({
 String name, String sha, bool isProtected
});




}
/// @nodoc
class __$GithubBranchCopyWithImpl<$Res>
    implements _$GithubBranchCopyWith<$Res> {
  __$GithubBranchCopyWithImpl(this._self, this._then);

  final _GithubBranch _self;
  final $Res Function(_GithubBranch) _then;

/// Create a copy of GithubBranch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? sha = null,Object? isProtected = null,}) {
  return _then(_GithubBranch(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,isProtected: null == isProtected ? _self.isProtected : isProtected // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
