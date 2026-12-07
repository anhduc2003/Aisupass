// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_repo_query.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GithubRepoQuery {

 GithubVisibility get visibility; GithubRepoSort get sort; String get search;
/// Create a copy of GithubRepoQuery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubRepoQueryCopyWith<GithubRepoQuery> get copyWith => _$GithubRepoQueryCopyWithImpl<GithubRepoQuery>(this as GithubRepoQuery, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubRepoQuery&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.search, search) || other.search == search));
}


@override
int get hashCode => Object.hash(runtimeType,visibility,sort,search);

@override
String toString() {
  return 'GithubRepoQuery(visibility: $visibility, sort: $sort, search: $search)';
}


}

/// @nodoc
abstract mixin class $GithubRepoQueryCopyWith<$Res>  {
  factory $GithubRepoQueryCopyWith(GithubRepoQuery value, $Res Function(GithubRepoQuery) _then) = _$GithubRepoQueryCopyWithImpl;
@useResult
$Res call({
 GithubVisibility visibility, GithubRepoSort sort, String search
});




}
/// @nodoc
class _$GithubRepoQueryCopyWithImpl<$Res>
    implements $GithubRepoQueryCopyWith<$Res> {
  _$GithubRepoQueryCopyWithImpl(this._self, this._then);

  final GithubRepoQuery _self;
  final $Res Function(GithubRepoQuery) _then;

/// Create a copy of GithubRepoQuery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? visibility = null,Object? sort = null,Object? search = null,}) {
  return _then(_self.copyWith(
visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as GithubVisibility,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as GithubRepoSort,search: null == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubRepoQuery].
extension GithubRepoQueryPatterns on GithubRepoQuery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubRepoQuery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubRepoQuery() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubRepoQuery value)  $default,){
final _that = this;
switch (_that) {
case _GithubRepoQuery():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubRepoQuery value)?  $default,){
final _that = this;
switch (_that) {
case _GithubRepoQuery() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GithubVisibility visibility,  GithubRepoSort sort,  String search)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubRepoQuery() when $default != null:
return $default(_that.visibility,_that.sort,_that.search);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GithubVisibility visibility,  GithubRepoSort sort,  String search)  $default,) {final _that = this;
switch (_that) {
case _GithubRepoQuery():
return $default(_that.visibility,_that.sort,_that.search);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GithubVisibility visibility,  GithubRepoSort sort,  String search)?  $default,) {final _that = this;
switch (_that) {
case _GithubRepoQuery() when $default != null:
return $default(_that.visibility,_that.sort,_that.search);case _:
  return null;

}
}

}

/// @nodoc


class _GithubRepoQuery extends GithubRepoQuery {
  const _GithubRepoQuery({this.visibility = GithubVisibility.all, this.sort = GithubRepoSort.updated, this.search = ''}): super._();
  

@override@JsonKey() final  GithubVisibility visibility;
@override@JsonKey() final  GithubRepoSort sort;
@override@JsonKey() final  String search;

/// Create a copy of GithubRepoQuery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubRepoQueryCopyWith<_GithubRepoQuery> get copyWith => __$GithubRepoQueryCopyWithImpl<_GithubRepoQuery>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubRepoQuery&&(identical(other.visibility, visibility) || other.visibility == visibility)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.search, search) || other.search == search));
}


@override
int get hashCode => Object.hash(runtimeType,visibility,sort,search);

@override
String toString() {
  return 'GithubRepoQuery(visibility: $visibility, sort: $sort, search: $search)';
}


}

/// @nodoc
abstract mixin class _$GithubRepoQueryCopyWith<$Res> implements $GithubRepoQueryCopyWith<$Res> {
  factory _$GithubRepoQueryCopyWith(_GithubRepoQuery value, $Res Function(_GithubRepoQuery) _then) = __$GithubRepoQueryCopyWithImpl;
@override @useResult
$Res call({
 GithubVisibility visibility, GithubRepoSort sort, String search
});




}
/// @nodoc
class __$GithubRepoQueryCopyWithImpl<$Res>
    implements _$GithubRepoQueryCopyWith<$Res> {
  __$GithubRepoQueryCopyWithImpl(this._self, this._then);

  final _GithubRepoQuery _self;
  final $Res Function(_GithubRepoQuery) _then;

/// Create a copy of GithubRepoQuery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? visibility = null,Object? sort = null,Object? search = null,}) {
  return _then(_GithubRepoQuery(
visibility: null == visibility ? _self.visibility : visibility // ignore: cast_nullable_to_non_nullable
as GithubVisibility,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as GithubRepoSort,search: null == search ? _self.search : search // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
