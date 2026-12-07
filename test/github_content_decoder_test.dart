import 'dart:convert';

import 'package:Aisupass/features/github/domain/enums/github_content_type.dart';
import 'package:Aisupass/features/github/domain/models/github_content.dart';
import 'package:Aisupass/features/github/domain/utils/github_content_decoder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('decodeGithubContent', () {
    test('decodes base64 encoded utf8 with embedded newlines', () {
      final String encoded = base64Encode(
        utf8.encode('void main() {\n  print("hi");\n}\n'),
      );
      final GithubDecodedContent content = decodeGithubContent(
        type: GithubContentType.file,
        content: encoded.replaceAll('=', '=\n'),
        encoding: 'base64',
      );

      expect(content.text, 'void main() {\n  print("hi");\n}\n');
      expect(content.isBinary, isFalse);
      expect(content.isTooLarge, isFalse);
    });

    test('empty files are editable and contain empty text', () {
      final GithubDecodedContent content = decodeGithubContent(
        type: GithubContentType.file,
        content: '',
        encoding: 'base64',
      );

      expect(content.text, '');
      expect(content.isBinary, isFalse);
    });

    test('NUL bytes are binary', () {
      final GithubDecodedContent content = decodeGithubContent(
        type: GithubContentType.file,
        content: base64Encode(<int>[65, 0, 66]),
        encoding: 'base64',
      );

      expect(content.text, isNull);
      expect(content.isBinary, isTrue);
    });

    test('invalid utf8 is binary', () {
      final GithubDecodedContent content = decodeGithubContent(
        type: GithubContentType.file,
        content: base64Encode(<int>[0xC3, 0x28]),
        encoding: 'base64',
      );

      expect(content.text, isNull);
      expect(content.isBinary, isTrue);
    });

    test('missing base64 payload is too large', () {
      final GithubDecodedContent content = decodeGithubContent(
        type: GithubContentType.file,
        content: null,
        encoding: 'none',
      );

      expect(content.text, isNull);
      expect(content.isTooLarge, isTrue);
    });

    test('non-file entries never decode', () {
      for (final GithubContentType type in <GithubContentType>[
        GithubContentType.directory,
        GithubContentType.symlink,
        GithubContentType.submodule,
        GithubContentType.unknown,
      ]) {
        final GithubDecodedContent content = decodeGithubContent(
          type: type,
          content: base64Encode(<int>[65]),
          encoding: 'base64',
        );
        expect(content.text, isNull, reason: type.name);
        expect(content.isBinary, isFalse, reason: type.name);
        expect(content.isTooLarge, isFalse, reason: type.name);
      }
    });
  });

  group('GithubFile', () {
    test('editable text exposes line count and markdown detection', () {
      const GithubFile file = GithubFile(
        path: 'docs/GUIDE.MD',
        text: 'a\nb\nc',
      );

      expect(file.isEditable, isTrue);
      expect(file.isMarkdown, isTrue);
      expect(file.lineCount, 3);
    });

    test('binary and oversized files are not editable', () {
      expect(
        const GithubFile(path: 'a.png', isBinary: true).isEditable,
        isFalse,
      );
      expect(
        const GithubFile(path: 'a.bin', isTooLarge: true).isEditable,
        isFalse,
      );
      expect(const GithubFile(path: 'empty.txt').lineCount, 0);
    });
  });
}
