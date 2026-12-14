// ignore_for_file: prefer_initializing_formals
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:Aisupass/features/github/data/datasources/github_error_mapper.dart';
import 'package:Aisupass/features/github/data/models/github_branch_dto.dart';
import 'package:Aisupass/features/github/data/models/github_commit_dto.dart';
import 'package:Aisupass/features/github/data/models/github_content_dto.dart';
import 'package:Aisupass/features/github/data/models/github_repo_dto.dart';
import 'package:Aisupass/features/github/data/models/github_user_dto.dart';
import 'package:Aisupass/features/github/data/models/github_write_response_dto.dart';
import 'package:Aisupass/features/github/domain/enums/github_repo_sort.dart';
import 'package:Aisupass/features/github/domain/enums/github_visibility.dart';
import 'package:Aisupass/features/github/domain/exceptions/github_exception.dart';
import 'package:Aisupass/features/github/domain/enums/github_failure.dart';
import 'package:Aisupass/features/github/domain/models/github_account.dart';
import 'package:Aisupass/features/github/domain/models/github_branch.dart';
import 'package:Aisupass/features/github/domain/models/github_commit.dart';
import 'package:Aisupass/features/github/domain/models/github_content.dart';
import 'package:Aisupass/features/github/domain/models/github_file_change.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_draft.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_page.dart';
import 'package:dio/dio.dart';

/// GitHub REST API v3 数据源。
///
/// 只做 HTTP 与结构映射；分页、错误归类与界面状态分别由上层处理。
/// token 为空时请求会得到 401，由 [mapGithubError] 转成未授权失败。
class GithubApiDatasource {
  const GithubApiDatasource({required Dio dio, required String token})
    : _dio = dio,
      _token = token;

  final Dio _dio;
  final String _token;

  /// GitHub 要求带版本头，避免接口升级后行为漂移。
  static const String apiVersion = '2022-11-28';

  static const int defaultPageSize = 30;

  Options get _options => Options(
    headers: <String, dynamic>{
      'Authorization': 'Bearer $_token',
      'Accept': 'application/vnd.github+json',
      'X-GitHub-Api-Version': apiVersion,
    },
  );

  /// 校验 token 并读取当前账号。
  Future<GithubAccount> fetchAccount() async {
    final Map<String, dynamic> json = _asMap(
      (await _get('/user')).data,
      'GET /user',
    );
    return GithubUserDto.fromJson(json).toEntity();
  }

  /// 当前账号可见的仓库，按 [sort] 排序。
  Future<GithubRepoPage> fetchRepos({
    required int page,
    required int perPage,
    required GithubVisibility visibility,
    required GithubRepoSort sort,
  }) async {
    final Response<dynamic> response = await _get(
      '/user/repos',
      queryParameters: <String, dynamic>{
        'affiliation': 'owner,collaborator,organization_member',
        'visibility': visibility.apiValue,
        'sort': sort.apiValue,
        'direction': sort == GithubRepoSort.fullName ? 'asc' : 'desc',
        'per_page': perPage,
        'page': page,
      },
    );
    final List<dynamic> items = _asList(response.data, 'GET /user/repos');
    final List<GithubRepo> repos = <GithubRepo>[
      for (final dynamic item in items)
        GithubRepoDto.fromJson(_asMap(item, 'GET /user/repos')).toEntity(),
    ];
    return GithubRepoPage(
      items: repos,
      page: page,
      hasMore: _hasNextPage(response.headers, repos.length, perPage),
    );
  }

  /// 在 [owner] 名下的仓库里搜索；Search API 的 `user:` 限定归属。
  Future<GithubRepoPage> searchRepos({
    required String query,
    required String owner,
    required GithubVisibility visibility,
    required int page,
    required int perPage,
  }) async {
    final List<String> qualifiers = <String>[
      if (query.trim().isNotEmpty) query.trim(),
      'user:$owner',
      if (visibility == GithubVisibility.private)
        'is:private'
      else if (visibility == GithubVisibility.public)
        'is:public',
    ];
    final String qualified = qualifiers.join(' ');
    final Response<dynamic> response = await _get(
      '/search/repositories',
      queryParameters: <String, dynamic>{
        'q': qualified,
        'sort': 'updated',
        'order': 'desc',
        'per_page': perPage,
        'page': page,
      },
    );
    final Map<String, dynamic> json = _asMap(
      response.data,
      'GET /search/repositories',
    );
    final GithubSearchDto dto = GithubSearchDto.fromJson(json);
    final List<GithubRepo> repos = <GithubRepo>[
      for (final GithubRepoDto item in dto.items) item.toEntity(),
    ];
    return GithubRepoPage(
      items: repos,
      page: page,
      hasMore: repos.length >= perPage && page * perPage < dto.totalCount,
    );
  }

  Future<GithubRepo> fetchRepo(String fullName) async {
    final Map<String, dynamic> json = _asMap(
      (await _get(_repoPath(fullName))).data,
      'GET ${_repoPath(fullName)}',
    );
    return GithubRepoDto.fromJson(json).toEntity();
  }

  Future<List<GithubBranch>> fetchBranches(String fullName) async {
    final String path = '${_repoPath(fullName)}/branches';
    final List<GithubBranch> branches = <GithubBranch>[];
    int page = 1;
    while (true) {
      final Response<dynamic> response = await _get(
        path,
        queryParameters: <String, dynamic>{'per_page': 100, 'page': page},
      );
      final List<dynamic> items = _asList(response.data, 'GET $path');
      branches.addAll(<GithubBranch>[
        for (final dynamic item in items)
          GithubBranchDto.fromJson(_asMap(item, 'GET branches')).toEntity(),
      ]);
      if (items.length < 100) break;
      page += 1;
    }
    return branches;
  }

  /// 递归文件树；[ref] 为空时读默认分支。
  ///
  /// Contents API 一次只给一层目录，聊天里的模型需要完整路径才能定位文件，
  /// 所以这里走 Git Trees API，一次拿到全仓库路径。
  Future<List<String>> fetchTree({
    required String fullName,
    String ref = '',
  }) async {
    final String target = ref.trim().isEmpty
        ? 'HEAD'
        : _encodeRef(ref.trim());
    final String path = '${_repoPath(fullName)}/git/trees/$target';
    final Map<String, dynamic> json = _asMap(
      (await _get(
        path,
        queryParameters: <String, dynamic>{'recursive': 1},
      )).data,
      'GET $path',
    );
    final List<dynamic> tree = _asList(json['tree'], 'GET git/trees');
    final List<String> paths = <String>[];
    for (final dynamic item in tree) {
      final Map<String, dynamic> node = _asMap(item, 'GET git/trees');
      final Object? nodePath = node['path'];
      if (nodePath is String && nodePath.isNotEmpty) paths.add(nodePath);
    }
    return paths;
  }

  /// 从 [from]（默认分支）建新分支；分支已存在时视为成功。
  Future<void> createBranch({
    required String fullName,
    required String branch,
    String from = '',
  }) async {
    final String source = from.trim().isEmpty
        ? (await fetchRepo(fullName)).defaultBranch
        : from.trim();
    final String refPath =
        '${_repoPath(fullName)}/git/ref/heads/${_encodeRef(source)}';
    final Map<String, dynamic> json = _asMap(
      (await _get(refPath)).data,
      'GET $refPath',
    );
    final Object? object = json['object'];
    final Object? sha = object is Map ? object['sha'] : null;
    if (sha is! String || sha.isEmpty) {
      throw const GithubException(
        GithubFailure.invalidResponse,
        message: 'Thiếu sha của nhánh nguồn',
      );
    }
    try {
      await _post(
        '${_repoPath(fullName)}/git/refs',
        body: <String, dynamic>{'ref': 'refs/heads/$branch', 'sha': sha},
      );
    } on GithubException catch (error) {
      // 422 "Reference already exists"：分支已存在，保持幂等。
      if (error.statusCode == 422 &&
          error.message.toLowerCase().contains('already exists')) {
        return;
      }
      rethrow;
    }
  }

  /// 建 PR；返回 html_url（GitHub 没给时为空串）。
  Future<String> createPullRequest({
    required String fullName,
    required String title,
    required String head,
    String base = '',
    String body = '',
  }) async {
    final String target = base.trim().isEmpty
        ? (await fetchRepo(fullName)).defaultBranch
        : base.trim();
    final Map<String, dynamic> json = _asMap(
      (await _post(
        '${_repoPath(fullName)}/pulls',
        body: <String, dynamic>{
          'title': title,
          'head': head,
          'base': target,
          'body': body,
        },
      )).data,
      'POST ${_repoPath(fullName)}/pulls',
    );
    final Object? url = json['html_url'];
    return url is String ? url : '';
  }

  Future<GithubDirectory> fetchDirectory({
    required String fullName,
    required String path,
    required String branch,
  }) async {
    final String apiPath = _contentsPath(fullName, path);
    final Response<dynamic> response = await _get(
      apiPath,
      queryParameters: branch.isEmpty ? null : <String, dynamic>{'ref': branch},
    );
    if (response.data is! List) {
      throw const GithubException(
        GithubFailure.invalidResponse,
        message: 'Đường dẫn không phải thư mục',
      );
    }
    final List<dynamic> items = _asList(response.data, 'GET contents');
    return GithubDirectory(
      path: path,
      branch: branch,
      entries: <GithubContentEntry>[
        for (final dynamic item in items)
          GithubContentDto.fromJson(_asMap(item, 'GET contents')).toEntry(),
      ],
    );
  }

  Future<GithubFile> fetchFile({
    required String fullName,
    required String path,
    required String branch,
  }) async {
    final String apiPath = _contentsPath(fullName, path);
    final Response<dynamic> response = await _get(
      apiPath,
      queryParameters: branch.isEmpty ? null : <String, dynamic>{'ref': branch},
    );
    if (response.data is! Map) {
      throw const GithubException(
        GithubFailure.invalidResponse,
        message: 'Đường dẫn không phải tệp',
      );
    }
    return GithubContentDto.fromJson(_asMap(response.data, 'GET contents'))
        .toFile();
  }

  /// 文件窗口读取的上限：单次请求最多 64 KiB，调用方通常只要 12 KiB。
  static const int maxSliceBytes = 64 * 1024;

  /// 读取文件的一个字节窗口，支持超过 1 MB 的文件。
  ///
  /// Contents API 对大于 1 MB 的文件只回元数据，不回正文；这里用同一个
  /// endpoint 的 raw 媒体类型配 HTTP Range，只下载窗口内的字节。返回的
  /// [GithubFileSlice.nextOffset] 可以直接作为下一次请求的 `offset`。
  Future<GithubFileSlice> fetchFileSlice({
    required String fullName,
    required String path,
    required String branch,
    int offset = 0,
    int maxBytes = 12000,
  }) async {
    if (offset < 0) {
      throw const GithubException(
        GithubFailure.validation,
        message: 'offset không được âm',
      );
    }
    final int limit = maxBytes.clamp(512, maxSliceBytes);
    final GithubFile file = await fetchFile(
      fullName: fullName,
      path: path,
      branch: branch,
    );

    if (file.isBinary) {
      return GithubFileSlice(
        path: file.path,
        sha: file.sha,
        size: file.size,
        offset: 0,
        nextOffset: file.size,
        text: null,
        isBinary: true,
        eof: true,
        downloadUrl: file.downloadUrl,
      );
    }

    // 小文件已经随 Contents API 一起回来了：直接在内存里切，不再发请求。
    if (file.text != null) {
      final Uint8List all = Uint8List.fromList(utf8.encode(file.text!));
      final int total = all.length;
      final int start = offset.clamp(0, total);
      if (start >= total) {
        return _emptySlice(file, total);
      }
      final int end = math.min(start + limit, total);
      return _window(
        raw: Uint8List.sublistView(all, start, end),
        start: start,
        total: total,
        file: file,
      );
    }

    final int total = file.size;
    if (total <= 0) return _emptySlice(file, 0);
    final int start = offset.clamp(0, total);
    if (start >= total) return _emptySlice(file, total);
    final int end = math.min(start + limit, total) - 1;
    final Uint8List raw = await _fetchFileRange(
      fullName: fullName,
      path: path,
      branch: branch,
      start: start,
      end: end,
    );
    return _window(raw: raw, start: start, total: total, file: file);
  }

  Future<GithubFile> fetchReadme({
    required String fullName,
    required String branch,
  }) async {
    final Response<dynamic> response = await _get(
      '${_repoPath(fullName)}/readme',
      queryParameters: branch.isEmpty ? null : <String, dynamic>{'ref': branch},
    );
    return GithubContentDto.fromJson(_asMap(response.data, 'GET readme'))
        .toFile();
  }

  Future<List<GithubCommit>> fetchCommits({
    required String fullName,
    required String branch,
    required String path,
    required int page,
    int perPage = 30,
  }) async {
    final Map<String, dynamic> query = <String, dynamic>{
      'per_page': perPage,
      'page': page,
    };
    if (branch.isNotEmpty) query['sha'] = branch;
    if (path.isNotEmpty) query['path'] = path;
    final Response<dynamic> response = await _get(
      '${_repoPath(fullName)}/commits',
      queryParameters: query,
    );
    final List<dynamic> items = _asList(
      response.data,
      'GET ${_repoPath(fullName)}/commits',
    );
    return <GithubCommit>[
      for (final dynamic item in items)
        GithubCommitDto.fromJson(_asMap(item, 'GET commits')).toEntity(),
    ];
  }

  Future<GithubRepo> createRepo(GithubRepoDraft draft) async {
    final Map<String, dynamic> body = <String, dynamic>{
      'name': draft.name.trim(),
      'description': draft.description.trim(),
      'private': draft.isPrivate,
      'auto_init': draft.autoInit,
    };
    final Map<String, dynamic> json = _asMap(
      (await _post('/user/repos', body: body)).data,
      'POST /user/repos',
    );
    return GithubRepoDto.fromJson(json).toEntity();
  }

  Future<GithubRepo> updateRepo({
    required String fullName,
    required GithubRepoUpdate update,
  }) async {
    final Map<String, dynamic> json = _asMap(
      (await _patch(
        _repoPath(fullName),
        body: <String, dynamic>{
          'description': update.description.trim(),
          'homepage': update.homepage.trim(),
          'private': update.isPrivate,
          'archived': update.archived,
        },
      )).data,
      'PATCH ${_repoPath(fullName)}',
    );
    return GithubRepoDto.fromJson(json).toEntity();
  }

  Future<void> deleteRepo(String fullName) async {
    await _delete(_repoPath(fullName));
  }

  Future<GithubFileCommit> saveFile(GithubFileChange change) async {
    final Map<String, dynamic> body = <String, dynamic>{
      'message': change.message.trim(),
      'content': base64Encode(utf8.encode(change.content)),
      if (change.branch.isNotEmpty) 'branch': change.branch,
      if (change.sha != null && change.sha!.isNotEmpty) 'sha': change.sha,
    };
    final Map<String, dynamic> json = _asMap(
      (await _put(
        _contentsPath(change.fullName, change.path),
        body: body,
      )).data,
      'PUT contents',
    );
    return GithubWriteResponseDto.fromJson(json).toEntity();
  }

  Future<GithubFileCommit> deleteFile(GithubFileDeletion deletion) async {
    final Map<String, dynamic> body = <String, dynamic>{
      'message': deletion.message.trim(),
      'sha': deletion.sha,
      if (deletion.branch.isNotEmpty) 'branch': deletion.branch,
    };
    final Map<String, dynamic> json = _asMap(
      (await _delete(
        _contentsPath(deletion.fullName, deletion.path),
        body: body,
      )).data,
      'DELETE contents',
    );
    return GithubWriteResponseDto.fromJson(json).toEntity();
  }

  Future<Response<dynamic>> _get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) => _send(
    () => _dio.get<dynamic>(
      path,
      queryParameters: queryParameters,
      options: _options,
    ),
  );

  Future<Response<dynamic>> _post(
    String path, {
    required Map<String, dynamic> body,
  }) => _send(() => _dio.post<dynamic>(path, data: body, options: _options));

  Future<Response<dynamic>> _put(
    String path, {
    required Map<String, dynamic> body,
  }) => _send(() => _dio.put<dynamic>(path, data: body, options: _options));

  Future<Response<dynamic>> _patch(
    String path, {
    required Map<String, dynamic> body,
  }) => _send(() => _dio.patch<dynamic>(path, data: body, options: _options));

  Future<Response<dynamic>> _delete(
    String path, {
    Map<String, dynamic>? body,
  }) => _send(() => _dio.delete<dynamic>(path, data: body, options: _options));

  GithubFileSlice _emptySlice(GithubFile file, int size) => GithubFileSlice(
    path: file.path,
    sha: file.sha,
    size: size,
    offset: size,
    nextOffset: size,
    text: '',
    eof: true,
    downloadUrl: file.downloadUrl,
  );

  /// 把一段原始字节切到行边界，生成返回给模型的窗口。
  GithubFileSlice _window({
    required Uint8List raw,
    required int start,
    required int total,
    required GithubFile file,
  }) {
    if (raw.isEmpty) return _emptySlice(file, total);
    if (raw.contains(0)) {
      return GithubFileSlice(
        path: file.path,
        sha: file.sha,
        size: total,
        offset: start,
        nextOffset: total,
        text: null,
        isBinary: true,
        eof: true,
        downloadUrl: file.downloadUrl,
      );
    }

    int end = raw.length;
    final bool reachesEnd = start + raw.length >= total;
    if (!reachesEnd) {
      // 末行可能被窗口裁断：留到下一次，避免模型把半行当成完整内容。
      // 起点不做行对齐：nextOffset 本身就是行边界，再丢首行会漏掉一整行。
      final int lastNewline = raw.lastIndexOf(0x0A);
      if (lastNewline >= 0) end = lastNewline + 1;
      // 没有换行可用时也要退到完整 UTF-8 字符边界，否则半个字符会变成
      // replacement char，下一次 offset 还会落进字符中间。
      end = _utf8Boundary(raw, end);
    }

    final Uint8List bytes = Uint8List.sublistView(raw, 0, end);
    final int nextOffset = start + bytes.length;
    return GithubFileSlice(
      path: file.path,
      sha: file.sha,
      size: total,
      offset: start,
      nextOffset: nextOffset,
      text: utf8.decode(bytes, allowMalformed: true),
      eof: nextOffset >= total,
      downloadUrl: file.downloadUrl,
    );
  }

  /// 从 [end] 往回退到完整的 UTF-8 字符边界。
  ///
  /// 只在窗口没有到达文件末尾时调用；起点是已知边界，因此最多回退 4 字节。
  int _utf8Boundary(Uint8List raw, int end) {
    if (end <= 0) return end;
    int lead = end - 1;
    while (lead >= 0 &&
        end - lead <= 4 &&
        (raw[lead] & 0xC0) == 0x80) {
      lead -= 1;
    }
    if (lead < 0) return end;
    final int byte = raw[lead];
    final int need;
    if (byte < 0x80) {
      need = 1;
    } else if (byte >= 0xC2 && byte <= 0xDF) {
      need = 2;
    } else if (byte >= 0xE0 && byte <= 0xEF) {
      need = 3;
    } else if (byte >= 0xF0 && byte <= 0xF4) {
      need = 4;
    } else {
      // 非法 UTF-8：让 decoder 用 replacement char 处理，避免空窗口不前进。
      return end;
    }
    if (lead + need <= end) return end;
    // 窗口从字符中间开始时无法回退到 lead 之前；至少保证 offset 前进。
    return lead > 0 ? lead : end;
  }

  /// 只下载 [start]..[end] 的字节；GitHub 的 raw 媒体类型支持 Range。
  Future<Uint8List> _fetchFileRange({
    required String fullName,
    required String path,
    required String branch,
    required int start,
    required int end,
  }) async {
    final Response<dynamic> response = await _send(
      () => _dio.get<dynamic>(
        _contentsPath(fullName, path),
        queryParameters: branch.isEmpty ? null : <String, dynamic>{'ref': branch},
        options: Options(
          responseType: ResponseType.bytes,
          headers: <String, dynamic>{
            'Authorization': 'Bearer $_token',
            'Accept': 'application/vnd.github.raw',
            'X-GitHub-Api-Version': apiVersion,
            'Range': 'bytes=$start-$end',
          },
          validateStatus: (int? status) =>
              status == 200 || status == 206 || status == 416,
        ),
      ),
    );
    if (response.statusCode == 416) return Uint8List(0);

    final Object? data = response.data;
    if (data is! List<int>) {
      throw const GithubException(
        GithubFailure.invalidResponse,
        message: 'GET contents raw trả về dữ liệu không phải bytes',
      );
    }
    // 个别代理会忽略 Range 返回 200 + 整文件：在本地切出请求的窗口。
    if (response.statusCode == 200 && data.length > end - start + 1) {
      if (data.length <= start) return Uint8List(0);
      return Uint8List.fromList(
        data.sublist(start, math.min(end + 1, data.length)),
      );
    }
    return Uint8List.fromList(data);
  }

  Future<Response<dynamic>> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw mapGithubError(error);
    }
  }

  /// ref 可能带 `/`（feature/x），逐段编码后拼进 URL。
  String _encodeRef(String ref) =>
      ref.split('/').map(Uri.encodeComponent).join('/');

  String _repoPath(String fullName) {
    final List<String> parts = fullName.trim().split('/');
    if (parts.length != 2 || parts.any((String part) => part.isEmpty)) {
      throw const GithubException(
        GithubFailure.validation,
        message: 'Tên repository phải có dạng owner/repo',
      );
    }
    return '/repos/${Uri.encodeComponent(parts[0])}/${Uri.encodeComponent(parts[1])}';
  }

  String _contentsPath(String fullName, String path) {
    final String repo = _repoPath(fullName);
    final String trimmed = path.trim().replaceAll(RegExp(r'^/+|/+$'), '');
    if (trimmed.isEmpty) return '$repo/contents';
    final String encoded = trimmed
        .split('/')
        .map(Uri.encodeComponent)
        .join('/');
    return '$repo/contents/$encoded';
  }

  Map<String, dynamic> _asMap(Object? data, String label) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return data.cast<String, dynamic>();
    throw GithubException(
      GithubFailure.invalidResponse,
      message: '$label trả về dữ liệu không phải object',
    );
  }

  List<dynamic> _asList(Object? data, String label) {
    if (data is List) return data;
    throw GithubException(
      GithubFailure.invalidResponse,
      message: '$label trả về dữ liệu không phải danh sách',
    );
  }

  bool _hasNextPage(Headers headers, int itemCount, int perPage) {
    final String link = headers.value('link') ?? '';
    if (link.contains('rel="next"')) return true;
    return itemCount >= perPage;
  }
}
