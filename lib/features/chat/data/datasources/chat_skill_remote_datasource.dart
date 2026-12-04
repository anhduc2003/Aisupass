import 'package:Aisupass/features/chat/domain/skill_context.dart';
import 'package:dio/dio.dart';

/// 从链接导入 Markdown。
///
/// 只抓纯文本：GitHub 页面链接会被换成 raw 地址，避免把整页 HTML 存成技能。
class ChatSkillRemoteDatasource {
  ChatSkillRemoteDatasource({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 20),
              responseType: ResponseType.plain,
              headers: <String, String>{
                Headers.acceptHeader: 'text/plain, text/markdown, */*',
              },
            ),
          );

  final Dio _dio;

  /// 抓取链接内容；链接不合法时抛 [ArgumentError]，其余失败抛 [DioException]。
  Future<ChatSkillFetchResult> fetch(String url) async {
    final String? normalized = normalizeSkillSourceUrl(url);
    if (normalized == null) {
      throw ArgumentError.value(url, 'url', 'http(s) only');
    }

    final Response<String> response = await _dio.get<String>(normalized);
    final int status = response.statusCode ?? 0;
    if (status < 200 || status >= 300) {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: 'HTTP $status',
      );
    }
    final String body = response.data ?? '';
    return ChatSkillFetchResult(
      url: normalized,
      name: skillNameFromUrl(normalized),
      content: body,
    );
  }
}

/// 一次链接导入的结果：最终抓取的地址、推断出的名称与正文。
class ChatSkillFetchResult {
  const ChatSkillFetchResult({
    required this.url,
    required this.name,
    required this.content,
  });

  final String url;
  final String name;
  final String content;
}
