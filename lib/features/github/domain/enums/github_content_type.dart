/// Contents API 返回的条目类型。
enum GithubContentType {
  file,
  directory,
  symlink,
  submodule,
  unknown;

  /// 由接口的 `type` 字段解析，未知值一律归为 [unknown]。
  static GithubContentType fromApi(String value) => switch (value) {
    'file' => GithubContentType.file,
    'dir' => GithubContentType.directory,
    'symlink' => GithubContentType.symlink,
    'submodule' => GithubContentType.submodule,
    _ => GithubContentType.unknown,
  };

  /// 是否是可以展开的目录。
  bool get isDirectory => this == GithubContentType.directory;
}
