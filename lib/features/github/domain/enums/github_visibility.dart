/// 仓库列表的可见性筛选。
enum GithubVisibility {
  all('all'),
  public('public'),
  private('private');

  const GithubVisibility(this.apiValue);

  /// GitHub `/user/repos` 的 `visibility` 取值。
  final String apiValue;
}
