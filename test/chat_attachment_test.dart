import 'package:Aisupass/features/chat/data/datasources/chat_attachment_store.dart';
import 'package:Aisupass/features/chat/domain/chat_attachment_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('looksLikeTextBytes', () {
    test('纯文本与越南语 UTF-8 都算文本', () {
      expect(looksLikeTextBytes('hello world'.codeUnits), isTrue);
      expect(looksLikeTextBytes('Xin chào, đây là ghi chú'.codeUnits), isTrue);
    });

    test('含 NUL 字节按二进制处理', () {
      expect(looksLikeTextBytes(<int>[0x68, 0x69, 0x00, 0x21]), isFalse);
    });

    test('成片控制字符按二进制处理', () {
      expect(
        looksLikeTextBytes(<int>[
          0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, //
          0x01, 0x02, 0x03,
        ]),
        isFalse,
      );
    });

    test('空内容不按文本处理', () {
      expect(looksLikeTextBytes(const <int>[]), isFalse);
    });
  });

  group('isImageAttachmentName', () {
    test('常见图片扩展名不区分大小写', () {
      expect(isImageAttachmentName('photo.JPG'), isTrue);
      expect(isImageAttachmentName('scan.png'), isTrue);
      expect(isImageAttachmentName('avatar.webp'), isTrue);
    });

    test('源码、脚本与无扩展名文件都不算图片', () {
      expect(isImageAttachmentName('notes.md'), isFalse);
      expect(isImageAttachmentName('build.sh'), isFalse);
      expect(isImageAttachmentName('prop.default'), isFalse);
      expect(isImageAttachmentName('noext'), isFalse);
    });
  });

  group('formatByteSize', () {
    test('按量级换成可读单位', () {
      expect(formatByteSize(0), '大小未知');
      expect(formatByteSize(512), '512 B');
      expect(formatByteSize(4096), '4.0 KB');
      expect(formatByteSize(3 << 20), '3.0 MB');
      expect(formatByteSize(2 << 30), '2.00 GB');
    });
  });

  group('formatAttachmentText', () {
    test('没被截断时只包一层围栏', () {
      expect(
        formatAttachmentText(name: 'a.md', content: 'nội dung'),
        '文件 a.md：\n```\nnội dung\n```',
      );
    });

    test('被截断时说明总量并给出分页读取指引', () {
      final String text = formatAttachmentText(
        name: 'big.log',
        content: 'đoạn đầu',
        totalBytes: 5 << 20,
        inlineBytes: 400 << 10,
        path: '/data/app/big.log',
      );

      expect(text, contains('5.0 MB'));
      expect(text, contains('local_file_inspect'));
      expect(text, contains('path=/data/app/big.log'));
      expect(text, contains('offset'));
    });
  });

  group('formatAttachmentReference', () {
    test('给出体积、路径与工具顺序', () {
      final String text = formatAttachmentReference(
        name: 'payload.bin',
        path: '/data/app/payload.bin',
        size: 3 << 20,
      );

      expect(text, contains('3.0 MB'));
      expect(text, contains('/data/app/payload.bin'));
      expect(text, contains('local_file_inspect'));
      expect(text, contains('ghost_lock_probe_profile'));
      expect(text, contains('adb_shell_exec'));
    });
  });
}
