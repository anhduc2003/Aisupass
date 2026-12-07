import 'package:Aisupass/core/network/network_exception.dart';
import 'package:Aisupass/features/github/data/datasources/github_error_mapper.dart';
import 'package:Aisupass/features/github/domain/enums/github_failure.dart';
import 'package:Aisupass/features/github/domain/exceptions/github_exception.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('401 is an authentication failure', () {
    final GithubException error = mapGithubError(
      _httpError(401, <String, dynamic>{'message': 'Bad credentials'}),
    );

    expect(error.failure, GithubFailure.unauthorized);
    expect(error.isUnauthorized, isTrue);
    expect(error.statusCode, 401);
  });

  test('403 with an exhausted quota is a rate limit with reset time', () {
    final GithubException error = mapGithubError(
      _httpError(
        403,
        <String, dynamic>{'message': 'API rate limit exceeded for 1.2.3.4.'},
        headers: <String, List<String>>{
          'x-ratelimit-remaining': <String>['0'],
          'x-ratelimit-reset': <String>['1790000000'],
        },
      ),
    );

    expect(error.failure, GithubFailure.rateLimited);
    expect(error.resetAt, isNotNull);
    expect(error.resetAt!.isAfter(DateTime(2026)), isTrue);
  });

  test('403 without rate limit is a permission failure', () {
    final GithubException error = mapGithubError(
      _httpError(403, <String, dynamic>{
        'message': 'Resource not accessible by personal access token',
      }),
    );

    expect(error.failure, GithubFailure.forbidden);
  });

  test('403 for a blob above 1 MB is reported as too large', () {
    final GithubException error = mapGithubError(
      _httpError(403, <String, dynamic>{
        'message': 'This API returns blobs up to 1 MB in size.',
      }),
    );

    expect(error.failure, GithubFailure.tooLarge);
  });

  test('409 is a conflict from a stale file sha', () {
    final GithubException error = mapGithubError(
      _httpError(409, <String, dynamic>{'message': 'sha does not match'}),
    );

    expect(error.failure, GithubFailure.conflict);
  });

  test('422 keeps GitHub field errors as details', () {
    final GithubException error = mapGithubError(
      _httpError(422, <String, dynamic>{
        'message': 'Validation Failed',
        'errors': <dynamic>[
          <String, dynamic>{
            'resource': 'Repository',
            'field': 'name',
            'code': 'custom',
            'message': 'name already exists on this account',
          },
        ],
      }),
    );

    expect(error.failure, GithubFailure.validation);
    expect(error.details, <String>['name already exists on this account']);
  });

  test('413 and 429 are classified without a body hint', () {
    expect(
      mapGithubError(
        _httpError(413, <String, dynamic>{'message': 'Payload Too Large'}),
      ).failure,
      GithubFailure.tooLarge,
    );
    expect(
      mapGithubError(
        _httpError(429, <String, dynamic>{'message': 'Too Many Requests'}),
      ).failure,
      GithubFailure.rateLimited,
    );
  });

  test('404 maps to not found', () {
    final GithubException error = mapGithubError(
      _httpError(404, <String, dynamic>{'message': 'Not Found'}),
    );

    expect(error.failure, GithubFailure.notFound);
  });

  test('transport failures map to network', () {
    final DioException timeout = DioException(
      requestOptions: RequestOptions(path: '/user'),
      type: DioExceptionType.connectionTimeout,
    );
    final DioException badFormat = DioException(
      requestOptions: RequestOptions(path: '/user'),
      error: const NetworkException(
        kind: NetworkErrorKind.badFormat,
        message: 'not json',
      ),
    );

    expect(mapGithubError(timeout).failure, GithubFailure.network);
    expect(mapGithubError(badFormat).failure, GithubFailure.invalidResponse);
  });
}

DioException _httpError(
  int statusCode,
  Map<String, dynamic> body, {
  Map<String, List<String>>? headers,
}) {
  final RequestOptions options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: statusCode,
      data: body,
      headers: headers == null ? null : Headers.fromMap(headers),
    ),
  );
}
