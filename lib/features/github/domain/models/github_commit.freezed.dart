// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_commit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GithubCommit {

 String get sha; String get message; String get authorName; String get authorLogin; String get authorAvatarUrl; DateTime? get date; String get htmlUrl;
/// Create a copy of GithubCommit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubCommitCopyWith<GithubCommit> get copyWith => _$GithubCommitCopyWithImpl<GithubCommit>(this as GithubCommit, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubCommit&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.message, message) || other.message == message)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.authorLogin, authorLogin) || other.authorLogin == authorLogin)&&(identical(other.authorAvatarUrl, authorAvatarUrl) || other.authorAvatarUrl == authorAvatarUrl)&&(identical(other.date, date) || other.date == date)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl));
}


@override
int get hashCode => Object.hash(runtimeType,sha,message,authorName,authorLogin,authorAvatarUrl,date,htmlUrl);

@override
String toString() {
  return 'GithubCommit(sha: $sha, message: $message, authorName: $authorName, authorLogin: $authorLogin, authorAvatarUrl: $authorAvatarUrl, date: $date, htmlUrl: $htmlUrl)';
}


}

/// @nodoc
abstract mixin class $GithubCommitCopyWith<$Res>  {
  factory $GithubCommitCopyWith(GithubCommit value, $Res Function(GithubCommit) _then) = _$GithubCommitCopyWithImpl;
@useResult
$Res call({
 String sha, String message, String authorName, String authorLogin, String authorAvatarUrl, DateTime? date, String htmlUrl
});




}
/// @nodoc
class _$GithubCommitCopyWithImpl<$Res>
    implements $GithubCommitCopyWith<$Res> {
  _$GithubCommitCopyWithImpl(this._self, this._then);

  final GithubCommit _self;
  final $Res Function(GithubCommit) _then;

/// Create a copy of GithubCommit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sha = null,Object? message = null,Object? authorName = null,Object? authorLogin = null,Object? authorAvatarUrl = null,Object? date = freezed,Object? htmlUrl = null,}) {
  return _then(_self.copyWith(
sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,authorLogin: null == authorLogin ? _self.authorLogin : authorLogin // ignore: cast_nullable_to_non_nullable
as String,authorAvatarUrl: null == authorAvatarUrl ? _self.authorAvatarUrl : authorAvatarUrl // ignore: cast_nullable_to_non_nullable
as String,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubCommit].
extension GithubCommitPatterns on GithubCommit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubCommit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubCommit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubCommit value)  $default,){
final _that = this;
switch (_that) {
case _GithubCommit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubCommit value)?  $default,){
final _that = this;
switch (_that) {
case _GithubCommit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sha,  String message,  String authorName,  String authorLogin,  String authorAvatarUrl,  DateTime? date,  String htmlUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubCommit() when $default != null:
return $default(_that.sha,_that.message,_that.authorName,_that.authorLogin,_that.authorAvatarUrl,_that.date,_that.htmlUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sha,  String message,  String authorName,  String authorLogin,  String authorAvatarUrl,  DateTime? date,  String htmlUrl)  $default,) {final _that = this;
switch (_that) {
case _GithubCommit():
return $default(_that.sha,_that.message,_that.authorName,_that.authorLogin,_that.authorAvatarUrl,_that.date,_that.htmlUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sha,  String message,  String authorName,  String authorLogin,  String authorAvatarUrl,  DateTime? date,  String htmlUrl)?  $default,) {final _that = this;
switch (_that) {
case _GithubCommit() when $default != null:
return $default(_that.sha,_that.message,_that.authorName,_that.authorLogin,_that.authorAvatarUrl,_that.date,_that.htmlUrl);case _:
  return null;

}
}

}

/// @nodoc


class _GithubCommit extends GithubCommit {
  const _GithubCommit({required this.sha, this.message = '', this.authorName = '', this.authorLogin = '', this.authorAvatarUrl = '', this.date, this.htmlUrl = ''}): super._();
  

@override final  String sha;
@override@JsonKey() final  String message;
@override@JsonKey() final  String authorName;
@override@JsonKey() final  String authorLogin;
@override@JsonKey() final  String authorAvatarUrl;
@override final  DateTime? date;
@override@JsonKey() final  String htmlUrl;

/// Create a copy of GithubCommit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubCommitCopyWith<_GithubCommit> get copyWith => __$GithubCommitCopyWithImpl<_GithubCommit>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubCommit&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.message, message) || other.message == message)&&(identical(other.authorName, authorName) || other.authorName == authorName)&&(identical(other.authorLogin, authorLogin) || other.authorLogin == authorLogin)&&(identical(other.authorAvatarUrl, authorAvatarUrl) || other.authorAvatarUrl == authorAvatarUrl)&&(identical(other.date, date) || other.date == date)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl));
}


@override
int get hashCode => Object.hash(runtimeType,sha,message,authorName,authorLogin,authorAvatarUrl,date,htmlUrl);

@override
String toString() {
  return 'GithubCommit(sha: $sha, message: $message, authorName: $authorName, authorLogin: $authorLogin, authorAvatarUrl: $authorAvatarUrl, date: $date, htmlUrl: $htmlUrl)';
}


}

/// @nodoc
abstract mixin class _$GithubCommitCopyWith<$Res> implements $GithubCommitCopyWith<$Res> {
  factory _$GithubCommitCopyWith(_GithubCommit value, $Res Function(_GithubCommit) _then) = __$GithubCommitCopyWithImpl;
@override @useResult
$Res call({
 String sha, String message, String authorName, String authorLogin, String authorAvatarUrl, DateTime? date, String htmlUrl
});




}
/// @nodoc
class __$GithubCommitCopyWithImpl<$Res>
    implements _$GithubCommitCopyWith<$Res> {
  __$GithubCommitCopyWithImpl(this._self, this._then);

  final _GithubCommit _self;
  final $Res Function(_GithubCommit) _then;

/// Create a copy of GithubCommit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sha = null,Object? message = null,Object? authorName = null,Object? authorLogin = null,Object? authorAvatarUrl = null,Object? date = freezed,Object? htmlUrl = null,}) {
  return _then(_GithubCommit(
sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,authorName: null == authorName ? _self.authorName : authorName // ignore: cast_nullable_to_non_nullable
as String,authorLogin: null == authorLogin ? _self.authorLogin : authorLogin // ignore: cast_nullable_to_non_nullable
as String,authorAvatarUrl: null == authorAvatarUrl ? _self.authorAvatarUrl : authorAvatarUrl // ignore: cast_nullable_to_non_nullable
as String,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
