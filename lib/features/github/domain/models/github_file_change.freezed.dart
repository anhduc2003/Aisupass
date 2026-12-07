// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_file_change.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GithubFileChange {

 String get fullName; String get path; String get branch; String get content; String get message; String? get sha;
/// Create a copy of GithubFileChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubFileChangeCopyWith<GithubFileChange> get copyWith => _$GithubFileChangeCopyWithImpl<GithubFileChange>(this as GithubFileChange, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubFileChange&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.path, path) || other.path == path)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.content, content) || other.content == content)&&(identical(other.message, message) || other.message == message)&&(identical(other.sha, sha) || other.sha == sha));
}


@override
int get hashCode => Object.hash(runtimeType,fullName,path,branch,content,message,sha);

@override
String toString() {
  return 'GithubFileChange(fullName: $fullName, path: $path, branch: $branch, content: $content, message: $message, sha: $sha)';
}


}

/// @nodoc
abstract mixin class $GithubFileChangeCopyWith<$Res>  {
  factory $GithubFileChangeCopyWith(GithubFileChange value, $Res Function(GithubFileChange) _then) = _$GithubFileChangeCopyWithImpl;
@useResult
$Res call({
 String fullName, String path, String branch, String content, String message, String? sha
});




}
/// @nodoc
class _$GithubFileChangeCopyWithImpl<$Res>
    implements $GithubFileChangeCopyWith<$Res> {
  _$GithubFileChangeCopyWithImpl(this._self, this._then);

  final GithubFileChange _self;
  final $Res Function(GithubFileChange) _then;

/// Create a copy of GithubFileChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullName = null,Object? path = null,Object? branch = null,Object? content = null,Object? message = null,Object? sha = freezed,}) {
  return _then(_self.copyWith(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,sha: freezed == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubFileChange].
extension GithubFileChangePatterns on GithubFileChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubFileChange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubFileChange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubFileChange value)  $default,){
final _that = this;
switch (_that) {
case _GithubFileChange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubFileChange value)?  $default,){
final _that = this;
switch (_that) {
case _GithubFileChange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fullName,  String path,  String branch,  String content,  String message,  String? sha)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubFileChange() when $default != null:
return $default(_that.fullName,_that.path,_that.branch,_that.content,_that.message,_that.sha);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fullName,  String path,  String branch,  String content,  String message,  String? sha)  $default,) {final _that = this;
switch (_that) {
case _GithubFileChange():
return $default(_that.fullName,_that.path,_that.branch,_that.content,_that.message,_that.sha);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fullName,  String path,  String branch,  String content,  String message,  String? sha)?  $default,) {final _that = this;
switch (_that) {
case _GithubFileChange() when $default != null:
return $default(_that.fullName,_that.path,_that.branch,_that.content,_that.message,_that.sha);case _:
  return null;

}
}

}

/// @nodoc


class _GithubFileChange implements GithubFileChange {
  const _GithubFileChange({required this.fullName, required this.path, required this.branch, required this.content, required this.message, this.sha});
  

@override final  String fullName;
@override final  String path;
@override final  String branch;
@override final  String content;
@override final  String message;
@override final  String? sha;

/// Create a copy of GithubFileChange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubFileChangeCopyWith<_GithubFileChange> get copyWith => __$GithubFileChangeCopyWithImpl<_GithubFileChange>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubFileChange&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.path, path) || other.path == path)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.content, content) || other.content == content)&&(identical(other.message, message) || other.message == message)&&(identical(other.sha, sha) || other.sha == sha));
}


@override
int get hashCode => Object.hash(runtimeType,fullName,path,branch,content,message,sha);

@override
String toString() {
  return 'GithubFileChange(fullName: $fullName, path: $path, branch: $branch, content: $content, message: $message, sha: $sha)';
}


}

/// @nodoc
abstract mixin class _$GithubFileChangeCopyWith<$Res> implements $GithubFileChangeCopyWith<$Res> {
  factory _$GithubFileChangeCopyWith(_GithubFileChange value, $Res Function(_GithubFileChange) _then) = __$GithubFileChangeCopyWithImpl;
@override @useResult
$Res call({
 String fullName, String path, String branch, String content, String message, String? sha
});




}
/// @nodoc
class __$GithubFileChangeCopyWithImpl<$Res>
    implements _$GithubFileChangeCopyWith<$Res> {
  __$GithubFileChangeCopyWithImpl(this._self, this._then);

  final _GithubFileChange _self;
  final $Res Function(_GithubFileChange) _then;

/// Create a copy of GithubFileChange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullName = null,Object? path = null,Object? branch = null,Object? content = null,Object? message = null,Object? sha = freezed,}) {
  return _then(_GithubFileChange(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,sha: freezed == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$GithubFileDeletion {

 String get fullName; String get path; String get branch; String get sha; String get message;
/// Create a copy of GithubFileDeletion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubFileDeletionCopyWith<GithubFileDeletion> get copyWith => _$GithubFileDeletionCopyWithImpl<GithubFileDeletion>(this as GithubFileDeletion, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubFileDeletion&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.path, path) || other.path == path)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,fullName,path,branch,sha,message);

@override
String toString() {
  return 'GithubFileDeletion(fullName: $fullName, path: $path, branch: $branch, sha: $sha, message: $message)';
}


}

/// @nodoc
abstract mixin class $GithubFileDeletionCopyWith<$Res>  {
  factory $GithubFileDeletionCopyWith(GithubFileDeletion value, $Res Function(GithubFileDeletion) _then) = _$GithubFileDeletionCopyWithImpl;
@useResult
$Res call({
 String fullName, String path, String branch, String sha, String message
});




}
/// @nodoc
class _$GithubFileDeletionCopyWithImpl<$Res>
    implements $GithubFileDeletionCopyWith<$Res> {
  _$GithubFileDeletionCopyWithImpl(this._self, this._then);

  final GithubFileDeletion _self;
  final $Res Function(GithubFileDeletion) _then;

/// Create a copy of GithubFileDeletion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fullName = null,Object? path = null,Object? branch = null,Object? sha = null,Object? message = null,}) {
  return _then(_self.copyWith(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubFileDeletion].
extension GithubFileDeletionPatterns on GithubFileDeletion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubFileDeletion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubFileDeletion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubFileDeletion value)  $default,){
final _that = this;
switch (_that) {
case _GithubFileDeletion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubFileDeletion value)?  $default,){
final _that = this;
switch (_that) {
case _GithubFileDeletion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String fullName,  String path,  String branch,  String sha,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubFileDeletion() when $default != null:
return $default(_that.fullName,_that.path,_that.branch,_that.sha,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String fullName,  String path,  String branch,  String sha,  String message)  $default,) {final _that = this;
switch (_that) {
case _GithubFileDeletion():
return $default(_that.fullName,_that.path,_that.branch,_that.sha,_that.message);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String fullName,  String path,  String branch,  String sha,  String message)?  $default,) {final _that = this;
switch (_that) {
case _GithubFileDeletion() when $default != null:
return $default(_that.fullName,_that.path,_that.branch,_that.sha,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _GithubFileDeletion implements GithubFileDeletion {
  const _GithubFileDeletion({required this.fullName, required this.path, required this.branch, required this.sha, required this.message});
  

@override final  String fullName;
@override final  String path;
@override final  String branch;
@override final  String sha;
@override final  String message;

/// Create a copy of GithubFileDeletion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubFileDeletionCopyWith<_GithubFileDeletion> get copyWith => __$GithubFileDeletionCopyWithImpl<_GithubFileDeletion>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubFileDeletion&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.path, path) || other.path == path)&&(identical(other.branch, branch) || other.branch == branch)&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,fullName,path,branch,sha,message);

@override
String toString() {
  return 'GithubFileDeletion(fullName: $fullName, path: $path, branch: $branch, sha: $sha, message: $message)';
}


}

/// @nodoc
abstract mixin class _$GithubFileDeletionCopyWith<$Res> implements $GithubFileDeletionCopyWith<$Res> {
  factory _$GithubFileDeletionCopyWith(_GithubFileDeletion value, $Res Function(_GithubFileDeletion) _then) = __$GithubFileDeletionCopyWithImpl;
@override @useResult
$Res call({
 String fullName, String path, String branch, String sha, String message
});




}
/// @nodoc
class __$GithubFileDeletionCopyWithImpl<$Res>
    implements _$GithubFileDeletionCopyWith<$Res> {
  __$GithubFileDeletionCopyWithImpl(this._self, this._then);

  final _GithubFileDeletion _self;
  final $Res Function(_GithubFileDeletion) _then;

/// Create a copy of GithubFileDeletion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fullName = null,Object? path = null,Object? branch = null,Object? sha = null,Object? message = null,}) {
  return _then(_GithubFileDeletion(
fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$GithubFileCommit {

 String get sha; String get htmlUrl; String get message;
/// Create a copy of GithubFileCommit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubFileCommitCopyWith<GithubFileCommit> get copyWith => _$GithubFileCommitCopyWithImpl<GithubFileCommit>(this as GithubFileCommit, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubFileCommit&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,sha,htmlUrl,message);

@override
String toString() {
  return 'GithubFileCommit(sha: $sha, htmlUrl: $htmlUrl, message: $message)';
}


}

/// @nodoc
abstract mixin class $GithubFileCommitCopyWith<$Res>  {
  factory $GithubFileCommitCopyWith(GithubFileCommit value, $Res Function(GithubFileCommit) _then) = _$GithubFileCommitCopyWithImpl;
@useResult
$Res call({
 String sha, String htmlUrl, String message
});




}
/// @nodoc
class _$GithubFileCommitCopyWithImpl<$Res>
    implements $GithubFileCommitCopyWith<$Res> {
  _$GithubFileCommitCopyWithImpl(this._self, this._then);

  final GithubFileCommit _self;
  final $Res Function(GithubFileCommit) _then;

/// Create a copy of GithubFileCommit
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


/// Adds pattern-matching-related methods to [GithubFileCommit].
extension GithubFileCommitPatterns on GithubFileCommit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubFileCommit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubFileCommit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubFileCommit value)  $default,){
final _that = this;
switch (_that) {
case _GithubFileCommit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubFileCommit value)?  $default,){
final _that = this;
switch (_that) {
case _GithubFileCommit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sha,  String htmlUrl,  String message)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubFileCommit() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sha,  String htmlUrl,  String message)  $default,) {final _that = this;
switch (_that) {
case _GithubFileCommit():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sha,  String htmlUrl,  String message)?  $default,) {final _that = this;
switch (_that) {
case _GithubFileCommit() when $default != null:
return $default(_that.sha,_that.htmlUrl,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class _GithubFileCommit extends GithubFileCommit {
  const _GithubFileCommit({required this.sha, this.htmlUrl = '', this.message = ''}): super._();
  

@override final  String sha;
@override@JsonKey() final  String htmlUrl;
@override@JsonKey() final  String message;

/// Create a copy of GithubFileCommit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubFileCommitCopyWith<_GithubFileCommit> get copyWith => __$GithubFileCommitCopyWithImpl<_GithubFileCommit>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubFileCommit&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,sha,htmlUrl,message);

@override
String toString() {
  return 'GithubFileCommit(sha: $sha, htmlUrl: $htmlUrl, message: $message)';
}


}

/// @nodoc
abstract mixin class _$GithubFileCommitCopyWith<$Res> implements $GithubFileCommitCopyWith<$Res> {
  factory _$GithubFileCommitCopyWith(_GithubFileCommit value, $Res Function(_GithubFileCommit) _then) = __$GithubFileCommitCopyWithImpl;
@override @useResult
$Res call({
 String sha, String htmlUrl, String message
});




}
/// @nodoc
class __$GithubFileCommitCopyWithImpl<$Res>
    implements _$GithubFileCommitCopyWith<$Res> {
  __$GithubFileCommitCopyWithImpl(this._self, this._then);

  final _GithubFileCommit _self;
  final $Res Function(_GithubFileCommit) _then;

/// Create a copy of GithubFileCommit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sha = null,Object? htmlUrl = null,Object? message = null,}) {
  return _then(_GithubFileCommit(
sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
