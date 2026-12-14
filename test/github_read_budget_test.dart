import 'dart:convert';

import 'package:Aisupass/features/github/domain/utils/github_read_budget.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('shrinks escape-heavy content but keeps a non-empty prefix', () {
    final String content = '\x1b[0m' * 2000;
    final Map<String, Object?> payload = <String, Object?>{
      'repo': 'dugongzi/aisupass',
      'content': '',
    };
    final int keep = fittingGithubReadContentPrefix(
      payload: payload,
      content: content,
      maxChars: 15000,
    );
    expect(keep, greaterThan(0));
    expect(keep, lessThan(content.length));
    payload['content'] = content.substring(0, keep);
    expect(jsonEncode(payload).length, lessThanOrEqualTo(15000));
  });

  test('keeps ordinary content intact when it fits', () {
    final String content = 'a' * 1000;
    final Map<String, Object?> payload = <String, Object?>{
      'repo': 'dugongzi/aisupass',
      'content': '',
    };
    expect(
      fittingGithubReadContentPrefix(
        payload: payload,
        content: content,
        maxChars: 15000,
      ),
      1000,
    );
  });

  test('does not split a surrogate pair', () {
    final String content = '${'a' * 10}😀${'b' * 10}';
    final Map<String, Object?> payload = <String, Object?>{
      'repo': 'dugongzi/aisupass',
      'content': content.substring(0, 10),
    };
    final int keep = fittingGithubReadContentPrefix(
      payload: payload,
      content: content,
      maxChars: jsonEncode(payload).length,
    );
    expect(keep, 10);
  });

  test('returns zero for empty content', () {
    expect(
      fittingGithubReadContentPrefix(
        payload: <String, Object?>{'content': ''},
        content: '',
        maxChars: 100,
      ),
      0,
    );
  });
}
