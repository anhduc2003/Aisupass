/// 仓库列表的排序方式。
enum GithubRepoSort {
  updated('updated'),
  fullName('full_name'),
  created('created');

  const GithubRepoSort(this.apiValue);

  /// GitHub `/user/repos` 的 `sort` 取值。
  final String apiValue;
}
