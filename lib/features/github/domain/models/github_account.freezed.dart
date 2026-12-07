// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_account.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GithubAccount {

 String get login; String get name; String get avatarUrl; String get htmlUrl; int get publicRepos; int get privateRepos;
/// Create a copy of GithubAccount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubAccountCopyWith<GithubAccount> get copyWith => _$GithubAccountCopyWithImpl<GithubAccount>(this as GithubAccount, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubAccount&&(identical(other.login, login) || other.login == login)&&(identical(other.name, name) || other.name == name)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.publicRepos, publicRepos) || other.publicRepos == publicRepos)&&(identical(other.privateRepos, privateRepos) || other.privateRepos == privateRepos));
}


@override
int get hashCode => Object.hash(runtimeType,login,name,avatarUrl,htmlUrl,publicRepos,privateRepos);

@override
String toString() {
  return 'GithubAccount(login: $login, name: $name, avatarUrl: $avatarUrl, htmlUrl: $htmlUrl, publicRepos: $publicRepos, privateRepos: $privateRepos)';
}


}

/// @nodoc
abstract mixin class $GithubAccountCopyWith<$Res>  {
  factory $GithubAccountCopyWith(GithubAccount value, $Res Function(GithubAccount) _then) = _$GithubAccountCopyWithImpl;
@useResult
$Res call({
 String login, String name, String avatarUrl, String htmlUrl, int publicRepos, int privateRepos
});




}
/// @nodoc
class _$GithubAccountCopyWithImpl<$Res>
    implements $GithubAccountCopyWith<$Res> {
  _$GithubAccountCopyWithImpl(this._self, this._then);

  final GithubAccount _self;
  final $Res Function(GithubAccount) _then;

/// Create a copy of GithubAccount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? login = null,Object? name = null,Object? avatarUrl = null,Object? htmlUrl = null,Object? publicRepos = null,Object? privateRepos = null,}) {
  return _then(_self.copyWith(
login: null == login ? _self.login : login // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: null == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,publicRepos: null == publicRepos ? _self.publicRepos : publicRepos // ignore: cast_nullable_to_non_nullable
as int,privateRepos: null == privateRepos ? _self.privateRepos : privateRepos // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubAccount].
extension GithubAccountPatterns on GithubAccount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubAccount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubAccount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubAccount value)  $default,){
final _that = this;
switch (_that) {
case _GithubAccount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubAccount value)?  $default,){
final _that = this;
switch (_that) {
case _GithubAccount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String login,  String name,  String avatarUrl,  String htmlUrl,  int publicRepos,  int privateRepos)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubAccount() when $default != null:
return $default(_that.login,_that.name,_that.avatarUrl,_that.htmlUrl,_that.publicRepos,_that.privateRepos);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String login,  String name,  String avatarUrl,  String htmlUrl,  int publicRepos,  int privateRepos)  $default,) {final _that = this;
switch (_that) {
case _GithubAccount():
return $default(_that.login,_that.name,_that.avatarUrl,_that.htmlUrl,_that.publicRepos,_that.privateRepos);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String login,  String name,  String avatarUrl,  String htmlUrl,  int publicRepos,  int privateRepos)?  $default,) {final _that = this;
switch (_that) {
case _GithubAccount() when $default != null:
return $default(_that.login,_that.name,_that.avatarUrl,_that.htmlUrl,_that.publicRepos,_that.privateRepos);case _:
  return null;

}
}

}

/// @nodoc


class _GithubAccount extends GithubAccount {
  const _GithubAccount({required this.login, this.name = '', this.avatarUrl = '', this.htmlUrl = '', this.publicRepos = 0, this.privateRepos = 0}): super._();
  

@override final  String login;
@override@JsonKey() final  String name;
@override@JsonKey() final  String avatarUrl;
@override@JsonKey() final  String htmlUrl;
@override@JsonKey() final  int publicRepos;
@override@JsonKey() final  int privateRepos;

/// Create a copy of GithubAccount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubAccountCopyWith<_GithubAccount> get copyWith => __$GithubAccountCopyWithImpl<_GithubAccount>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubAccount&&(identical(other.login, login) || other.login == login)&&(identical(other.name, name) || other.name == name)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.publicRepos, publicRepos) || other.publicRepos == publicRepos)&&(identical(other.privateRepos, privateRepos) || other.privateRepos == privateRepos));
}


@override
int get hashCode => Object.hash(runtimeType,login,name,avatarUrl,htmlUrl,publicRepos,privateRepos);

@override
String toString() {
  return 'GithubAccount(login: $login, name: $name, avatarUrl: $avatarUrl, htmlUrl: $htmlUrl, publicRepos: $publicRepos, privateRepos: $privateRepos)';
}


}

/// @nodoc
abstract mixin class _$GithubAccountCopyWith<$Res> implements $GithubAccountCopyWith<$Res> {
  factory _$GithubAccountCopyWith(_GithubAccount value, $Res Function(_GithubAccount) _then) = __$GithubAccountCopyWithImpl;
@override @useResult
$Res call({
 String login, String name, String avatarUrl, String htmlUrl, int publicRepos, int privateRepos
});




}
/// @nodoc
class __$GithubAccountCopyWithImpl<$Res>
    implements _$GithubAccountCopyWith<$Res> {
  __$GithubAccountCopyWithImpl(this._self, this._then);

  final _GithubAccount _self;
  final $Res Function(_GithubAccount) _then;

/// Create a copy of GithubAccount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? login = null,Object? name = null,Object? avatarUrl = null,Object? htmlUrl = null,Object? publicRepos = null,Object? privateRepos = null,}) {
  return _then(_GithubAccount(
login: null == login ? _self.login : login // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: null == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,publicRepos: null == publicRepos ? _self.publicRepos : publicRepos // ignore: cast_nullable_to_non_nullable
as int,privateRepos: null == privateRepos ? _self.privateRepos : privateRepos // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
