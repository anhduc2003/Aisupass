// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_repo_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GithubRepoDto {

@JsonKey(fromJson: _asInt) int get id;@JsonKey(fromJson: _asString) String get name;@JsonKey(name: 'full_name', fromJson: _asString) String get fullName;@JsonKey(fromJson: _asString) String get description;@JsonKey(fromJson: _asBool) bool get private;@JsonKey(fromJson: _asBool) bool get fork;@JsonKey(fromJson: _asBool) bool get archived;@JsonKey(name: 'default_branch', fromJson: _asString) String get defaultBranch;@JsonKey(fromJson: _asString) String get language;@JsonKey(name: 'stargazers_count', fromJson: _asInt) int get stars;@JsonKey(name: 'forks_count', fromJson: _asInt) int get forks;@JsonKey(name: 'open_issues_count', fromJson: _asInt) int get openIssues;@JsonKey(fromJson: _asInt) int get size;@JsonKey(name: 'html_url', fromJson: _asString) String get htmlUrl;@JsonKey(name: 'clone_url', fromJson: _asString) String get cloneUrl;@JsonKey(name: 'ssh_url', fromJson: _asString) String get sshUrl;@JsonKey(fromJson: _asString) String get homepage;@JsonKey(name: 'updated_at') String? get updatedAt;@JsonKey(name: 'pushed_at') String? get pushedAt; GithubRepoOwnerDto? get owner; GithubPermissionsDto? get permissions;
/// Create a copy of GithubRepoDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubRepoDtoCopyWith<GithubRepoDto> get copyWith => _$GithubRepoDtoCopyWithImpl<GithubRepoDto>(this as GithubRepoDto, _$identity);

  /// Serializes this GithubRepoDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubRepoDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.description, description) || other.description == description)&&(identical(other.private, private) || other.private == private)&&(identical(other.fork, fork) || other.fork == fork)&&(identical(other.archived, archived) || other.archived == archived)&&(identical(other.defaultBranch, defaultBranch) || other.defaultBranch == defaultBranch)&&(identical(other.language, language) || other.language == language)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.forks, forks) || other.forks == forks)&&(identical(other.openIssues, openIssues) || other.openIssues == openIssues)&&(identical(other.size, size) || other.size == size)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.cloneUrl, cloneUrl) || other.cloneUrl == cloneUrl)&&(identical(other.sshUrl, sshUrl) || other.sshUrl == sshUrl)&&(identical(other.homepage, homepage) || other.homepage == homepage)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.pushedAt, pushedAt) || other.pushedAt == pushedAt)&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.permissions, permissions) || other.permissions == permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,name,fullName,description,private,fork,archived,defaultBranch,language,stars,forks,openIssues,size,htmlUrl,cloneUrl,sshUrl,homepage,updatedAt,pushedAt,owner,permissions]);

@override
String toString() {
  return 'GithubRepoDto(id: $id, name: $name, fullName: $fullName, description: $description, private: $private, fork: $fork, archived: $archived, defaultBranch: $defaultBranch, language: $language, stars: $stars, forks: $forks, openIssues: $openIssues, size: $size, htmlUrl: $htmlUrl, cloneUrl: $cloneUrl, sshUrl: $sshUrl, homepage: $homepage, updatedAt: $updatedAt, pushedAt: $pushedAt, owner: $owner, permissions: $permissions)';
}


}

/// @nodoc
abstract mixin class $GithubRepoDtoCopyWith<$Res>  {
  factory $GithubRepoDtoCopyWith(GithubRepoDto value, $Res Function(GithubRepoDto) _then) = _$GithubRepoDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _asInt) int id,@JsonKey(fromJson: _asString) String name,@JsonKey(name: 'full_name', fromJson: _asString) String fullName,@JsonKey(fromJson: _asString) String description,@JsonKey(fromJson: _asBool) bool private,@JsonKey(fromJson: _asBool) bool fork,@JsonKey(fromJson: _asBool) bool archived,@JsonKey(name: 'default_branch', fromJson: _asString) String defaultBranch,@JsonKey(fromJson: _asString) String language,@JsonKey(name: 'stargazers_count', fromJson: _asInt) int stars,@JsonKey(name: 'forks_count', fromJson: _asInt) int forks,@JsonKey(name: 'open_issues_count', fromJson: _asInt) int openIssues,@JsonKey(fromJson: _asInt) int size,@JsonKey(name: 'html_url', fromJson: _asString) String htmlUrl,@JsonKey(name: 'clone_url', fromJson: _asString) String cloneUrl,@JsonKey(name: 'ssh_url', fromJson: _asString) String sshUrl,@JsonKey(fromJson: _asString) String homepage,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'pushed_at') String? pushedAt, GithubRepoOwnerDto? owner, GithubPermissionsDto? permissions
});


$GithubRepoOwnerDtoCopyWith<$Res>? get owner;$GithubPermissionsDtoCopyWith<$Res>? get permissions;

}
/// @nodoc
class _$GithubRepoDtoCopyWithImpl<$Res>
    implements $GithubRepoDtoCopyWith<$Res> {
  _$GithubRepoDtoCopyWithImpl(this._self, this._then);

  final GithubRepoDto _self;
  final $Res Function(GithubRepoDto) _then;

/// Create a copy of GithubRepoDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? fullName = null,Object? description = null,Object? private = null,Object? fork = null,Object? archived = null,Object? defaultBranch = null,Object? language = null,Object? stars = null,Object? forks = null,Object? openIssues = null,Object? size = null,Object? htmlUrl = null,Object? cloneUrl = null,Object? sshUrl = null,Object? homepage = null,Object? updatedAt = freezed,Object? pushedAt = freezed,Object? owner = freezed,Object? permissions = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,private: null == private ? _self.private : private // ignore: cast_nullable_to_non_nullable
as bool,fork: null == fork ? _self.fork : fork // ignore: cast_nullable_to_non_nullable
as bool,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,defaultBranch: null == defaultBranch ? _self.defaultBranch : defaultBranch // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,forks: null == forks ? _self.forks : forks // ignore: cast_nullable_to_non_nullable
as int,openIssues: null == openIssues ? _self.openIssues : openIssues // ignore: cast_nullable_to_non_nullable
as int,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,cloneUrl: null == cloneUrl ? _self.cloneUrl : cloneUrl // ignore: cast_nullable_to_non_nullable
as String,sshUrl: null == sshUrl ? _self.sshUrl : sshUrl // ignore: cast_nullable_to_non_nullable
as String,homepage: null == homepage ? _self.homepage : homepage // ignore: cast_nullable_to_non_nullable
as String,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,pushedAt: freezed == pushedAt ? _self.pushedAt : pushedAt // ignore: cast_nullable_to_non_nullable
as String?,owner: freezed == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as GithubRepoOwnerDto?,permissions: freezed == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as GithubPermissionsDto?,
  ));
}
/// Create a copy of GithubRepoDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubRepoOwnerDtoCopyWith<$Res>? get owner {
    if (_self.owner == null) {
    return null;
  }

  return $GithubRepoOwnerDtoCopyWith<$Res>(_self.owner!, (value) {
    return _then(_self.copyWith(owner: value));
  });
}/// Create a copy of GithubRepoDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubPermissionsDtoCopyWith<$Res>? get permissions {
    if (_self.permissions == null) {
    return null;
  }

  return $GithubPermissionsDtoCopyWith<$Res>(_self.permissions!, (value) {
    return _then(_self.copyWith(permissions: value));
  });
}
}


/// Adds pattern-matching-related methods to [GithubRepoDto].
extension GithubRepoDtoPatterns on GithubRepoDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubRepoDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubRepoDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubRepoDto value)  $default,){
final _that = this;
switch (_that) {
case _GithubRepoDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubRepoDto value)?  $default,){
final _that = this;
switch (_that) {
case _GithubRepoDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asInt)  int id, @JsonKey(fromJson: _asString)  String name, @JsonKey(name: 'full_name', fromJson: _asString)  String fullName, @JsonKey(fromJson: _asString)  String description, @JsonKey(fromJson: _asBool)  bool private, @JsonKey(fromJson: _asBool)  bool fork, @JsonKey(fromJson: _asBool)  bool archived, @JsonKey(name: 'default_branch', fromJson: _asString)  String defaultBranch, @JsonKey(fromJson: _asString)  String language, @JsonKey(name: 'stargazers_count', fromJson: _asInt)  int stars, @JsonKey(name: 'forks_count', fromJson: _asInt)  int forks, @JsonKey(name: 'open_issues_count', fromJson: _asInt)  int openIssues, @JsonKey(fromJson: _asInt)  int size, @JsonKey(name: 'html_url', fromJson: _asString)  String htmlUrl, @JsonKey(name: 'clone_url', fromJson: _asString)  String cloneUrl, @JsonKey(name: 'ssh_url', fromJson: _asString)  String sshUrl, @JsonKey(fromJson: _asString)  String homepage, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'pushed_at')  String? pushedAt,  GithubRepoOwnerDto? owner,  GithubPermissionsDto? permissions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubRepoDto() when $default != null:
return $default(_that.id,_that.name,_that.fullName,_that.description,_that.private,_that.fork,_that.archived,_that.defaultBranch,_that.language,_that.stars,_that.forks,_that.openIssues,_that.size,_that.htmlUrl,_that.cloneUrl,_that.sshUrl,_that.homepage,_that.updatedAt,_that.pushedAt,_that.owner,_that.permissions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asInt)  int id, @JsonKey(fromJson: _asString)  String name, @JsonKey(name: 'full_name', fromJson: _asString)  String fullName, @JsonKey(fromJson: _asString)  String description, @JsonKey(fromJson: _asBool)  bool private, @JsonKey(fromJson: _asBool)  bool fork, @JsonKey(fromJson: _asBool)  bool archived, @JsonKey(name: 'default_branch', fromJson: _asString)  String defaultBranch, @JsonKey(fromJson: _asString)  String language, @JsonKey(name: 'stargazers_count', fromJson: _asInt)  int stars, @JsonKey(name: 'forks_count', fromJson: _asInt)  int forks, @JsonKey(name: 'open_issues_count', fromJson: _asInt)  int openIssues, @JsonKey(fromJson: _asInt)  int size, @JsonKey(name: 'html_url', fromJson: _asString)  String htmlUrl, @JsonKey(name: 'clone_url', fromJson: _asString)  String cloneUrl, @JsonKey(name: 'ssh_url', fromJson: _asString)  String sshUrl, @JsonKey(fromJson: _asString)  String homepage, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'pushed_at')  String? pushedAt,  GithubRepoOwnerDto? owner,  GithubPermissionsDto? permissions)  $default,) {final _that = this;
switch (_that) {
case _GithubRepoDto():
return $default(_that.id,_that.name,_that.fullName,_that.description,_that.private,_that.fork,_that.archived,_that.defaultBranch,_that.language,_that.stars,_that.forks,_that.openIssues,_that.size,_that.htmlUrl,_that.cloneUrl,_that.sshUrl,_that.homepage,_that.updatedAt,_that.pushedAt,_that.owner,_that.permissions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _asInt)  int id, @JsonKey(fromJson: _asString)  String name, @JsonKey(name: 'full_name', fromJson: _asString)  String fullName, @JsonKey(fromJson: _asString)  String description, @JsonKey(fromJson: _asBool)  bool private, @JsonKey(fromJson: _asBool)  bool fork, @JsonKey(fromJson: _asBool)  bool archived, @JsonKey(name: 'default_branch', fromJson: _asString)  String defaultBranch, @JsonKey(fromJson: _asString)  String language, @JsonKey(name: 'stargazers_count', fromJson: _asInt)  int stars, @JsonKey(name: 'forks_count', fromJson: _asInt)  int forks, @JsonKey(name: 'open_issues_count', fromJson: _asInt)  int openIssues, @JsonKey(fromJson: _asInt)  int size, @JsonKey(name: 'html_url', fromJson: _asString)  String htmlUrl, @JsonKey(name: 'clone_url', fromJson: _asString)  String cloneUrl, @JsonKey(name: 'ssh_url', fromJson: _asString)  String sshUrl, @JsonKey(fromJson: _asString)  String homepage, @JsonKey(name: 'updated_at')  String? updatedAt, @JsonKey(name: 'pushed_at')  String? pushedAt,  GithubRepoOwnerDto? owner,  GithubPermissionsDto? permissions)?  $default,) {final _that = this;
switch (_that) {
case _GithubRepoDto() when $default != null:
return $default(_that.id,_that.name,_that.fullName,_that.description,_that.private,_that.fork,_that.archived,_that.defaultBranch,_that.language,_that.stars,_that.forks,_that.openIssues,_that.size,_that.htmlUrl,_that.cloneUrl,_that.sshUrl,_that.homepage,_that.updatedAt,_that.pushedAt,_that.owner,_that.permissions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubRepoDto extends GithubRepoDto {
  const _GithubRepoDto({@JsonKey(fromJson: _asInt) this.id = 0, @JsonKey(fromJson: _asString) this.name = '', @JsonKey(name: 'full_name', fromJson: _asString) this.fullName = '', @JsonKey(fromJson: _asString) this.description = '', @JsonKey(fromJson: _asBool) this.private = false, @JsonKey(fromJson: _asBool) this.fork = false, @JsonKey(fromJson: _asBool) this.archived = false, @JsonKey(name: 'default_branch', fromJson: _asString) this.defaultBranch = '', @JsonKey(fromJson: _asString) this.language = '', @JsonKey(name: 'stargazers_count', fromJson: _asInt) this.stars = 0, @JsonKey(name: 'forks_count', fromJson: _asInt) this.forks = 0, @JsonKey(name: 'open_issues_count', fromJson: _asInt) this.openIssues = 0, @JsonKey(fromJson: _asInt) this.size = 0, @JsonKey(name: 'html_url', fromJson: _asString) this.htmlUrl = '', @JsonKey(name: 'clone_url', fromJson: _asString) this.cloneUrl = '', @JsonKey(name: 'ssh_url', fromJson: _asString) this.sshUrl = '', @JsonKey(fromJson: _asString) this.homepage = '', @JsonKey(name: 'updated_at') this.updatedAt, @JsonKey(name: 'pushed_at') this.pushedAt, this.owner, this.permissions}): super._();
  factory _GithubRepoDto.fromJson(Map<String, dynamic> json) => _$GithubRepoDtoFromJson(json);

@override@JsonKey(fromJson: _asInt) final  int id;
@override@JsonKey(fromJson: _asString) final  String name;
@override@JsonKey(name: 'full_name', fromJson: _asString) final  String fullName;
@override@JsonKey(fromJson: _asString) final  String description;
@override@JsonKey(fromJson: _asBool) final  bool private;
@override@JsonKey(fromJson: _asBool) final  bool fork;
@override@JsonKey(fromJson: _asBool) final  bool archived;
@override@JsonKey(name: 'default_branch', fromJson: _asString) final  String defaultBranch;
@override@JsonKey(fromJson: _asString) final  String language;
@override@JsonKey(name: 'stargazers_count', fromJson: _asInt) final  int stars;
@override@JsonKey(name: 'forks_count', fromJson: _asInt) final  int forks;
@override@JsonKey(name: 'open_issues_count', fromJson: _asInt) final  int openIssues;
@override@JsonKey(fromJson: _asInt) final  int size;
@override@JsonKey(name: 'html_url', fromJson: _asString) final  String htmlUrl;
@override@JsonKey(name: 'clone_url', fromJson: _asString) final  String cloneUrl;
@override@JsonKey(name: 'ssh_url', fromJson: _asString) final  String sshUrl;
@override@JsonKey(fromJson: _asString) final  String homepage;
@override@JsonKey(name: 'updated_at') final  String? updatedAt;
@override@JsonKey(name: 'pushed_at') final  String? pushedAt;
@override final  GithubRepoOwnerDto? owner;
@override final  GithubPermissionsDto? permissions;

/// Create a copy of GithubRepoDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubRepoDtoCopyWith<_GithubRepoDto> get copyWith => __$GithubRepoDtoCopyWithImpl<_GithubRepoDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubRepoDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubRepoDto&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.description, description) || other.description == description)&&(identical(other.private, private) || other.private == private)&&(identical(other.fork, fork) || other.fork == fork)&&(identical(other.archived, archived) || other.archived == archived)&&(identical(other.defaultBranch, defaultBranch) || other.defaultBranch == defaultBranch)&&(identical(other.language, language) || other.language == language)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.forks, forks) || other.forks == forks)&&(identical(other.openIssues, openIssues) || other.openIssues == openIssues)&&(identical(other.size, size) || other.size == size)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.cloneUrl, cloneUrl) || other.cloneUrl == cloneUrl)&&(identical(other.sshUrl, sshUrl) || other.sshUrl == sshUrl)&&(identical(other.homepage, homepage) || other.homepage == homepage)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.pushedAt, pushedAt) || other.pushedAt == pushedAt)&&(identical(other.owner, owner) || other.owner == owner)&&(identical(other.permissions, permissions) || other.permissions == permissions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,name,fullName,description,private,fork,archived,defaultBranch,language,stars,forks,openIssues,size,htmlUrl,cloneUrl,sshUrl,homepage,updatedAt,pushedAt,owner,permissions]);

@override
String toString() {
  return 'GithubRepoDto(id: $id, name: $name, fullName: $fullName, description: $description, private: $private, fork: $fork, archived: $archived, defaultBranch: $defaultBranch, language: $language, stars: $stars, forks: $forks, openIssues: $openIssues, size: $size, htmlUrl: $htmlUrl, cloneUrl: $cloneUrl, sshUrl: $sshUrl, homepage: $homepage, updatedAt: $updatedAt, pushedAt: $pushedAt, owner: $owner, permissions: $permissions)';
}


}

/// @nodoc
abstract mixin class _$GithubRepoDtoCopyWith<$Res> implements $GithubRepoDtoCopyWith<$Res> {
  factory _$GithubRepoDtoCopyWith(_GithubRepoDto value, $Res Function(_GithubRepoDto) _then) = __$GithubRepoDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _asInt) int id,@JsonKey(fromJson: _asString) String name,@JsonKey(name: 'full_name', fromJson: _asString) String fullName,@JsonKey(fromJson: _asString) String description,@JsonKey(fromJson: _asBool) bool private,@JsonKey(fromJson: _asBool) bool fork,@JsonKey(fromJson: _asBool) bool archived,@JsonKey(name: 'default_branch', fromJson: _asString) String defaultBranch,@JsonKey(fromJson: _asString) String language,@JsonKey(name: 'stargazers_count', fromJson: _asInt) int stars,@JsonKey(name: 'forks_count', fromJson: _asInt) int forks,@JsonKey(name: 'open_issues_count', fromJson: _asInt) int openIssues,@JsonKey(fromJson: _asInt) int size,@JsonKey(name: 'html_url', fromJson: _asString) String htmlUrl,@JsonKey(name: 'clone_url', fromJson: _asString) String cloneUrl,@JsonKey(name: 'ssh_url', fromJson: _asString) String sshUrl,@JsonKey(fromJson: _asString) String homepage,@JsonKey(name: 'updated_at') String? updatedAt,@JsonKey(name: 'pushed_at') String? pushedAt, GithubRepoOwnerDto? owner, GithubPermissionsDto? permissions
});


@override $GithubRepoOwnerDtoCopyWith<$Res>? get owner;@override $GithubPermissionsDtoCopyWith<$Res>? get permissions;

}
/// @nodoc
class __$GithubRepoDtoCopyWithImpl<$Res>
    implements _$GithubRepoDtoCopyWith<$Res> {
  __$GithubRepoDtoCopyWithImpl(this._self, this._then);

  final _GithubRepoDto _self;
  final $Res Function(_GithubRepoDto) _then;

/// Create a copy of GithubRepoDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? fullName = null,Object? description = null,Object? private = null,Object? fork = null,Object? archived = null,Object? defaultBranch = null,Object? language = null,Object? stars = null,Object? forks = null,Object? openIssues = null,Object? size = null,Object? htmlUrl = null,Object? cloneUrl = null,Object? sshUrl = null,Object? homepage = null,Object? updatedAt = freezed,Object? pushedAt = freezed,Object? owner = freezed,Object? permissions = freezed,}) {
  return _then(_GithubRepoDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,private: null == private ? _self.private : private // ignore: cast_nullable_to_non_nullable
as bool,fork: null == fork ? _self.fork : fork // ignore: cast_nullable_to_non_nullable
as bool,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,defaultBranch: null == defaultBranch ? _self.defaultBranch : defaultBranch // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,forks: null == forks ? _self.forks : forks // ignore: cast_nullable_to_non_nullable
as int,openIssues: null == openIssues ? _self.openIssues : openIssues // ignore: cast_nullable_to_non_nullable
as int,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,cloneUrl: null == cloneUrl ? _self.cloneUrl : cloneUrl // ignore: cast_nullable_to_non_nullable
as String,sshUrl: null == sshUrl ? _self.sshUrl : sshUrl // ignore: cast_nullable_to_non_nullable
as String,homepage: null == homepage ? _self.homepage : homepage // ignore: cast_nullable_to_non_nullable
as String,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String?,pushedAt: freezed == pushedAt ? _self.pushedAt : pushedAt // ignore: cast_nullable_to_non_nullable
as String?,owner: freezed == owner ? _self.owner : owner // ignore: cast_nullable_to_non_nullable
as GithubRepoOwnerDto?,permissions: freezed == permissions ? _self.permissions : permissions // ignore: cast_nullable_to_non_nullable
as GithubPermissionsDto?,
  ));
}

/// Create a copy of GithubRepoDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubRepoOwnerDtoCopyWith<$Res>? get owner {
    if (_self.owner == null) {
    return null;
  }

  return $GithubRepoOwnerDtoCopyWith<$Res>(_self.owner!, (value) {
    return _then(_self.copyWith(owner: value));
  });
}/// Create a copy of GithubRepoDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GithubPermissionsDtoCopyWith<$Res>? get permissions {
    if (_self.permissions == null) {
    return null;
  }

  return $GithubPermissionsDtoCopyWith<$Res>(_self.permissions!, (value) {
    return _then(_self.copyWith(permissions: value));
  });
}
}


/// @nodoc
mixin _$GithubRepoOwnerDto {

@JsonKey(fromJson: _asString) String get login;@JsonKey(name: 'avatar_url', fromJson: _asString) String get avatarUrl;
/// Create a copy of GithubRepoOwnerDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubRepoOwnerDtoCopyWith<GithubRepoOwnerDto> get copyWith => _$GithubRepoOwnerDtoCopyWithImpl<GithubRepoOwnerDto>(this as GithubRepoOwnerDto, _$identity);

  /// Serializes this GithubRepoOwnerDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubRepoOwnerDto&&(identical(other.login, login) || other.login == login)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,login,avatarUrl);

@override
String toString() {
  return 'GithubRepoOwnerDto(login: $login, avatarUrl: $avatarUrl)';
}


}

/// @nodoc
abstract mixin class $GithubRepoOwnerDtoCopyWith<$Res>  {
  factory $GithubRepoOwnerDtoCopyWith(GithubRepoOwnerDto value, $Res Function(GithubRepoOwnerDto) _then) = _$GithubRepoOwnerDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _asString) String login,@JsonKey(name: 'avatar_url', fromJson: _asString) String avatarUrl
});




}
/// @nodoc
class _$GithubRepoOwnerDtoCopyWithImpl<$Res>
    implements $GithubRepoOwnerDtoCopyWith<$Res> {
  _$GithubRepoOwnerDtoCopyWithImpl(this._self, this._then);

  final GithubRepoOwnerDto _self;
  final $Res Function(GithubRepoOwnerDto) _then;

/// Create a copy of GithubRepoOwnerDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? login = null,Object? avatarUrl = null,}) {
  return _then(_self.copyWith(
login: null == login ? _self.login : login // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: null == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubRepoOwnerDto].
extension GithubRepoOwnerDtoPatterns on GithubRepoOwnerDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubRepoOwnerDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubRepoOwnerDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubRepoOwnerDto value)  $default,){
final _that = this;
switch (_that) {
case _GithubRepoOwnerDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubRepoOwnerDto value)?  $default,){
final _that = this;
switch (_that) {
case _GithubRepoOwnerDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String login, @JsonKey(name: 'avatar_url', fromJson: _asString)  String avatarUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubRepoOwnerDto() when $default != null:
return $default(_that.login,_that.avatarUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asString)  String login, @JsonKey(name: 'avatar_url', fromJson: _asString)  String avatarUrl)  $default,) {final _that = this;
switch (_that) {
case _GithubRepoOwnerDto():
return $default(_that.login,_that.avatarUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _asString)  String login, @JsonKey(name: 'avatar_url', fromJson: _asString)  String avatarUrl)?  $default,) {final _that = this;
switch (_that) {
case _GithubRepoOwnerDto() when $default != null:
return $default(_that.login,_that.avatarUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubRepoOwnerDto implements GithubRepoOwnerDto {
  const _GithubRepoOwnerDto({@JsonKey(fromJson: _asString) this.login = '', @JsonKey(name: 'avatar_url', fromJson: _asString) this.avatarUrl = ''});
  factory _GithubRepoOwnerDto.fromJson(Map<String, dynamic> json) => _$GithubRepoOwnerDtoFromJson(json);

@override@JsonKey(fromJson: _asString) final  String login;
@override@JsonKey(name: 'avatar_url', fromJson: _asString) final  String avatarUrl;

/// Create a copy of GithubRepoOwnerDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubRepoOwnerDtoCopyWith<_GithubRepoOwnerDto> get copyWith => __$GithubRepoOwnerDtoCopyWithImpl<_GithubRepoOwnerDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubRepoOwnerDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubRepoOwnerDto&&(identical(other.login, login) || other.login == login)&&(identical(other.avatarUrl, avatarUrl) || other.avatarUrl == avatarUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,login,avatarUrl);

@override
String toString() {
  return 'GithubRepoOwnerDto(login: $login, avatarUrl: $avatarUrl)';
}


}

/// @nodoc
abstract mixin class _$GithubRepoOwnerDtoCopyWith<$Res> implements $GithubRepoOwnerDtoCopyWith<$Res> {
  factory _$GithubRepoOwnerDtoCopyWith(_GithubRepoOwnerDto value, $Res Function(_GithubRepoOwnerDto) _then) = __$GithubRepoOwnerDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _asString) String login,@JsonKey(name: 'avatar_url', fromJson: _asString) String avatarUrl
});




}
/// @nodoc
class __$GithubRepoOwnerDtoCopyWithImpl<$Res>
    implements _$GithubRepoOwnerDtoCopyWith<$Res> {
  __$GithubRepoOwnerDtoCopyWithImpl(this._self, this._then);

  final _GithubRepoOwnerDto _self;
  final $Res Function(_GithubRepoOwnerDto) _then;

/// Create a copy of GithubRepoOwnerDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? login = null,Object? avatarUrl = null,}) {
  return _then(_GithubRepoOwnerDto(
login: null == login ? _self.login : login // ignore: cast_nullable_to_non_nullable
as String,avatarUrl: null == avatarUrl ? _self.avatarUrl : avatarUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$GithubPermissionsDto {

@JsonKey(fromJson: _asBool) bool get admin;@JsonKey(fromJson: _asBool) bool get push;@JsonKey(fromJson: _asBool) bool get pull;
/// Create a copy of GithubPermissionsDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubPermissionsDtoCopyWith<GithubPermissionsDto> get copyWith => _$GithubPermissionsDtoCopyWithImpl<GithubPermissionsDto>(this as GithubPermissionsDto, _$identity);

  /// Serializes this GithubPermissionsDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubPermissionsDto&&(identical(other.admin, admin) || other.admin == admin)&&(identical(other.push, push) || other.push == push)&&(identical(other.pull, pull) || other.pull == pull));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,admin,push,pull);

@override
String toString() {
  return 'GithubPermissionsDto(admin: $admin, push: $push, pull: $pull)';
}


}

/// @nodoc
abstract mixin class $GithubPermissionsDtoCopyWith<$Res>  {
  factory $GithubPermissionsDtoCopyWith(GithubPermissionsDto value, $Res Function(GithubPermissionsDto) _then) = _$GithubPermissionsDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: _asBool) bool admin,@JsonKey(fromJson: _asBool) bool push,@JsonKey(fromJson: _asBool) bool pull
});




}
/// @nodoc
class _$GithubPermissionsDtoCopyWithImpl<$Res>
    implements $GithubPermissionsDtoCopyWith<$Res> {
  _$GithubPermissionsDtoCopyWithImpl(this._self, this._then);

  final GithubPermissionsDto _self;
  final $Res Function(GithubPermissionsDto) _then;

/// Create a copy of GithubPermissionsDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? admin = null,Object? push = null,Object? pull = null,}) {
  return _then(_self.copyWith(
admin: null == admin ? _self.admin : admin // ignore: cast_nullable_to_non_nullable
as bool,push: null == push ? _self.push : push // ignore: cast_nullable_to_non_nullable
as bool,pull: null == pull ? _self.pull : pull // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubPermissionsDto].
extension GithubPermissionsDtoPatterns on GithubPermissionsDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubPermissionsDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubPermissionsDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubPermissionsDto value)  $default,){
final _that = this;
switch (_that) {
case _GithubPermissionsDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubPermissionsDto value)?  $default,){
final _that = this;
switch (_that) {
case _GithubPermissionsDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asBool)  bool admin, @JsonKey(fromJson: _asBool)  bool push, @JsonKey(fromJson: _asBool)  bool pull)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubPermissionsDto() when $default != null:
return $default(_that.admin,_that.push,_that.pull);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: _asBool)  bool admin, @JsonKey(fromJson: _asBool)  bool push, @JsonKey(fromJson: _asBool)  bool pull)  $default,) {final _that = this;
switch (_that) {
case _GithubPermissionsDto():
return $default(_that.admin,_that.push,_that.pull);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: _asBool)  bool admin, @JsonKey(fromJson: _asBool)  bool push, @JsonKey(fromJson: _asBool)  bool pull)?  $default,) {final _that = this;
switch (_that) {
case _GithubPermissionsDto() when $default != null:
return $default(_that.admin,_that.push,_that.pull);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubPermissionsDto implements GithubPermissionsDto {
  const _GithubPermissionsDto({@JsonKey(fromJson: _asBool) this.admin = false, @JsonKey(fromJson: _asBool) this.push = false, @JsonKey(fromJson: _asBool) this.pull = false});
  factory _GithubPermissionsDto.fromJson(Map<String, dynamic> json) => _$GithubPermissionsDtoFromJson(json);

@override@JsonKey(fromJson: _asBool) final  bool admin;
@override@JsonKey(fromJson: _asBool) final  bool push;
@override@JsonKey(fromJson: _asBool) final  bool pull;

/// Create a copy of GithubPermissionsDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubPermissionsDtoCopyWith<_GithubPermissionsDto> get copyWith => __$GithubPermissionsDtoCopyWithImpl<_GithubPermissionsDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubPermissionsDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubPermissionsDto&&(identical(other.admin, admin) || other.admin == admin)&&(identical(other.push, push) || other.push == push)&&(identical(other.pull, pull) || other.pull == pull));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,admin,push,pull);

@override
String toString() {
  return 'GithubPermissionsDto(admin: $admin, push: $push, pull: $pull)';
}


}

/// @nodoc
abstract mixin class _$GithubPermissionsDtoCopyWith<$Res> implements $GithubPermissionsDtoCopyWith<$Res> {
  factory _$GithubPermissionsDtoCopyWith(_GithubPermissionsDto value, $Res Function(_GithubPermissionsDto) _then) = __$GithubPermissionsDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: _asBool) bool admin,@JsonKey(fromJson: _asBool) bool push,@JsonKey(fromJson: _asBool) bool pull
});




}
/// @nodoc
class __$GithubPermissionsDtoCopyWithImpl<$Res>
    implements _$GithubPermissionsDtoCopyWith<$Res> {
  __$GithubPermissionsDtoCopyWithImpl(this._self, this._then);

  final _GithubPermissionsDto _self;
  final $Res Function(_GithubPermissionsDto) _then;

/// Create a copy of GithubPermissionsDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? admin = null,Object? push = null,Object? pull = null,}) {
  return _then(_GithubPermissionsDto(
admin: null == admin ? _self.admin : admin // ignore: cast_nullable_to_non_nullable
as bool,push: null == push ? _self.push : push // ignore: cast_nullable_to_non_nullable
as bool,pull: null == pull ? _self.pull : pull // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$GithubSearchDto {

@JsonKey(name: 'total_count', fromJson: _asInt) int get totalCount; List<GithubRepoDto> get items;
/// Create a copy of GithubSearchDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubSearchDtoCopyWith<GithubSearchDto> get copyWith => _$GithubSearchDtoCopyWithImpl<GithubSearchDto>(this as GithubSearchDto, _$identity);

  /// Serializes this GithubSearchDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubSearchDto&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,totalCount,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'GithubSearchDto(totalCount: $totalCount, items: $items)';
}


}

/// @nodoc
abstract mixin class $GithubSearchDtoCopyWith<$Res>  {
  factory $GithubSearchDtoCopyWith(GithubSearchDto value, $Res Function(GithubSearchDto) _then) = _$GithubSearchDtoCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'total_count', fromJson: _asInt) int totalCount, List<GithubRepoDto> items
});




}
/// @nodoc
class _$GithubSearchDtoCopyWithImpl<$Res>
    implements $GithubSearchDtoCopyWith<$Res> {
  _$GithubSearchDtoCopyWithImpl(this._self, this._then);

  final GithubSearchDto _self;
  final $Res Function(GithubSearchDto) _then;

/// Create a copy of GithubSearchDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalCount = null,Object? items = null,}) {
  return _then(_self.copyWith(
totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<GithubRepoDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubSearchDto].
extension GithubSearchDtoPatterns on GithubSearchDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubSearchDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubSearchDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubSearchDto value)  $default,){
final _that = this;
switch (_that) {
case _GithubSearchDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubSearchDto value)?  $default,){
final _that = this;
switch (_that) {
case _GithubSearchDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'total_count', fromJson: _asInt)  int totalCount,  List<GithubRepoDto> items)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubSearchDto() when $default != null:
return $default(_that.totalCount,_that.items);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'total_count', fromJson: _asInt)  int totalCount,  List<GithubRepoDto> items)  $default,) {final _that = this;
switch (_that) {
case _GithubSearchDto():
return $default(_that.totalCount,_that.items);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'total_count', fromJson: _asInt)  int totalCount,  List<GithubRepoDto> items)?  $default,) {final _that = this;
switch (_that) {
case _GithubSearchDto() when $default != null:
return $default(_that.totalCount,_that.items);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GithubSearchDto extends GithubSearchDto {
  const _GithubSearchDto({@JsonKey(name: 'total_count', fromJson: _asInt) this.totalCount = 0, this.items = const <GithubRepoDto>[]}): super._();
  factory _GithubSearchDto.fromJson(Map<String, dynamic> json) => _$GithubSearchDtoFromJson(json);

@override@JsonKey(name: 'total_count', fromJson: _asInt) final  int totalCount;
@override@JsonKey() final  List<GithubRepoDto> items;

/// Create a copy of GithubSearchDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubSearchDtoCopyWith<_GithubSearchDto> get copyWith => __$GithubSearchDtoCopyWithImpl<_GithubSearchDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GithubSearchDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubSearchDto&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&const DeepCollectionEquality().equals(other.items, items));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,totalCount,const DeepCollectionEquality().hash(items));

@override
String toString() {
  return 'GithubSearchDto(totalCount: $totalCount, items: $items)';
}


}

/// @nodoc
abstract mixin class _$GithubSearchDtoCopyWith<$Res> implements $GithubSearchDtoCopyWith<$Res> {
  factory _$GithubSearchDtoCopyWith(_GithubSearchDto value, $Res Function(_GithubSearchDto) _then) = __$GithubSearchDtoCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'total_count', fromJson: _asInt) int totalCount, List<GithubRepoDto> items
});




}
/// @nodoc
class __$GithubSearchDtoCopyWithImpl<$Res>
    implements _$GithubSearchDtoCopyWith<$Res> {
  __$GithubSearchDtoCopyWithImpl(this._self, this._then);

  final _GithubSearchDto _self;
  final $Res Function(_GithubSearchDto) _then;

/// Create a copy of GithubSearchDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalCount = null,Object? items = null,}) {
  return _then(_GithubSearchDto(
totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<GithubRepoDto>,
  ));
}


}

// dart format on
