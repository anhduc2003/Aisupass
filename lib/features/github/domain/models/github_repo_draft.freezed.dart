// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_repo_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GithubRepoDraft {

 String get name; String get description; bool get isPrivate; bool get autoInit;
/// Create a copy of GithubRepoDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubRepoDraftCopyWith<GithubRepoDraft> get copyWith => _$GithubRepoDraftCopyWithImpl<GithubRepoDraft>(this as GithubRepoDraft, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubRepoDraft&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.isPrivate, isPrivate) || other.isPrivate == isPrivate)&&(identical(other.autoInit, autoInit) || other.autoInit == autoInit));
}


@override
int get hashCode => Object.hash(runtimeType,name,description,isPrivate,autoInit);

@override
String toString() {
  return 'GithubRepoDraft(name: $name, description: $description, isPrivate: $isPrivate, autoInit: $autoInit)';
}


}

/// @nodoc
abstract mixin class $GithubRepoDraftCopyWith<$Res>  {
  factory $GithubRepoDraftCopyWith(GithubRepoDraft value, $Res Function(GithubRepoDraft) _then) = _$GithubRepoDraftCopyWithImpl;
@useResult
$Res call({
 String name, String description, bool isPrivate, bool autoInit
});




}
/// @nodoc
class _$GithubRepoDraftCopyWithImpl<$Res>
    implements $GithubRepoDraftCopyWith<$Res> {
  _$GithubRepoDraftCopyWithImpl(this._self, this._then);

  final GithubRepoDraft _self;
  final $Res Function(GithubRepoDraft) _then;

/// Create a copy of GithubRepoDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? description = null,Object? isPrivate = null,Object? autoInit = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,isPrivate: null == isPrivate ? _self.isPrivate : isPrivate // ignore: cast_nullable_to_non_nullable
as bool,autoInit: null == autoInit ? _self.autoInit : autoInit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubRepoDraft].
extension GithubRepoDraftPatterns on GithubRepoDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubRepoDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubRepoDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubRepoDraft value)  $default,){
final _that = this;
switch (_that) {
case _GithubRepoDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubRepoDraft value)?  $default,){
final _that = this;
switch (_that) {
case _GithubRepoDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String description,  bool isPrivate,  bool autoInit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubRepoDraft() when $default != null:
return $default(_that.name,_that.description,_that.isPrivate,_that.autoInit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String description,  bool isPrivate,  bool autoInit)  $default,) {final _that = this;
switch (_that) {
case _GithubRepoDraft():
return $default(_that.name,_that.description,_that.isPrivate,_that.autoInit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String description,  bool isPrivate,  bool autoInit)?  $default,) {final _that = this;
switch (_that) {
case _GithubRepoDraft() when $default != null:
return $default(_that.name,_that.description,_that.isPrivate,_that.autoInit);case _:
  return null;

}
}

}

/// @nodoc


class _GithubRepoDraft implements GithubRepoDraft {
  const _GithubRepoDraft({required this.name, this.description = '', this.isPrivate = false, this.autoInit = true});
  

@override final  String name;
@override@JsonKey() final  String description;
@override@JsonKey() final  bool isPrivate;
@override@JsonKey() final  bool autoInit;

/// Create a copy of GithubRepoDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubRepoDraftCopyWith<_GithubRepoDraft> get copyWith => __$GithubRepoDraftCopyWithImpl<_GithubRepoDraft>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubRepoDraft&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.isPrivate, isPrivate) || other.isPrivate == isPrivate)&&(identical(other.autoInit, autoInit) || other.autoInit == autoInit));
}


@override
int get hashCode => Object.hash(runtimeType,name,description,isPrivate,autoInit);

@override
String toString() {
  return 'GithubRepoDraft(name: $name, description: $description, isPrivate: $isPrivate, autoInit: $autoInit)';
}


}

/// @nodoc
abstract mixin class _$GithubRepoDraftCopyWith<$Res> implements $GithubRepoDraftCopyWith<$Res> {
  factory _$GithubRepoDraftCopyWith(_GithubRepoDraft value, $Res Function(_GithubRepoDraft) _then) = __$GithubRepoDraftCopyWithImpl;
@override @useResult
$Res call({
 String name, String description, bool isPrivate, bool autoInit
});




}
/// @nodoc
class __$GithubRepoDraftCopyWithImpl<$Res>
    implements _$GithubRepoDraftCopyWith<$Res> {
  __$GithubRepoDraftCopyWithImpl(this._self, this._then);

  final _GithubRepoDraft _self;
  final $Res Function(_GithubRepoDraft) _then;

/// Create a copy of GithubRepoDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? description = null,Object? isPrivate = null,Object? autoInit = null,}) {
  return _then(_GithubRepoDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,isPrivate: null == isPrivate ? _self.isPrivate : isPrivate // ignore: cast_nullable_to_non_nullable
as bool,autoInit: null == autoInit ? _self.autoInit : autoInit // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$GithubRepoUpdate {

 String get description; String get homepage; bool get isPrivate; bool get archived;
/// Create a copy of GithubRepoUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubRepoUpdateCopyWith<GithubRepoUpdate> get copyWith => _$GithubRepoUpdateCopyWithImpl<GithubRepoUpdate>(this as GithubRepoUpdate, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubRepoUpdate&&(identical(other.description, description) || other.description == description)&&(identical(other.homepage, homepage) || other.homepage == homepage)&&(identical(other.isPrivate, isPrivate) || other.isPrivate == isPrivate)&&(identical(other.archived, archived) || other.archived == archived));
}


@override
int get hashCode => Object.hash(runtimeType,description,homepage,isPrivate,archived);

@override
String toString() {
  return 'GithubRepoUpdate(description: $description, homepage: $homepage, isPrivate: $isPrivate, archived: $archived)';
}


}

/// @nodoc
abstract mixin class $GithubRepoUpdateCopyWith<$Res>  {
  factory $GithubRepoUpdateCopyWith(GithubRepoUpdate value, $Res Function(GithubRepoUpdate) _then) = _$GithubRepoUpdateCopyWithImpl;
@useResult
$Res call({
 String description, String homepage, bool isPrivate, bool archived
});




}
/// @nodoc
class _$GithubRepoUpdateCopyWithImpl<$Res>
    implements $GithubRepoUpdateCopyWith<$Res> {
  _$GithubRepoUpdateCopyWithImpl(this._self, this._then);

  final GithubRepoUpdate _self;
  final $Res Function(GithubRepoUpdate) _then;

/// Create a copy of GithubRepoUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? description = null,Object? homepage = null,Object? isPrivate = null,Object? archived = null,}) {
  return _then(_self.copyWith(
description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,homepage: null == homepage ? _self.homepage : homepage // ignore: cast_nullable_to_non_nullable
as String,isPrivate: null == isPrivate ? _self.isPrivate : isPrivate // ignore: cast_nullable_to_non_nullable
as bool,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubRepoUpdate].
extension GithubRepoUpdatePatterns on GithubRepoUpdate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubRepoUpdate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubRepoUpdate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubRepoUpdate value)  $default,){
final _that = this;
switch (_that) {
case _GithubRepoUpdate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubRepoUpdate value)?  $default,){
final _that = this;
switch (_that) {
case _GithubRepoUpdate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String description,  String homepage,  bool isPrivate,  bool archived)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubRepoUpdate() when $default != null:
return $default(_that.description,_that.homepage,_that.isPrivate,_that.archived);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String description,  String homepage,  bool isPrivate,  bool archived)  $default,) {final _that = this;
switch (_that) {
case _GithubRepoUpdate():
return $default(_that.description,_that.homepage,_that.isPrivate,_that.archived);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String description,  String homepage,  bool isPrivate,  bool archived)?  $default,) {final _that = this;
switch (_that) {
case _GithubRepoUpdate() when $default != null:
return $default(_that.description,_that.homepage,_that.isPrivate,_that.archived);case _:
  return null;

}
}

}

/// @nodoc


class _GithubRepoUpdate implements GithubRepoUpdate {
  const _GithubRepoUpdate({this.description = '', this.homepage = '', required this.isPrivate, this.archived = false});
  

@override@JsonKey() final  String description;
@override@JsonKey() final  String homepage;
@override final  bool isPrivate;
@override@JsonKey() final  bool archived;

/// Create a copy of GithubRepoUpdate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubRepoUpdateCopyWith<_GithubRepoUpdate> get copyWith => __$GithubRepoUpdateCopyWithImpl<_GithubRepoUpdate>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubRepoUpdate&&(identical(other.description, description) || other.description == description)&&(identical(other.homepage, homepage) || other.homepage == homepage)&&(identical(other.isPrivate, isPrivate) || other.isPrivate == isPrivate)&&(identical(other.archived, archived) || other.archived == archived));
}


@override
int get hashCode => Object.hash(runtimeType,description,homepage,isPrivate,archived);

@override
String toString() {
  return 'GithubRepoUpdate(description: $description, homepage: $homepage, isPrivate: $isPrivate, archived: $archived)';
}


}

/// @nodoc
abstract mixin class _$GithubRepoUpdateCopyWith<$Res> implements $GithubRepoUpdateCopyWith<$Res> {
  factory _$GithubRepoUpdateCopyWith(_GithubRepoUpdate value, $Res Function(_GithubRepoUpdate) _then) = __$GithubRepoUpdateCopyWithImpl;
@override @useResult
$Res call({
 String description, String homepage, bool isPrivate, bool archived
});




}
/// @nodoc
class __$GithubRepoUpdateCopyWithImpl<$Res>
    implements _$GithubRepoUpdateCopyWith<$Res> {
  __$GithubRepoUpdateCopyWithImpl(this._self, this._then);

  final _GithubRepoUpdate _self;
  final $Res Function(_GithubRepoUpdate) _then;

/// Create a copy of GithubRepoUpdate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? description = null,Object? homepage = null,Object? isPrivate = null,Object? archived = null,}) {
  return _then(_GithubRepoUpdate(
description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,homepage: null == homepage ? _self.homepage : homepage // ignore: cast_nullable_to_non_nullable
as String,isPrivate: null == isPrivate ? _self.isPrivate : isPrivate // ignore: cast_nullable_to_non_nullable
as bool,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
