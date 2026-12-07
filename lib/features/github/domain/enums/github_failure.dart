/// GitHub API 失败归类。
///
/// 数据层把 HTTP 状态、限流头与响应体归一化成这些类型，界面按类型给出
/// 可操作的提示，避免把 GitHub 的英文原始报错直接抛给用户。
enum GithubFailure {
  /// Token 缺失、格式不对或已失效（HTTP 401）。
  unauthorized,

  /// Token 有身份但没有这次操作需要的权限（HTTP 403）。
  forbidden,

  /// 仓库、分支或文件不存在（HTTP 404）。
  notFound,

  /// 触发 GitHub 的调用频率限制。
  rateLimited,

  /// 文件 sha 已变化，提交与远端冲突（HTTP 409）。
  conflict,

  /// GitHub 校验失败，例如仓库名重复、分支不存在（HTTP 422）。
  validation,

  /// 文件超过 Contents API 的 1 MB 上限。
  tooLarge,

  /// 连接超时、断网或证书失败。
  network,

  /// 响应结构与预期不符。
  invalidResponse,

  /// 其它未归类失败。
  unknown,
}
