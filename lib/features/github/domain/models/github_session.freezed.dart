// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GithubSession {

 String get token; GithubAccount get account;
/// Create a copy of GithubSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubSessionCopyWith<GithubSession> get copyWith => _$GithubSessionCopyWithImpl<GithubSession>(this as GithubSession, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubSession&&(identical(other.token, token) || other.token == token)&&(identical(other.account, account) || other.account == account));
}


@override
int get hashCode => Object.hash(runtimeType,token,account);

@override
String toString() {
  return 'GithubSession(token: $token, account: $account)';
}


}

/// @nodoc
abstract mixin class $GithubSessionCopyWith<$Res>  {
  factory $GithubSessionCopyWith(GithubSession value, $Res Function(GithubSession) _then) = _$GithubSessionCopyWithImpl;
@useResult
$Res call({
 String token, GithubAccount account
});


$GithubAccountCopyWith<$Res> get account;

}
/// @nodoc
class _$GithubSessionCopyWithImpl<$Res>
    implements $GithubSessionCopyWith<$Res> {
  _$GithubSessionCopyWithImpl(this._self, this._then);

  final GithubSession _self;
  final $Res Function(GithubSession) _then;

/// Create a copy of GithubSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? token = null,Object? account = null,}) {
  return _then(_self.copyWith(
token: null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as GithubAccount,
  ));
}
/// Create a copy of GithubSession
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubAccountCopyWith<$Res> get account {
  
  return $GithubAccountCopyWith<$Res>(_self.account, (value) {
    return _then(_self.copyWith(account: value));
  });
}
}


/// Adds pattern-matching-related methods to [GithubSession].
extension GithubSessionPatterns on GithubSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubSession value)  $default,){
final _that = this;
switch (_that) {
case _GithubSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubSession value)?  $default,){
final _that = this;
switch (_that) {
case _GithubSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String token,  GithubAccount account)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubSession() when $default != null:
return $default(_that.token,_that.account);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String token,  GithubAccount account)  $default,) {final _that = this;
switch (_that) {
case _GithubSession():
return $default(_that.token,_that.account);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String token,  GithubAccount account)?  $default,) {final _that = this;
switch (_that) {
case _GithubSession() when $default != null:
return $default(_that.token,_that.account);case _:
  return null;

}
}

}

/// @nodoc


class _GithubSession implements GithubSession {
  const _GithubSession({required this.token, required this.account});
  

@override final  String token;
@override final  GithubAccount account;

/// Create a copy of GithubSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubSessionCopyWith<_GithubSession> get copyWith => __$GithubSessionCopyWithImpl<_GithubSession>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubSession&&(identical(other.token, token) || other.token == token)&&(identical(other.account, account) || other.account == account));
}


@override
int get hashCode => Object.hash(runtimeType,token,account);

@override
String toString() {
  return 'GithubSession(token: $token, account: $account)';
}


}

/// @nodoc
abstract mixin class _$GithubSessionCopyWith<$Res> implements $GithubSessionCopyWith<$Res> {
  factory _$GithubSessionCopyWith(_GithubSession value, $Res Function(_GithubSession) _then) = __$GithubSessionCopyWithImpl;
@override @useResult
$Res call({
 String token, GithubAccount account
});


@override $GithubAccountCopyWith<$Res> get account;

}
/// @nodoc
class __$GithubSessionCopyWithImpl<$Res>
    implements _$GithubSessionCopyWith<$Res> {
  __$GithubSessionCopyWithImpl(this._self, this._then);

  final _GithubSession _self;
  final $Res Function(_GithubSession) _then;

/// Create a copy of GithubSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? token = null,Object? account = null,}) {
  return _then(_GithubSession(
token: null == token ? _self.token : token // ignore: cast_nullable_to_non_nullable
as String,account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as GithubAccount,
  ));
}

/// Create a copy of GithubSession
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubAccountCopyWith<$Res> get account {
  
  return $GithubAccountCopyWith<$Res>(_self.account, (value) {
    return _then(_self.copyWith(account: value));
  });
}
}

// dart format on
