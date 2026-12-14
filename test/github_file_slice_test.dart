import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:Aisupass/features/github/data/datasources/github_api_datasource.dart';
import 'package:Aisupass/features/github/domain/models/github_content.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _Handler = ResponseBody Function(RequestOptions options);

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final _Handler handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body) => ResponseBody.fromString(
  jsonEncode(body),
  200,
  headers: <String, List<String>>{
    Headers.contentTypeHeader: <String>[Headers.jsonContentType],
  },
);

ResponseBody _bytes(List<int> body, {int status = 206}) =>
    ResponseBody.fromBytes(
      body,
      status,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>['application/vnd.github.raw'],
      },
    );

GithubApiDatasource _api(_FakeAdapter adapter) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.github.com'));
  dio.httpClientAdapter = adapter;
  return GithubApiDatasource(dio: dio, token: 'test-token');
}

String _smallFileJson() => jsonEncode(<String, dynamic>{
  'name': 'small.txt',
  'path': 'small.txt',
  'sha': 'small-sha',
  'size': 702,
  'type': 'file',
  'encoding': 'base64',
  'content': base64Encode(
    utf8.encode('${'x' * 300}\n${'y' * 300}\n${'z' * 100}'),
  ),
  'download_url': 'https://example.test/small.txt',
});

Map<String, dynamic> _largeFileJson(int size) => <String, dynamic>{
  'name': 'big.txt',
  'path': 'big.txt',
  'sha': 'big-sha',
  'size': size,
  'type': 'file',
  'encoding': 'none',
  'content': null,
  'download_url': 'https://example.test/big.txt',
};

void main() {
  test(
    'small files are sliced from the Contents API without a raw request',
    () async {
      final List<RequestOptions> requests = <RequestOptions>[];
      final GithubApiDatasource api = _api(
        _FakeAdapter((RequestOptions options) {
          requests.add(options);
          return _json(jsonDecode(_smallFileJson()));
        }),
      );

      final GithubFileSlice first = await api.fetchFileSlice(
        fullName: 'dugongzi/aisupass',
        path: 'small.txt',
        branch: 'master',
        maxBytes: 512,
      );
      expect(first.offset, 0);
      expect(first.nextOffset, 301);
      expect(first.text, endsWith('\n'));
      expect(first.eof, isFalse);
      expect(first.sha, 'small-sha');

      final GithubFileSlice second = await api.fetchFileSlice(
        fullName: 'dugongzi/aisupass',
        path: 'small.txt',
        branch: 'master',
        offset: first.nextOffset,
        maxBytes: 512,
      );
      expect(second.offset, 301);
      expect(second.text, '${'y' * 300}\n${'z' * 100}');
      expect(second.nextOffset, 702);
      expect(second.eof, isTrue);

      expect(requests, hasLength(2));
      expect(
        requests.every(
          (RequestOptions o) =>
              o.headers['Accept'] != 'application/vnd.github.raw',
        ),
        isTrue,
      );
    },
  );

  test('large files use the raw media type with byte ranges', () async {
    final String big = '${'x' * 300}\n${'y' * 300}\n${'z' * 100}';
    final List<String> ranges = <String>[];
    final GithubApiDatasource api = _api(
      _FakeAdapter((RequestOptions options) {
        if (options.headers['Accept'] == 'application/vnd.github.raw') {
          final String range = options.headers['Range'] as String;
          ranges.add(range);
          final RegExpMatch match = RegExp(r'bytes=(\d+)-(\d+)')
              .firstMatch(range)!;
          final int start = int.parse(match.group(1)!);
          final int end = int.parse(match.group(2)!);
          final List<int> bytes = utf8.encode(big);
          return _bytes(bytes.sublist(start, math.min(end + 1, bytes.length)));
        }
        return _json(_largeFileJson(utf8.encode(big).length));
      }),
    );

    final GithubFileSlice first = await api.fetchFileSlice(
      fullName: 'dugongzi/aisupass',
      path: 'big.txt',
      branch: 'master',
      maxBytes: 512,
    );
    expect(first.size, 702);
    expect(first.offset, 0);
    expect(first.nextOffset, 301);
    expect(first.text, endsWith('\n'));
    expect(first.text, startsWith('x'));
    expect(first.eof, isFalse);
    expect(first.sha, 'big-sha');

    final GithubFileSlice second = await api.fetchFileSlice(
      fullName: 'dugongzi/aisupass',
      path: 'big.txt',
      branch: 'master',
      offset: first.nextOffset,
      maxBytes: 512,
    );
    expect(second.offset, 301);
    expect(second.nextOffset, 702);
    expect(second.text, '${'y' * 300}\n${'z' * 100}');
    expect(second.eof, isTrue);

    expect(ranges, <String>['bytes=0-511', 'bytes=301-701']);
  });

  test('a window never splits a multi-byte UTF-8 character', () async {
    final String big = '${'a' * 511}é${'b' * 500}';
    final List<int> bytes = utf8.encode(big);
    final GithubApiDatasource api = _api(
      _FakeAdapter((RequestOptions options) {
        if (options.headers['Accept'] == 'application/vnd.github.raw') {
          final String range = options.headers['Range'] as String;
          final RegExpMatch match = RegExp(r'bytes=(\d+)-(\d+)')
              .firstMatch(range)!;
          final int start = int.parse(match.group(1)!);
          final int end = int.parse(match.group(2)!);
          return _bytes(bytes.sublist(start, math.min(end + 1, bytes.length)));
        }
        return _json(_largeFileJson(bytes.length));
      }),
    );

    final GithubFileSlice first = await api.fetchFileSlice(
      fullName: 'dugongzi/aisupass',
      path: 'utf8.txt',
      branch: 'master',
      maxBytes: 512,
    );
    expect(first.text, 'a' * 511);
    expect(first.nextOffset, 511);
    expect(first.eof, isFalse);

    final GithubFileSlice second = await api.fetchFileSlice(
      fullName: 'dugongzi/aisupass',
      path: 'utf8.txt',
      branch: 'master',
      offset: first.nextOffset,
      maxBytes: 512,
    );
    expect(second.text, startsWith('é'));
    expect(second.nextOffset, bytes.length);
    expect(second.eof, isTrue);
    expect('${first.text}${second.text}', isNot(contains('\uFFFD')));
  });

  test(
    'a server that ignores Range still yields the requested window',
    () async {
      final String big = 'a' * 1000;
      final GithubApiDatasource api = _api(
        _FakeAdapter((RequestOptions options) {
          if (options.headers['Accept'] == 'application/vnd.github.raw') {
            // 200 + full body: 模拟不支持 Range 的代理。
            return _bytes(utf8.encode(big), status: 200);
          }
          return _json(_largeFileJson(1000));
        }),
      );

      final GithubFileSlice slice = await api.fetchFileSlice(
        fullName: 'dugongzi/aisupass',
        path: 'big.txt',
        branch: 'master',
        offset: 400,
        maxBytes: 512,
      );
      expect(slice.offset, 400);
      expect(slice.text, 'a' * 512);
      expect(slice.nextOffset, 912);
    },
  );

  test('binary content is reported instead of decoded as text', () async {
    final GithubApiDatasource api = _api(
      _FakeAdapter(
        (RequestOptions options) => _json(<String, dynamic>{
          'name': 'blob.bin',
          'path': 'blob.bin',
          'sha': 'bin-sha',
          'size': 3,
          'type': 'file',
          'encoding': 'base64',
          'content': base64Encode(<int>[0, 1, 2]),
        }),
      ),
    );

    final GithubFileSlice slice = await api.fetchFileSlice(
      fullName: 'dugongzi/aisupass',
      path: 'blob.bin',
      branch: 'master',
    );
    expect(slice.isBinary, isTrue);
    expect(slice.text, isNull);
  });
}
