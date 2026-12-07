import 'package:Aisupass/core/network/network_exception.dart';
import 'package:Aisupass/features/github/domain/enums/github_failure.dart';
import 'package:Aisupass/features/github/domain/exceptions/github_exception.dart';
import 'package:dio/dio.dart';

/// 把 Dio 的失败归一化成 [GithubException]。
///
/// 判定顺序按 GitHub 的实际返回：先看状态码，再看限流响应头与报错文案，
/// 因为 403 既可能是权限不足，也可能是限流或文件超限。
GithubException mapGithubError(DioException error) {
  final Response<dynamic>? response = error.response;
  final int? statusCode = response?.statusCode;
  final Object? body = response?.data;
  final String message = _serverMessage(body);
  final List<String> details = _validationDetails(body);
  final DateTime? resetAt = _rateLimitReset(response?.headers);

  if (statusCode == null) {
    final Object? inner = error.error;
    if (inner is NetworkException) {
      return switch (inner.kind) {
        NetworkErrorKind.badFormat => GithubException(
          GithubFailure.invalidResponse,
          message: inner.message,
        ),
        NetworkErrorKind.timeout ||
        NetworkErrorKind.connection ||
        NetworkErrorKind.cancelled => GithubException(
          GithubFailure.network,
          message: inner.message,
        ),
        _ => GithubException(GithubFailure.unknown, message: inner.message),
      };
    }
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout ||
      DioExceptionType.connectionError ||
      DioExceptionType.badCertificate ||
      DioExceptionType.cancel => GithubException(
        GithubFailure.network,
        message: error.message ?? '',
      ),
      _ => GithubException(GithubFailure.unknown, message: error.message ?? ''),
    };
  }

  if (statusCode == 401) {
    return GithubException(
      GithubFailure.unauthorized,
      message: message,
      statusCode: statusCode,
    );
  }
  if (statusCode == 403) {
    return _forbidden(message, statusCode, resetAt);
  }
  if (statusCode == 404) {
    return GithubException(
      GithubFailure.notFound,
      message: message,
      statusCode: statusCode,
    );
  }
  if (statusCode == 409) {
    return GithubException(
      GithubFailure.conflict,
      message: message,
      statusCode: statusCode,
    );
  }
  if (statusCode == 413) {
    return GithubException(
      GithubFailure.tooLarge,
      message: message,
      statusCode: statusCode,
    );
  }
  if (statusCode == 422) {
    return GithubException(
      GithubFailure.validation,
      message: message,
      statusCode: statusCode,
      details: details,
    );
  }
  if (statusCode == 429) {
    return GithubException(
      GithubFailure.rateLimited,
      message: message,
      statusCode: statusCode,
      resetAt: resetAt,
    );
  }
  return GithubException(
    GithubFailure.unknown,
    message: message,
    statusCode: statusCode,
  );
}

GithubException _forbidden(String message, int statusCode, DateTime? resetAt) {
  final String lower = message.toLowerCase();
  final bool rateLimited =
      resetAt != null ||
      lower.contains('rate limit') ||
      lower.contains('abuse detection');
  if (rateLimited) {
    return GithubException(
      GithubFailure.rateLimited,
      message: message,
      statusCode: statusCode,
      resetAt: resetAt,
    );
  }
  if (lower.contains('larger than 1 mb') ||
      lower.contains('up to 1 mb') ||
      lower.contains('too large')) {
    return GithubException(
      GithubFailure.tooLarge,
      message: message,
      statusCode: statusCode,
    );
  }
  return GithubException(
    GithubFailure.forbidden,
    message: message,
    statusCode: statusCode,
  );
}

String _serverMessage(Object? body) {
  if (body is Map) {
    final Object? message = body['message'];
    if (message is String && message.trim().isNotEmpty) return message.trim();
  }
  return '';
}

List<String> _validationDetails(Object? body) {
  if (body is! Map) return const <String>[];
  final Object? errors = body['errors'];
  if (errors is! List) return const <String>[];

  final List<String> details = <String>[];
  for (final Object? item in errors) {
    if (item is Map) {
      final Object? message = item['message'];
      if (message is String && message.trim().isNotEmpty) {
        details.add(message.trim());
        continue;
      }
      final Object? code = item['code'];
      if (code is String && code.trim().isNotEmpty) details.add(code.trim());
    } else if (item is String && item.trim().isNotEmpty) {
      details.add(item.trim());
    }
  }
  return details;
}

DateTime? _rateLimitReset(Headers? headers) {
  if (headers == null) return null;

  final String remaining = headers.value('x-ratelimit-remaining') ?? '';
  final String reset = headers.value('x-ratelimit-reset') ?? '';
  final int? resetSeconds = int.tryParse(reset);
  if (remaining == '0' && resetSeconds != null && resetSeconds > 0) {
    return DateTime.fromMillisecondsSinceEpoch(
      resetSeconds * 1000,
      isUtc: true,
    ).toLocal();
  }

  final int? retryAfter = int.tryParse(headers.value('retry-after') ?? '');
  if (retryAfter != null && retryAfter > 0) {
    return DateTime.now().add(Duration(seconds: retryAfter));
  }
  return null;
}
