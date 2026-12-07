// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_repo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GithubRepo {

 int get id; String get name; String get fullName; String get owner; String get ownerAvatarUrl; String get description; bool get isPrivate; bool get isFork; bool get isArchived; String get defaultBranch; String get language; int get stars; int get forks; int get openIssues; int get sizeKb; String get htmlUrl; String get cloneUrl; String get sshUrl; String get homepage; bool get canPush; bool get canAdmin; DateTime? get updatedAt; DateTime? get pushedAt;
/// Create a copy of GithubRepo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubRepoCopyWith<GithubRepo> get copyWith => _$GithubRepoCopyWithImpl<GithubRepo>(this as GithubRepo, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubRepo&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.ownerAvatarUrl, ownerAvatarUrl) || other.ownerAvatarUrl == ownerAvatarUrl)&&(identical(other.description, description) || other.description == description)&&(identical(other.isPrivate, isPrivate) || other.isPrivate == isPrivate)&&(identical(other.isFork, isFork) || other.isFork == isFork)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.defaultBranch, defaultBranch) || other.defaultBranch == defaultBranch)&&(identical(other.language, language) || other.language == language)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.forks, forks) || other.forks == forks)&&(identical(other.openIssues, openIssues) || other.openIssues == openIssues)&&(identical(other.sizeKb, sizeKb) || other.sizeKb == sizeKb)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.cloneUrl, cloneUrl) || other.cloneUrl == cloneUrl)&&(identical(other.sshUrl, sshUrl) || other.sshUrl == sshUrl)&&(identical(other.homepage, homepage) || other.homepage == homepage)&&(identical(other.canPush, canPush) || other.canPush == canPush)&&(identical(other.canAdmin, canAdmin) || other.canAdmin == canAdmin)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.pushedAt, pushedAt) || other.pushedAt == pushedAt));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,name,fullName,owner,ownerAvatarUrl,description,isPrivate,isFork,isArchived,defaultBranch,language,stars,forks,openIssues,sizeKb,htmlUrl,cloneUrl,sshUrl,homepage,canPush,canAdmin,updatedAt,pushedAt]);

@override
String toString() {
  return 'GithubRepo(id: $id, name: $name, fullName: $fullName, owner: $owner, ownerAvatarUrl: $ownerAvatarUrl, description: $description, isPrivate: $isPrivate, isFork: $isFork, isArchived: $isArchived, defaultBranch: $defaultBranch, language: $language, stars: $stars, forks: $forks, openIssues: $openIssues, sizeKb: $sizeKb, htmlUrl: $htmlUrl, cloneUrl: $cloneUrl, sshUrl: $sshUrl, homepage: $homepage, canPush: $canPush, canAdmin: $canAdmin, updatedAt: $updatedAt, pushedAt: $pushedAt)';
}


}

/// @nodoc
abstract mixin class $GithubRepoCopyWith<$Res>  {
  factory $GithubRepoCopyWith(GithubRepo value, $Res Function(GithubRepo) _then) = _$GithubRepoCopyWithImpl;
@useResult
$Res call({
 int id, String name, String fullName, String owner, String ownerAvatarUrl, String description, bool isPrivate, bool isFork, bool isArchived, String defaultBranch, String language, int stars, int forks, int openIssues, int sizeKb, String htmlUrl, String cloneUrl, String sshUrl, String homepage, bool canPush, bool canAdmin, DateTime? updatedAt, DateTime? pushedAt
});




}
/// @nodoc
class _$GithubRepoCopyWithImpl<$Res>
    implements $GithubRepoCopyWith<$Res> {
  _$GithubRepoCopyWithImpl(this._self, this._then);

  final GithubRepo _self;
  final $Res Function(GithubRepo) _then;

/// Create a copy of GithubRepo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? fullName = null,Object? owner = null,Object? ownerAvatarUrl = null,Object? description = null,Object? isPrivate = null,Object? isFork = null,Object? isArchived = null,Object? defaultBranch = null,Object? language = null,Object? stars = null,Object? forks = null,Object? openIssues = null,Object? sizeKb = null,Object? htmlUrl = null,Object? cloneUrl = null,Object? sshUrl = null,Object? homepage = null,Object? canPush = null,Object? canAdmin = null,Object? updatedAt = freezed,Object? pushedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String,ownerAvatarUrl: null == ownerAvatarUrl ? _self.ownerAvatarUrl : ownerAvatarUrl // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,isPrivate: null == isPrivate ? _self.isPrivate : isPrivate // ignore: cast_nullable_to_non_nullable
as bool,isFork: null == isFork ? _self.isFork : isFork // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,defaultBranch: null == defaultBranch ? _self.defaultBranch : defaultBranch // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,forks: null == forks ? _self.forks : forks // ignore: cast_nullable_to_non_nullable
as int,openIssues: null == openIssues ? _self.openIssues : openIssues // ignore: cast_nullable_to_non_nullable
as int,sizeKb: null == sizeKb ? _self.sizeKb : sizeKb // ignore: cast_nullable_to_non_nullable
as int,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,cloneUrl: null == cloneUrl ? _self.cloneUrl : cloneUrl // ignore: cast_nullable_to_non_nullable
as String,sshUrl: null == sshUrl ? _self.sshUrl : sshUrl // ignore: cast_nullable_to_non_nullable
as String,homepage: null == homepage ? _self.homepage : homepage // ignore: cast_nullable_to_non_nullable
as String,canPush: null == canPush ? _self.canPush : canPush // ignore: cast_nullable_to_non_nullable
as bool,canAdmin: null == canAdmin ? _self.canAdmin : canAdmin // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pushedAt: freezed == pushedAt ? _self.pushedAt : pushedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubRepo].
extension GithubRepoPatterns on GithubRepo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubRepo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubRepo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubRepo value)  $default,){
final _that = this;
switch (_that) {
case _GithubRepo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubRepo value)?  $default,){
final _that = this;
switch (_that) {
case _GithubRepo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String fullName,  String owner,  String ownerAvatarUrl,  String description,  bool isPrivate,  bool isFork,  bool isArchived,  String defaultBranch,  String language,  int stars,  int forks,  int openIssues,  int sizeKb,  String htmlUrl,  String cloneUrl,  String sshUrl,  String homepage,  bool canPush,  bool canAdmin,  DateTime? updatedAt,  DateTime? pushedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubRepo() when $default != null:
return $default(_that.id,_that.name,_that.fullName,_that.owner,_that.ownerAvatarUrl,_that.description,_that.isPrivate,_that.isFork,_that.isArchived,_that.defaultBranch,_that.language,_that.stars,_that.forks,_that.openIssues,_that.sizeKb,_that.htmlUrl,_that.cloneUrl,_that.sshUrl,_that.homepage,_that.canPush,_that.canAdmin,_that.updatedAt,_that.pushedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String fullName,  String owner,  String ownerAvatarUrl,  String description,  bool isPrivate,  bool isFork,  bool isArchived,  String defaultBranch,  String language,  int stars,  int forks,  int openIssues,  int sizeKb,  String htmlUrl,  String cloneUrl,  String sshUrl,  String homepage,  bool canPush,  bool canAdmin,  DateTime? updatedAt,  DateTime? pushedAt)  $default,) {final _that = this;
switch (_that) {
case _GithubRepo():
return $default(_that.id,_that.name,_that.fullName,_that.owner,_that.ownerAvatarUrl,_that.description,_that.isPrivate,_that.isFork,_that.isArchived,_that.defaultBranch,_that.language,_that.stars,_that.forks,_that.openIssues,_that.sizeKb,_that.htmlUrl,_that.cloneUrl,_that.sshUrl,_that.homepage,_that.canPush,_that.canAdmin,_that.updatedAt,_that.pushedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String fullName,  String owner,  String ownerAvatarUrl,  String description,  bool isPrivate,  bool isFork,  bool isArchived,  String defaultBranch,  String language,  int stars,  int forks,  int openIssues,  int sizeKb,  String htmlUrl,  String cloneUrl,  String sshUrl,  String homepage,  bool canPush,  bool canAdmin,  DateTime? updatedAt,  DateTime? pushedAt)?  $default,) {final _that = this;
switch (_that) {
case _GithubRepo() when $default != null:
return $default(_that.id,_that.name,_that.fullName,_that.owner,_that.ownerAvatarUrl,_that.description,_that.isPrivate,_that.isFork,_that.isArchived,_that.defaultBranch,_that.language,_that.stars,_that.forks,_that.openIssues,_that.sizeKb,_that.htmlUrl,_that.cloneUrl,_that.sshUrl,_that.homepage,_that.canPush,_that.canAdmin,_that.updatedAt,_that.pushedAt);case _:
  return null;

}
}

}

/// @nodoc


class _GithubRepo extends GithubRepo {
  const _GithubRepo({required this.id, required this.name, required this.fullName, required this.owner, this.ownerAvatarUrl = '', this.description = '', this.isPrivate = false, this.isFork = false, this.isArchived = false, this.defaultBranch = '', this.language = '', this.stars = 0, this.forks = 0, this.openIssues = 0, this.sizeKb = 0, this.htmlUrl = '', this.cloneUrl = '', this.sshUrl = '', this.homepage = '', this.canPush = false, this.canAdmin = false, this.updatedAt, this.pushedAt}): super._();
  

@override final  int id;
@override final  String name;
@override final  String fullName;
@override final  String owner;
@override@JsonKey() final  String ownerAvatarUrl;
@override@JsonKey() final  String description;
@override@JsonKey() final  bool isPrivate;
@override@JsonKey() final  bool isFork;
@override@JsonKey() final  bool isArchived;
@override@JsonKey() final  String defaultBranch;
@override@JsonKey() final  String language;
@override@JsonKey() final  int stars;
@override@JsonKey() final  int forks;
@override@JsonKey() final  int openIssues;
@override@JsonKey() final  int sizeKb;
@override@JsonKey() final  String htmlUrl;
@override@JsonKey() final  String cloneUrl;
@override@JsonKey() final  String sshUrl;
@override@JsonKey() final  String homepage;
@override@JsonKey() final  bool canPush;
@override@JsonKey() final  bool canAdmin;
@override final  DateTime? updatedAt;
@override final  DateTime? pushedAt;

/// Create a copy of GithubRepo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubRepoCopyWith<_GithubRepo> get copyWith => __$GithubRepoCopyWithImpl<_GithubRepo>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubRepo&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.ownerAvatarUrl, ownerAvatarUrl) || other.ownerAvatarUrl == ownerAvatarUrl)&&(identical(other.description, description) || other.description == description)&&(identical(other.isPrivate, isPrivate) || other.isPrivate == isPrivate)&&(identical(other.isFork, isFork) || other.isFork == isFork)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.defaultBranch, defaultBranch) || other.defaultBranch == defaultBranch)&&(identical(other.language, language) || other.language == language)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.forks, forks) || other.forks == forks)&&(identical(other.openIssues, openIssues) || other.openIssues == openIssues)&&(identical(other.sizeKb, sizeKb) || other.sizeKb == sizeKb)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.cloneUrl, cloneUrl) || other.cloneUrl == cloneUrl)&&(identical(other.sshUrl, sshUrl) || other.sshUrl == sshUrl)&&(identical(other.homepage, homepage) || other.homepage == homepage)&&(identical(other.canPush, canPush) || other.canPush == canPush)&&(identical(other.canAdmin, canAdmin) || other.canAdmin == canAdmin)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.pushedAt, pushedAt) || other.pushedAt == pushedAt));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,name,fullName,owner,ownerAvatarUrl,description,isPrivate,isFork,isArchived,defaultBranch,language,stars,forks,openIssues,sizeKb,htmlUrl,cloneUrl,sshUrl,homepage,canPush,canAdmin,updatedAt,pushedAt]);

@override
String toString() {
  return 'GithubRepo(id: $id, name: $name, fullName: $fullName, owner: $owner, ownerAvatarUrl: $ownerAvatarUrl, description: $description, isPrivate: $isPrivate, isFork: $isFork, isArchived: $isArchived, defaultBranch: $defaultBranch, language: $language, stars: $stars, forks: $forks, openIssues: $openIssues, sizeKb: $sizeKb, htmlUrl: $htmlUrl, cloneUrl: $cloneUrl, sshUrl: $sshUrl, homepage: $homepage, canPush: $canPush, canAdmin: $canAdmin, updatedAt: $updatedAt, pushedAt: $pushedAt)';
}


}

/// @nodoc
abstract mixin class _$GithubRepoCopyWith<$Res> implements $GithubRepoCopyWith<$Res> {
  factory _$GithubRepoCopyWith(_GithubRepo value, $Res Function(_GithubRepo) _then) = __$GithubRepoCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String fullName, String owner, String ownerAvatarUrl, String description, bool isPrivate, bool isFork, bool isArchived, String defaultBranch, String language, int stars, int forks, int openIssues, int sizeKb, String htmlUrl, String cloneUrl, String sshUrl, String homepage, bool canPush, bool canAdmin, DateTime? updatedAt, DateTime? pushedAt
});




}
/// @nodoc
class __$GithubRepoCopyWithImpl<$Res>
    implements _$GithubRepoCopyWith<$Res> {
  __$GithubRepoCopyWithImpl(this._self, this._then);

  final _GithubRepo _self;
  final $Res Function(_GithubRepo) _then;

/// Create a copy of GithubRepo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? fullName = null,Object? owner = null,Object? ownerAvatarUrl = null,Object? description = null,Object? isPrivate = null,Object? isFork = null,Object? isArchived = null,Object? defaultBranch = null,Object? language = null,Object? stars = null,Object? forks = null,Object? openIssues = null,Object? sizeKb = null,Object? htmlUrl = null,Object? cloneUrl = null,Object? sshUrl = null,Object? homepage = null,Object? canPush = null,Object? canAdmin = null,Object? updatedAt = freezed,Object? pushedAt = freezed,}) {
  return _then(_GithubRepo(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,owner: null == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as String,ownerAvatarUrl: null == ownerAvatarUrl ? _self.ownerAvatarUrl : ownerAvatarUrl // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,isPrivate: null == isPrivate ? _self.isPrivate : isPrivate // ignore: cast_nullable_to_non_nullable
as bool,isFork: null == isFork ? _self.isFork : isFork // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,defaultBranch: null == defaultBranch ? _self.defaultBranch : defaultBranch // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,forks: null == forks ? _self.forks : forks // ignore: cast_nullable_to_non_nullable
as int,openIssues: null == openIssues ? _self.openIssues : openIssues // ignore: cast_nullable_to_non_nullable
as int,sizeKb: null == sizeKb ? _self.sizeKb : sizeKb // ignore: cast_nullable_to_non_nullable
as int,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,cloneUrl: null == cloneUrl ? _self.cloneUrl : cloneUrl // ignore: cast_nullable_to_non_nullable
as String,sshUrl: null == sshUrl ? _self.sshUrl : sshUrl // ignore: cast_nullable_to_non_nullable
as String,homepage: null == homepage ? _self.homepage : homepage // ignore: cast_nullable_to_non_nullable
as String,canPush: null == canPush ? _self.canPush : canPush // ignore: cast_nullable_to_non_nullable
as bool,canAdmin: null == canAdmin ? _self.canAdmin : canAdmin // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,pushedAt: freezed == pushedAt ? _self.pushedAt : pushedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
