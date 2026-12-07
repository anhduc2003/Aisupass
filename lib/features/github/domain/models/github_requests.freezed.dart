// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_requests.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GithubContentsRequest {

 String get fullName; String get path; String get branch;
/// Create a copy of GithubContentsRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubContentsRequestCopyWith<GithubContentsRequest> get copyWith => _$GithubContentsRequestCopyWithImpl<GithubContentsRequest>(this as GithubContentsRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubContentsRequest&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.path, path) || other.path == path)&&(identical(other.branch, branch) || other.branch == branch));
}


@override
int get hashCode => Object.hash(runtimeType,fullName,path,branch);

@override
String toString() {
  return 'GithubContentsRequest(fullName: $fullName, path: $path, branch: $branch)';
}


}

/// @nodoc
abstract mixin class $GithubContentsRequestCopyWith<$Res>  {
  factory $GithubContentsRequestCopyWith(GithubContentsRequest value, $Res Function(GithubContentsRequest) _then) = _$GithubContentsRequestCopyWithImpl;
@useResult
$Res call({
 String fullName, String path, String branch
});




}
/// @nodoc
class _$GithubContentsRequestCopyWithImpl<$Res>
    implements $GithubContentsRequestCopyWith<$Res> {
  _$GithubContentsRequestCopyWithImpl(this._self, this._then);

  final GithubContentsRequest _self;
  final $Res Function(GithubContentsRequest) _then;

/// Create a copy of GithubContentsRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullName = null,Object? path = null,Object? branch = null,}) {
  return _then(_self.copyWith(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubContentsRequest].
extension GithubContentsRequestPatterns on GithubContentsRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubContentsRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubContentsRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubContentsRequest value)  $default,){
final _that = this;
switch (_that) {
case _GithubContentsRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubContentsRequest value)?  $default,){
final _that = this;
switch (_that) {
case _GithubContentsRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fullName,  String path,  String branch)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubContentsRequest() when $default != null:
return $default(_that.fullName,_that.path,_that.branch);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fullName,  String path,  String branch)  $default,) {final _that = this;
switch (_that) {
case _GithubContentsRequest():
return $default(_that.fullName,_that.path,_that.branch);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fullName,  String path,  String branch)?  $default,) {final _that = this;
switch (_that) {
case _GithubContentsRequest() when $default != null:
return $default(_that.fullName,_that.path,_that.branch);case _:
  return null;

}
}

}

/// @nodoc


class _GithubContentsRequest implements GithubContentsRequest {
  const _GithubContentsRequest({required this.fullName, this.path = '', required this.branch});
  

@override final  String fullName;
@override@JsonKey() final  String path;
@override final  String branch;

/// Create a copy of GithubContentsRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubContentsRequestCopyWith<_GithubContentsRequest> get copyWith => __$GithubContentsRequestCopyWithImpl<_GithubContentsRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubContentsRequest&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.path, path) || other.path == path)&&(identical(other.branch, branch) || other.branch == branch));
}


@override
int get hashCode => Object.hash(runtimeType,fullName,path,branch);

@override
String toString() {
  return 'GithubContentsRequest(fullName: $fullName, path: $path, branch: $branch)';
}


}

/// @nodoc
abstract mixin class _$GithubContentsRequestCopyWith<$Res> implements $GithubContentsRequestCopyWith<$Res> {
  factory _$GithubContentsRequestCopyWith(_GithubContentsRequest value, $Res Function(_GithubContentsRequest) _then) = __$GithubContentsRequestCopyWithImpl;
@override @useResult
$Res call({
 String fullName, String path, String branch
});




}
/// @nodoc
class __$GithubContentsRequestCopyWithImpl<$Res>
    implements _$GithubContentsRequestCopyWith<$Res> {
  __$GithubContentsRequestCopyWithImpl(this._self, this._then);

  final _GithubContentsRequest _self;
  final $Res Function(_GithubContentsRequest) _then;

/// Create a copy of GithubContentsRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullName = null,Object? path = null,Object? branch = null,}) {
  return _then(_GithubContentsRequest(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$GithubFileRequest {

 String get fullName; String get path; String get branch;
/// Create a copy of GithubFileRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubFileRequestCopyWith<GithubFileRequest> get copyWith => _$GithubFileRequestCopyWithImpl<GithubFileRequest>(this as GithubFileRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubFileRequest&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.path, path) || other.path == path)&&(identical(other.branch, branch) || other.branch == branch));
}


@override
int get hashCode => Object.hash(runtimeType,fullName,path,branch);

@override
String toString() {
  return 'GithubFileRequest(fullName: $fullName, path: $path, branch: $branch)';
}


}

/// @nodoc
abstract mixin class $GithubFileRequestCopyWith<$Res>  {
  factory $GithubFileRequestCopyWith(GithubFileRequest value, $Res Function(GithubFileRequest) _then) = _$GithubFileRequestCopyWithImpl;
@useResult
$Res call({
 String fullName, String path, String branch
});




}
/// @nodoc
class _$GithubFileRequestCopyWithImpl<$Res>
    implements $GithubFileRequestCopyWith<$Res> {
  _$GithubFileRequestCopyWithImpl(this._self, this._then);

  final GithubFileRequest _self;
  final $Res Function(GithubFileRequest) _then;

/// Create a copy of GithubFileRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullName = null,Object? path = null,Object? branch = null,}) {
  return _then(_self.copyWith(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubFileRequest].
extension GithubFileRequestPatterns on GithubFileRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubFileRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubFileRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubFileRequest value)  $default,){
final _that = this;
switch (_that) {
case _GithubFileRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubFileRequest value)?  $default,){
final _that = this;
switch (_that) {
case _GithubFileRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fullName,  String path,  String branch)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubFileRequest() when $default != null:
return $default(_that.fullName,_that.path,_that.branch);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fullName,  String path,  String branch)  $default,) {final _that = this;
switch (_that) {
case _GithubFileRequest():
return $default(_that.fullName,_that.path,_that.branch);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fullName,  String path,  String branch)?  $default,) {final _that = this;
switch (_that) {
case _GithubFileRequest() when $default != null:
return $default(_that.fullName,_that.path,_that.branch);case _:
  return null;

}
}

}

/// @nodoc


class _GithubFileRequest implements GithubFileRequest {
  const _GithubFileRequest({required this.fullName, required this.path, required this.branch});
  

@override final  String fullName;
@override final  String path;
@override final  String branch;

/// Create a copy of GithubFileRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubFileRequestCopyWith<_GithubFileRequest> get copyWith => __$GithubFileRequestCopyWithImpl<_GithubFileRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubFileRequest&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.path, path) || other.path == path)&&(identical(other.branch, branch) || other.branch == branch));
}


@override
int get hashCode => Object.hash(runtimeType,fullName,path,branch);

@override
String toString() {
  return 'GithubFileRequest(fullName: $fullName, path: $path, branch: $branch)';
}


}

/// @nodoc
abstract mixin class _$GithubFileRequestCopyWith<$Res> implements $GithubFileRequestCopyWith<$Res> {
  factory _$GithubFileRequestCopyWith(_GithubFileRequest value, $Res Function(_GithubFileRequest) _then) = __$GithubFileRequestCopyWithImpl;
@override @useResult
$Res call({
 String fullName, String path, String branch
});




}
/// @nodoc
class __$GithubFileRequestCopyWithImpl<$Res>
    implements _$GithubFileRequestCopyWith<$Res> {
  __$GithubFileRequestCopyWithImpl(this._self, this._then);

  final _GithubFileRequest _self;
  final $Res Function(_GithubFileRequest) _then;

/// Create a copy of GithubFileRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullName = null,Object? path = null,Object? branch = null,}) {
  return _then(_GithubFileRequest(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$GithubCommitsRequest {

 String get fullName; String get branch; String get path; int get page;
/// Create a copy of GithubCommitsRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubCommitsRequestCopyWith<GithubCommitsRequest> get copyWith => _$GithubCommitsRequestCopyWithImpl<GithubCommitsRequest>(this as GithubCommitsRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubCommitsRequest&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.path, path) || other.path == path)&&(identical(other.page, page) || other.page == page));
}


@override
int get hashCode => Object.hash(runtimeType,fullName,branch,path,page);

@override
String toString() {
  return 'GithubCommitsRequest(fullName: $fullName, branch: $branch, path: $path, page: $page)';
}


}

/// @nodoc
abstract mixin class $GithubCommitsRequestCopyWith<$Res>  {
  factory $GithubCommitsRequestCopyWith(GithubCommitsRequest value, $Res Function(GithubCommitsRequest) _then) = _$GithubCommitsRequestCopyWithImpl;
@useResult
$Res call({
 String fullName, String branch, String path, int page
});




}
/// @nodoc
class _$GithubCommitsRequestCopyWithImpl<$Res>
    implements $GithubCommitsRequestCopyWith<$Res> {
  _$GithubCommitsRequestCopyWithImpl(this._self, this._then);

  final GithubCommitsRequest _self;
  final $Res Function(GithubCommitsRequest) _then;

/// Create a copy of GithubCommitsRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullName = null,Object? branch = null,Object? path = null,Object? page = null,}) {
  return _then(_self.copyWith(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubCommitsRequest].
extension GithubCommitsRequestPatterns on GithubCommitsRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubCommitsRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubCommitsRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubCommitsRequest value)  $default,){
final _that = this;
switch (_that) {
case _GithubCommitsRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubCommitsRequest value)?  $default,){
final _that = this;
switch (_that) {
case _GithubCommitsRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fullName,  String branch,  String path,  int page)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubCommitsRequest() when $default != null:
return $default(_that.fullName,_that.branch,_that.path,_that.page);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fullName,  String branch,  String path,  int page)  $default,) {final _that = this;
switch (_that) {
case _GithubCommitsRequest():
return $default(_that.fullName,_that.branch,_that.path,_that.page);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fullName,  String branch,  String path,  int page)?  $default,) {final _that = this;
switch (_that) {
case _GithubCommitsRequest() when $default != null:
return $default(_that.fullName,_that.branch,_that.path,_that.page);case _:
  return null;

}
}

}

/// @nodoc


class _GithubCommitsRequest implements GithubCommitsRequest {
  const _GithubCommitsRequest({required this.fullName, required this.branch, this.path = '', this.page = 1});
  

@override final  String fullName;
@override final  String branch;
@override@JsonKey() final  String path;
@override@JsonKey() final  int page;

/// Create a copy of GithubCommitsRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubCommitsRequestCopyWith<_GithubCommitsRequest> get copyWith => __$GithubCommitsRequestCopyWithImpl<_GithubCommitsRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubCommitsRequest&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.path, path) || other.path == path)&&(identical(other.page, page) || other.page == page));
}


@override
int get hashCode => Object.hash(runtimeType,fullName,branch,path,page);

@override
String toString() {
  return 'GithubCommitsRequest(fullName: $fullName, branch: $branch, path: $path, page: $page)';
}


}

/// @nodoc
abstract mixin class _$GithubCommitsRequestCopyWith<$Res> implements $GithubCommitsRequestCopyWith<$Res> {
  factory _$GithubCommitsRequestCopyWith(_GithubCommitsRequest value, $Res Function(_GithubCommitsRequest) _then) = __$GithubCommitsRequestCopyWithImpl;
@override @useResult
$Res call({
 String fullName, String branch, String path, int page
});




}
/// @nodoc
class __$GithubCommitsRequestCopyWithImpl<$Res>
    implements _$GithubCommitsRequestCopyWith<$Res> {
  __$GithubCommitsRequestCopyWithImpl(this._self, this._then);

  final _GithubCommitsRequest _self;
  final $Res Function(_GithubCommitsRequest) _then;

/// Create a copy of GithubCommitsRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullName = null,Object? branch = null,Object? path = null,Object? page = null,}) {
  return _then(_GithubCommitsRequest(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$GithubReadmeRequest {

 String get fullName; String get branch;
/// Create a copy of GithubReadmeRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubReadmeRequestCopyWith<GithubReadmeRequest> get copyWith => _$GithubReadmeRequestCopyWithImpl<GithubReadmeRequest>(this as GithubReadmeRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubReadmeRequest&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.branch, branch) || other.branch == branch));
}


@override
int get hashCode => Object.hash(runtimeType,fullName,branch);

@override
String toString() {
  return 'GithubReadmeRequest(fullName: $fullName, branch: $branch)';
}


}

/// @nodoc
abstract mixin class $GithubReadmeRequestCopyWith<$Res>  {
  factory $GithubReadmeRequestCopyWith(GithubReadmeRequest value, $Res Function(GithubReadmeRequest) _then) = _$GithubReadmeRequestCopyWithImpl;
@useResult
$Res call({
 String fullName, String branch
});




}
/// @nodoc
class _$GithubReadmeRequestCopyWithImpl<$Res>
    implements $GithubReadmeRequestCopyWith<$Res> {
  _$GithubReadmeRequestCopyWithImpl(this._self, this._then);

  final GithubReadmeRequest _self;
  final $Res Function(GithubReadmeRequest) _then;

/// Create a copy of GithubReadmeRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullName = null,Object? branch = null,}) {
  return _then(_self.copyWith(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubReadmeRequest].
extension GithubReadmeRequestPatterns on GithubReadmeRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubReadmeRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubReadmeRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubReadmeRequest value)  $default,){
final _that = this;
switch (_that) {
case _GithubReadmeRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubReadmeRequest value)?  $default,){
final _that = this;
switch (_that) {
case _GithubReadmeRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fullName,  String branch)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubReadmeRequest() when $default != null:
return $default(_that.fullName,_that.branch);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fullName,  String branch)  $default,) {final _that = this;
switch (_that) {
case _GithubReadmeRequest():
return $default(_that.fullName,_that.branch);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fullName,  String branch)?  $default,) {final _that = this;
switch (_that) {
case _GithubReadmeRequest() when $default != null:
return $default(_that.fullName,_that.branch);case _:
  return null;

}
}

}

/// @nodoc


class _GithubReadmeRequest implements GithubReadmeRequest {
  const _GithubReadmeRequest({required this.fullName, required this.branch});
  

@override final  String fullName;
@override final  String branch;

/// Create a copy of GithubReadmeRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubReadmeRequestCopyWith<_GithubReadmeRequest> get copyWith => __$GithubReadmeRequestCopyWithImpl<_GithubReadmeRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubReadmeRequest&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.branch, branch) || other.branch == branch));
}


@override
int get hashCode => Object.hash(runtimeType,fullName,branch);

@override
String toString() {
  return 'GithubReadmeRequest(fullName: $fullName, branch: $branch)';
}


}

/// @nodoc
abstract mixin class _$GithubReadmeRequestCopyWith<$Res> implements $GithubReadmeRequestCopyWith<$Res> {
  factory _$GithubReadmeRequestCopyWith(_GithubReadmeRequest value, $Res Function(_GithubReadmeRequest) _then) = __$GithubReadmeRequestCopyWithImpl;
@override @useResult
$Res call({
 String fullName, String branch
});




}
/// @nodoc
class __$GithubReadmeRequestCopyWithImpl<$Res>
    implements _$GithubReadmeRequestCopyWith<$Res> {
  __$GithubReadmeRequestCopyWithImpl(this._self, this._then);

  final _GithubReadmeRequest _self;
  final $Res Function(_GithubReadmeRequest) _then;

/// Create a copy of GithubReadmeRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullName = null,Object? branch = null,}) {
  return _then(_GithubReadmeRequest(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
