// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'github_content.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$GithubContentEntry {

 String get name; String get path; String get sha; int get size; GithubContentType get type; String get htmlUrl; String get downloadUrl;
/// Create a copy of GithubContentEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubContentEntryCopyWith<GithubContentEntry> get copyWith => _$GithubContentEntryCopyWithImpl<GithubContentEntry>(this as GithubContentEntry, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubContentEntry&&(identical(other.name, name) || other.name == name)&&(identical(other.path, path) || other.path == path)&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.size, size) || other.size == size)&&(identical(other.type, type) || other.type == type)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.downloadUrl, downloadUrl) || other.downloadUrl == downloadUrl));
}


@override
int get hashCode => Object.hash(runtimeType,name,path,sha,size,type,htmlUrl,downloadUrl);

@override
String toString() {
  return 'GithubContentEntry(name: $name, path: $path, sha: $sha, size: $size, type: $type, htmlUrl: $htmlUrl, downloadUrl: $downloadUrl)';
}


}

/// @nodoc
abstract mixin class $GithubContentEntryCopyWith<$Res>  {
  factory $GithubContentEntryCopyWith(GithubContentEntry value, $Res Function(GithubContentEntry) _then) = _$GithubContentEntryCopyWithImpl;
@useResult
$Res call({
 String name, String path, String sha, int size, GithubContentType type, String htmlUrl, String downloadUrl
});




}
/// @nodoc
class _$GithubContentEntryCopyWithImpl<$Res>
    implements $GithubContentEntryCopyWith<$Res> {
  _$GithubContentEntryCopyWithImpl(this._self, this._then);

  final GithubContentEntry _self;
  final $Res Function(GithubContentEntry) _then;

/// Create a copy of GithubContentEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? path = null,Object? sha = null,Object? size = null,Object? type = null,Object? htmlUrl = null,Object? downloadUrl = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as GithubContentType,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,downloadUrl: null == downloadUrl ? _self.downloadUrl : downloadUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubContentEntry].
extension GithubContentEntryPatterns on GithubContentEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubContentEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubContentEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubContentEntry value)  $default,){
final _that = this;
switch (_that) {
case _GithubContentEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubContentEntry value)?  $default,){
final _that = this;
switch (_that) {
case _GithubContentEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String path,  String sha,  int size,  GithubContentType type,  String htmlUrl,  String downloadUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubContentEntry() when $default != null:
return $default(_that.name,_that.path,_that.sha,_that.size,_that.type,_that.htmlUrl,_that.downloadUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String path,  String sha,  int size,  GithubContentType type,  String htmlUrl,  String downloadUrl)  $default,) {final _that = this;
switch (_that) {
case _GithubContentEntry():
return $default(_that.name,_that.path,_that.sha,_that.size,_that.type,_that.htmlUrl,_that.downloadUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String path,  String sha,  int size,  GithubContentType type,  String htmlUrl,  String downloadUrl)?  $default,) {final _that = this;
switch (_that) {
case _GithubContentEntry() when $default != null:
return $default(_that.name,_that.path,_that.sha,_that.size,_that.type,_that.htmlUrl,_that.downloadUrl);case _:
  return null;

}
}

}

/// @nodoc


class _GithubContentEntry extends GithubContentEntry {
  const _GithubContentEntry({required this.name, required this.path, this.sha = '', this.size = 0, this.type = GithubContentType.unknown, this.htmlUrl = '', this.downloadUrl = ''}): super._();
  

@override final  String name;
@override final  String path;
@override@JsonKey() final  String sha;
@override@JsonKey() final  int size;
@override@JsonKey() final  GithubContentType type;
@override@JsonKey() final  String htmlUrl;
@override@JsonKey() final  String downloadUrl;

/// Create a copy of GithubContentEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubContentEntryCopyWith<_GithubContentEntry> get copyWith => __$GithubContentEntryCopyWithImpl<_GithubContentEntry>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubContentEntry&&(identical(other.name, name) || other.name == name)&&(identical(other.path, path) || other.path == path)&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.size, size) || other.size == size)&&(identical(other.type, type) || other.type == type)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.downloadUrl, downloadUrl) || other.downloadUrl == downloadUrl));
}


@override
int get hashCode => Object.hash(runtimeType,name,path,sha,size,type,htmlUrl,downloadUrl);

@override
String toString() {
  return 'GithubContentEntry(name: $name, path: $path, sha: $sha, size: $size, type: $type, htmlUrl: $htmlUrl, downloadUrl: $downloadUrl)';
}


}

/// @nodoc
abstract mixin class _$GithubContentEntryCopyWith<$Res> implements $GithubContentEntryCopyWith<$Res> {
  factory _$GithubContentEntryCopyWith(_GithubContentEntry value, $Res Function(_GithubContentEntry) _then) = __$GithubContentEntryCopyWithImpl;
@override @useResult
$Res call({
 String name, String path, String sha, int size, GithubContentType type, String htmlUrl, String downloadUrl
});




}
/// @nodoc
class __$GithubContentEntryCopyWithImpl<$Res>
    implements _$GithubContentEntryCopyWith<$Res> {
  __$GithubContentEntryCopyWithImpl(this._self, this._then);

  final _GithubContentEntry _self;
  final $Res Function(_GithubContentEntry) _then;

/// Create a copy of GithubContentEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? path = null,Object? sha = null,Object? size = null,Object? type = null,Object? htmlUrl = null,Object? downloadUrl = null,}) {
  return _then(_GithubContentEntry(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as GithubContentType,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,downloadUrl: null == downloadUrl ? _self.downloadUrl : downloadUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$GithubDirectory {

 String get path; String get branch; List<GithubContentEntry> get entries;
/// Create a copy of GithubDirectory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubDirectoryCopyWith<GithubDirectory> get copyWith => _$GithubDirectoryCopyWithImpl<GithubDirectory>(this as GithubDirectory, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubDirectory&&(identical(other.path, path) || other.path == path)&&(identical(other.branch, branch) || other.branch == branch)&&const DeepCollectionEquality().equals(other.entries, entries));
}


@override
int get hashCode => Object.hash(runtimeType,path,branch,const DeepCollectionEquality().hash(entries));

@override
String toString() {
  return 'GithubDirectory(path: $path, branch: $branch, entries: $entries)';
}


}

/// @nodoc
abstract mixin class $GithubDirectoryCopyWith<$Res>  {
  factory $GithubDirectoryCopyWith(GithubDirectory value, $Res Function(GithubDirectory) _then) = _$GithubDirectoryCopyWithImpl;
@useResult
$Res call({
 String path, String branch, List<GithubContentEntry> entries
});




}
/// @nodoc
class _$GithubDirectoryCopyWithImpl<$Res>
    implements $GithubDirectoryCopyWith<$Res> {
  _$GithubDirectoryCopyWithImpl(this._self, this._then);

  final GithubDirectory _self;
  final $Res Function(GithubDirectory) _then;

/// Create a copy of GithubDirectory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? path = null,Object? branch = null,Object? entries = null,}) {
  return _then(_self.copyWith(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<GithubContentEntry>,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubDirectory].
extension GithubDirectoryPatterns on GithubDirectory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubDirectory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubDirectory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubDirectory value)  $default,){
final _that = this;
switch (_that) {
case _GithubDirectory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubDirectory value)?  $default,){
final _that = this;
switch (_that) {
case _GithubDirectory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String path,  String branch,  List<GithubContentEntry> entries)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubDirectory() when $default != null:
return $default(_that.path,_that.branch,_that.entries);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String path,  String branch,  List<GithubContentEntry> entries)  $default,) {final _that = this;
switch (_that) {
case _GithubDirectory():
return $default(_that.path,_that.branch,_that.entries);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String path,  String branch,  List<GithubContentEntry> entries)?  $default,) {final _that = this;
switch (_that) {
case _GithubDirectory() when $default != null:
return $default(_that.path,_that.branch,_that.entries);case _:
  return null;

}
}

}

/// @nodoc


class _GithubDirectory extends GithubDirectory {
  const _GithubDirectory({this.path = '', this.branch = '', this.entries = const <GithubContentEntry>[]}): super._();
  

@override@JsonKey() final  String path;
@override@JsonKey() final  String branch;
@override@JsonKey() final  List<GithubContentEntry> entries;

/// Create a copy of GithubDirectory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubDirectoryCopyWith<_GithubDirectory> get copyWith => __$GithubDirectoryCopyWithImpl<_GithubDirectory>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubDirectory&&(identical(other.path, path) || other.path == path)&&(identical(other.branch, branch) || other.branch == branch)&&const DeepCollectionEquality().equals(other.entries, entries));
}


@override
int get hashCode => Object.hash(runtimeType,path,branch,const DeepCollectionEquality().hash(entries));

@override
String toString() {
  return 'GithubDirectory(path: $path, branch: $branch, entries: $entries)';
}


}

/// @nodoc
abstract mixin class _$GithubDirectoryCopyWith<$Res> implements $GithubDirectoryCopyWith<$Res> {
  factory _$GithubDirectoryCopyWith(_GithubDirectory value, $Res Function(_GithubDirectory) _then) = __$GithubDirectoryCopyWithImpl;
@override @useResult
$Res call({
 String path, String branch, List<GithubContentEntry> entries
});




}
/// @nodoc
class __$GithubDirectoryCopyWithImpl<$Res>
    implements _$GithubDirectoryCopyWith<$Res> {
  __$GithubDirectoryCopyWithImpl(this._self, this._then);

  final _GithubDirectory _self;
  final $Res Function(_GithubDirectory) _then;

/// Create a copy of GithubDirectory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? path = null,Object? branch = null,Object? entries = null,}) {
  return _then(_GithubDirectory(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,branch: null == branch ? _self.branch : branch // ignore: cast_nullable_to_non_nullable
as String,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<GithubContentEntry>,
  ));
}


}

/// @nodoc
mixin _$GithubFile {

 String get path; String get name; String get sha; int get size; String? get text; bool get isBinary; bool get isTooLarge; String get htmlUrl; String get downloadUrl;
/// Create a copy of GithubFile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GithubFileCopyWith<GithubFile> get copyWith => _$GithubFileCopyWithImpl<GithubFile>(this as GithubFile, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GithubFile&&(identical(other.path, path) || other.path == path)&&(identical(other.name, name) || other.name == name)&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.size, size) || other.size == size)&&(identical(other.text, text) || other.text == text)&&(identical(other.isBinary, isBinary) || other.isBinary == isBinary)&&(identical(other.isTooLarge, isTooLarge) || other.isTooLarge == isTooLarge)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.downloadUrl, downloadUrl) || other.downloadUrl == downloadUrl));
}


@override
int get hashCode => Object.hash(runtimeType,path,name,sha,size,text,isBinary,isTooLarge,htmlUrl,downloadUrl);

@override
String toString() {
  return 'GithubFile(path: $path, name: $name, sha: $sha, size: $size, text: $text, isBinary: $isBinary, isTooLarge: $isTooLarge, htmlUrl: $htmlUrl, downloadUrl: $downloadUrl)';
}


}

/// @nodoc
abstract mixin class $GithubFileCopyWith<$Res>  {
  factory $GithubFileCopyWith(GithubFile value, $Res Function(GithubFile) _then) = _$GithubFileCopyWithImpl;
@useResult
$Res call({
 String path, String name, String sha, int size, String? text, bool isBinary, bool isTooLarge, String htmlUrl, String downloadUrl
});




}
/// @nodoc
class _$GithubFileCopyWithImpl<$Res>
    implements $GithubFileCopyWith<$Res> {
  _$GithubFileCopyWithImpl(this._self, this._then);

  final GithubFile _self;
  final $Res Function(GithubFile) _then;

/// Create a copy of GithubFile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? path = null,Object? name = null,Object? sha = null,Object? size = null,Object? text = freezed,Object? isBinary = null,Object? isTooLarge = null,Object? htmlUrl = null,Object? downloadUrl = null,}) {
  return _then(_self.copyWith(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,isBinary: null == isBinary ? _self.isBinary : isBinary // ignore: cast_nullable_to_non_nullable
as bool,isTooLarge: null == isTooLarge ? _self.isTooLarge : isTooLarge // ignore: cast_nullable_to_non_nullable
as bool,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,downloadUrl: null == downloadUrl ? _self.downloadUrl : downloadUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GithubFile].
extension GithubFilePatterns on GithubFile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GithubFile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GithubFile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GithubFile value)  $default,){
final _that = this;
switch (_that) {
case _GithubFile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GithubFile value)?  $default,){
final _that = this;
switch (_that) {
case _GithubFile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String path,  String name,  String sha,  int size,  String? text,  bool isBinary,  bool isTooLarge,  String htmlUrl,  String downloadUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GithubFile() when $default != null:
return $default(_that.path,_that.name,_that.sha,_that.size,_that.text,_that.isBinary,_that.isTooLarge,_that.htmlUrl,_that.downloadUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String path,  String name,  String sha,  int size,  String? text,  bool isBinary,  bool isTooLarge,  String htmlUrl,  String downloadUrl)  $default,) {final _that = this;
switch (_that) {
case _GithubFile():
return $default(_that.path,_that.name,_that.sha,_that.size,_that.text,_that.isBinary,_that.isTooLarge,_that.htmlUrl,_that.downloadUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String path,  String name,  String sha,  int size,  String? text,  bool isBinary,  bool isTooLarge,  String htmlUrl,  String downloadUrl)?  $default,) {final _that = this;
switch (_that) {
case _GithubFile() when $default != null:
return $default(_that.path,_that.name,_that.sha,_that.size,_that.text,_that.isBinary,_that.isTooLarge,_that.htmlUrl,_that.downloadUrl);case _:
  return null;

}
}

}

/// @nodoc


class _GithubFile extends GithubFile {
  const _GithubFile({required this.path, this.name = '', this.sha = '', this.size = 0, this.text, this.isBinary = false, this.isTooLarge = false, this.htmlUrl = '', this.downloadUrl = ''}): super._();
  

@override final  String path;
@override@JsonKey() final  String name;
@override@JsonKey() final  String sha;
@override@JsonKey() final  int size;
@override final  String? text;
@override@JsonKey() final  bool isBinary;
@override@JsonKey() final  bool isTooLarge;
@override@JsonKey() final  String htmlUrl;
@override@JsonKey() final  String downloadUrl;

/// Create a copy of GithubFile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GithubFileCopyWith<_GithubFile> get copyWith => __$GithubFileCopyWithImpl<_GithubFile>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GithubFile&&(identical(other.path, path) || other.path == path)&&(identical(other.name, name) || other.name == name)&&(identical(other.sha, sha) || other.sha == sha)&&(identical(other.size, size) || other.size == size)&&(identical(other.text, text) || other.text == text)&&(identical(other.isBinary, isBinary) || other.isBinary == isBinary)&&(identical(other.isTooLarge, isTooLarge) || other.isTooLarge == isTooLarge)&&(identical(other.htmlUrl, htmlUrl) || other.htmlUrl == htmlUrl)&&(identical(other.downloadUrl, downloadUrl) || other.downloadUrl == downloadUrl));
}


@override
int get hashCode => Object.hash(runtimeType,path,name,sha,size,text,isBinary,isTooLarge,htmlUrl,downloadUrl);

@override
String toString() {
  return 'GithubFile(path: $path, name: $name, sha: $sha, size: $size, text: $text, isBinary: $isBinary, isTooLarge: $isTooLarge, htmlUrl: $htmlUrl, downloadUrl: $downloadUrl)';
}


}

/// @nodoc
abstract mixin class _$GithubFileCopyWith<$Res> implements $GithubFileCopyWith<$Res> {
  factory _$GithubFileCopyWith(_GithubFile value, $Res Function(_GithubFile) _then) = __$GithubFileCopyWithImpl;
@override @useResult
$Res call({
 String path, String name, String sha, int size, String? text, bool isBinary, bool isTooLarge, String htmlUrl, String downloadUrl
});




}
/// @nodoc
class __$GithubFileCopyWithImpl<$Res>
    implements _$GithubFileCopyWith<$Res> {
  __$GithubFileCopyWithImpl(this._self, this._then);

  final _GithubFile _self;
  final $Res Function(_GithubFile) _then;

/// Create a copy of GithubFile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? path = null,Object? name = null,Object? sha = null,Object? size = null,Object? text = freezed,Object? isBinary = null,Object? isTooLarge = null,Object? htmlUrl = null,Object? downloadUrl = null,}) {
  return _then(_GithubFile(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sha: null == sha ? _self.sha : sha // ignore: cast_nullable_to_non_nullable
as String,size: null == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as int,text: freezed == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String?,isBinary: null == isBinary ? _self.isBinary : isBinary // ignore: cast_nullable_to_non_nullable
as bool,isTooLarge: null == isTooLarge ? _self.isTooLarge : isTooLarge // ignore: cast_nullable_to_non_nullable
as bool,htmlUrl: null == htmlUrl ? _self.htmlUrl : htmlUrl // ignore: cast_nullable_to_non_nullable
as String,downloadUrl: null == downloadUrl ? _self.downloadUrl : downloadUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
