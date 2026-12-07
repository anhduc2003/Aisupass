// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_repo_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GithubRepoPage {

 List<GithubRepo> get items; int get page; bool get hasMore;
/// Create a copy of GithubRepoPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubRepoPageCopyWith<GithubRepoPage> get copyWith => _$GithubRepoPageCopyWithImpl<GithubRepoPage>(this as GithubRepoPage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubRepoPage&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),page,hasMore);

@override
String toString() {
  return 'GithubRepoPage(items: $items, page: $page, hasMore: $hasMore)';
}


}

/// @nodoc
abstract mixin class $GithubRepoPageCopyWith<$Res>  {
  factory $GithubRepoPageCopyWith(GithubRepoPage value, $Res Function(GithubRepoPage) _then) = _$GithubRepoPageCopyWithImpl;
@useResult
$Res call({
 List<GithubRepo> items, int page, bool hasMore
});




}
/// @nodoc
class _$GithubRepoPageCopyWithImpl<$Res>
    implements $GithubRepoPageCopyWith<$Res> {
  _$GithubRepoPageCopyWithImpl(this._self, this._then);

  final GithubRepoPage _self;
  final $Res Function(GithubRepoPage) _then;

/// Create a copy of GithubRepoPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? hasMore = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<GithubRepo>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubRepoPage].
extension GithubRepoPagePatterns on GithubRepoPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubRepoPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubRepoPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubRepoPage value)  $default,){
final _that = this;
switch (_that) {
case _GithubRepoPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubRepoPage value)?  $default,){
final _that = this;
switch (_that) {
case _GithubRepoPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<GithubRepo> items,  int page,  bool hasMore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubRepoPage() when $default != null:
return $default(_that.items,_that.page,_that.hasMore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<GithubRepo> items,  int page,  bool hasMore)  $default,) {final _that = this;
switch (_that) {
case _GithubRepoPage():
return $default(_that.items,_that.page,_that.hasMore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<GithubRepo> items,  int page,  bool hasMore)?  $default,) {final _that = this;
switch (_that) {
case _GithubRepoPage() when $default != null:
return $default(_that.items,_that.page,_that.hasMore);case _:
  return null;

}
}

}

/// @nodoc


class _GithubRepoPage extends GithubRepoPage {
  const _GithubRepoPage({this.items = const <GithubRepo>[], this.page = 1, this.hasMore = false}): super._();
  

@override@JsonKey() final  List<GithubRepo> items;
@override@JsonKey() final  int page;
@override@JsonKey() final  bool hasMore;

/// Create a copy of GithubRepoPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubRepoPageCopyWith<_GithubRepoPage> get copyWith => __$GithubRepoPageCopyWithImpl<_GithubRepoPage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubRepoPage&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),page,hasMore);

@override
String toString() {
  return 'GithubRepoPage(items: $items, page: $page, hasMore: $hasMore)';
}


}

/// @nodoc
abstract mixin class _$GithubRepoPageCopyWith<$Res> implements $GithubRepoPageCopyWith<$Res> {
  factory _$GithubRepoPageCopyWith(_GithubRepoPage value, $Res Function(_GithubRepoPage) _then) = __$GithubRepoPageCopyWithImpl;
@override @useResult
$Res call({
 List<GithubRepo> items, int page, bool hasMore
});




}
/// @nodoc
class __$GithubRepoPageCopyWithImpl<$Res>
    implements _$GithubRepoPageCopyWith<$Res> {
  __$GithubRepoPageCopyWithImpl(this._self, this._then);

  final _GithubRepoPage _self;
  final $Res Function(_GithubRepoPage) _then;

/// Create a copy of GithubRepoPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? hasMore = null,}) {
  return _then(_GithubRepoPage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<GithubRepo>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
