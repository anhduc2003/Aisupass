import 'dart:convert';
import 'dart:typed_data';

/// global-metadata.dat 解析失败；[code] 给界面和工具选文案。
class Il2CppMetadataException implements Exception {
  const Il2CppMetadataException(this.code, {this.detail});

  final String code;
  final String? detail;

  @override
  String toString() => detail == null ? code : '$code: $detail';
}

/// 元数据魔法数（"FAB11BAF"）。
const int il2CppMetadataMagic = 0xFAB11BAF;

/// 头部一个 (offset,size) 对，带 Unity 版本适用范围。
class _HeaderField {
  const _HeaderField(this.name, {this.min, this.max});

  final String name;
  final double? min;
  final double? max;

  bool presentIn(double version) =>
      (min == null || version >= min!) && (max == null || version <= max!);
}

/// 头部字段顺序与 Il2CppDumper 的 Il2CppGlobalMetadataHeader 一致。
const List<_HeaderField> _headerFields = <_HeaderField>[
  _HeaderField('stringLiteral'),
  _HeaderField('stringLiteralData'),
  _HeaderField('string'),
  _HeaderField('events'),
  _HeaderField('properties'),
  _HeaderField('methods'),
  _HeaderField('parameterDefaultValues'),
  _HeaderField('fieldDefaultValues'),
  _HeaderField('fieldAndParameterDefaultValueData'),
  _HeaderField('fieldMarshaledSizes'),
  _HeaderField('parameters'),
  _HeaderField('fields'),
  _HeaderField('genericParameters'),
  _HeaderField('genericParameterConstraints'),
  _HeaderField('genericContainers'),
  _HeaderField('nestedTypes'),
  _HeaderField('interfaces'),
  _HeaderField('vtableMethods'),
  _HeaderField('interfaceOffsets'),
  _HeaderField('typeDefinitions'),
  _HeaderField('rgctxEntries', max: 24.1),
  _HeaderField('images'),
  _HeaderField('assemblies'),
  _HeaderField('metadataUsageLists', min: 19, max: 24.5),
  _HeaderField('metadataUsagePairs', min: 19, max: 24.5),
  _HeaderField('fieldRefs', min: 19),
  _HeaderField('referencedAssemblies', min: 20),
  _HeaderField('attributesInfo', min: 21, max: 27.2),
  _HeaderField('attributeTypes', min: 21, max: 27.2),
  _HeaderField('attributeData', min: 29),
  _HeaderField('attributeDataRange', min: 29),
  _HeaderField('unresolvedVirtualCallParameterTypes', min: 22),
  _HeaderField('unresolvedVirtualCallParameterRanges', min: 22),
  _HeaderField('windowsRuntimeTypeNames', min: 23),
  _HeaderField('windowsRuntimeStrings', min: 27),
  _HeaderField('exportedTypeDefinitions', min: 24),
];

/// Il2CppTypeDefinition 的字段偏移，按版本族区分。
class Il2CppTypeLayout {
  const Il2CppTypeLayout({
    required this.size,
    required this.nameIndex,
    required this.namespaceIndex,
    required this.fieldStart,
    required this.methodStart,
    required this.methodCount,
    required this.fieldCount,
    required this.token,
    required this.flags,
  });

  final int size;
  final int nameIndex;
  final int namespaceIndex;
  final int fieldStart;
  final int methodStart;
  final int methodCount;
  final int fieldCount;
  final int token;
  final int flags;
}

class Il2CppMethodLayout {
  const Il2CppMethodLayout({
    required this.size,
    required this.nameIndex,
    required this.declaringType,
    required this.token,
    required this.parameterCount,
    required this.flags,
  });

  final int size;
  final int nameIndex;
  final int declaringType;
  final int token;
  final int parameterCount;
  final int flags;
}

class Il2CppFieldLayout {
  const Il2CppFieldLayout({
    required this.size,
    required this.nameIndex,
    required this.typeIndex,
    required this.token,
  });

  final int size;
  final int nameIndex;
  final int typeIndex;
  final int token;
}

/// 一个类型的摘要。
class Il2CppType {
  const Il2CppType({
    required this.index,
    required this.fullName,
    required this.namespace,
    required this.name,
    required this.methodStart,
    required this.methodCount,
    required this.fieldStart,
    required this.fieldCount,
    required this.token,
    required this.flags,
  });

  final int index;
  final String fullName;
  final String namespace;
  final String name;
  final int methodStart;
  final int methodCount;
  final int fieldStart;
  final int fieldCount;
  final int token;
  final int flags;
}

/// 一个方法的摘要。
class Il2CppMethod {
  const Il2CppMethod({
    required this.index,
    required this.name,
    required this.declaringTypeIndex,
    required this.token,
    required this.parameterCount,
    required this.flags,
  });

  final int index;
  final String name;
  final int declaringTypeIndex;
  final int token;
  final int parameterCount;
  final int flags;
}

/// 一个字段的摘要。
class Il2CppField {
  const Il2CppField({
    required this.index,
    required this.name,
    required this.typeIndex,
    required this.token,
  });

  final int index;
  final String name;
  final int typeIndex;
  final int token;
}

/// Unity IL2CPP 的 global-metadata.dat。
///
/// 只读解析：头部字段布局按 Il2CppDumper 的版本表逐版本尝试，再抽查名称与
/// 索引是否落在合法范围，选第一个通过校验的布局，避免把版本差异写死猜错。
class Il2CppMetadata {
  Il2CppMetadata._({
    required this.bytes,
    required this.rawVersion,
    required this.layoutVersion,
    required this.stringOffset,
    required this.stringSize,
    required this.typeOffset,
    required this.typeCount,
    required this.typeLayout,
    required this.methodOffset,
    required this.methodCount,
    required this.methodLayout,
    required this.fieldOffset,
    required this.fieldCount,
    required this.fieldLayout,
    required this.imageOffset,
    required this.imageCount,
    required this.stringLiteralOffset,
    required this.stringLiteralCount,
    required this.stringLiteralDataOffset,
    required this.stringLiteralDataSize,
  });

  final Uint8List bytes;
  final int rawVersion;
  final double layoutVersion;

  final int stringOffset;
  final int stringSize;
  final int typeOffset;
  final int typeCount;
  final Il2CppTypeLayout typeLayout;
  final int methodOffset;
  final int methodCount;
  final Il2CppMethodLayout methodLayout;
  final int fieldOffset;
  final int fieldCount;
  final Il2CppFieldLayout fieldLayout;
  final int imageOffset;
  final int imageCount;
  final int stringLiteralOffset;
  final int stringLiteralCount;
  final int stringLiteralDataOffset;
  final int stringLiteralDataSize;

  final Map<int, String> _stringCache = <int, String>{};

  String get versionLabel => rawVersion == layoutVersion.floor()
      ? '$rawVersion'
      : layoutVersion.toString();

  /// 解析元数据；布局不对时抛 [Il2CppMetadataException]。
  static Il2CppMetadata parse(Uint8List bytes) {
    if (bytes.length < 8) {
      throw const Il2CppMetadataException('metadataTooSmall');
    }
    final ByteData data = ByteData.sublistView(bytes);
    final int magic = data.getUint32(0, Endian.little);
    if (magic != il2CppMetadataMagic) {
      throw Il2CppMetadataException(
        'metadataBadMagic',
        detail: '0x${magic.toRadixString(16)}',
      );
    }
    final int version = data.getInt32(4, Endian.little);
    if (version < 16 || version > 40) {
      throw Il2CppMetadataException(
        'metadataUnsupportedVersion',
        detail: '$version',
      );
    }

    Il2CppMetadataException? lastError;
    for (final double candidate in _layoutCandidates(version)) {
      try {
        return _parseAs(bytes, version, candidate);
      } on Il2CppMetadataException catch (error) {
        lastError = error;
      }
    }
    throw lastError ?? const Il2CppMetadataException('metadataLayoutUnknown');
  }

  static List<double> _layoutCandidates(int version) {
    if (version == 24) {
      return <double>[24.1, 24.2, 24.5];
    }
    if (version == 27) {
      return <double>[27.0, 27.2];
    }
    if (version >= 31) {
      return <double>[31.0];
    }
    return <double>[version.toDouble()];
  }

  static Il2CppMetadata _parseAs(
    Uint8List bytes,
    int version,
    double candidate,
  ) {
    final ByteData data = ByteData.sublistView(bytes);
    final Map<String, ({int offset, int size})> header =
        <String, ({int offset, int size})>{};
    int cursor = 8;
    for (final _HeaderField field in _headerFields) {
      if (!field.presentIn(candidate)) continue;
      if (cursor + 8 > bytes.length) {
        throw const Il2CppMetadataException('metadataHeaderTruncated');
      }
      header[field.name] = (
        offset: data.getUint32(cursor, Endian.little),
        size: data.getInt32(cursor + 4, Endian.little),
      );
      cursor += 8;
    }

    int offsetOf(String name) {
      final int value = header[name]?.offset ?? 0;
      if (value < 0 || value > bytes.length) {
        throw Il2CppMetadataException('metadataBadOffset', detail: name);
      }
      return value;
    }

    int sizeOf(String name) {
      final int value = header[name]?.size ?? 0;
      if (value < 0 || value > bytes.length) {
        throw Il2CppMetadataException('metadataBadSize', detail: name);
      }
      return value;
    }

    final int stringOffset = offsetOf('string');
    final int stringSize = sizeOf('string');
    if (stringSize == 0 || stringOffset + stringSize > bytes.length) {
      throw const Il2CppMetadataException('metadataBadStringTable');
    }

    final Il2CppTypeLayout typeLayout = _typeLayoutFor(candidate);
    final Il2CppMethodLayout methodLayout = _methodLayoutFor(candidate);
    final Il2CppFieldLayout fieldLayout = _fieldLayoutFor(candidate);

    final int typeOffset = offsetOf('typeDefinitions');
    final int typeSize = sizeOf('typeDefinitions');
    final int methodOffset = offsetOf('methods');
    final int methodSize = sizeOf('methods');
    final int fieldOffset = offsetOf('fields');
    final int fieldSize = sizeOf('fields');

    if (typeSize % typeLayout.size != 0 ||
        methodSize % methodLayout.size != 0 ||
        fieldSize % fieldLayout.size != 0 ||
        typeOffset + typeSize > bytes.length ||
        methodOffset + methodSize > bytes.length ||
        fieldOffset + fieldSize > bytes.length) {
      throw const Il2CppMetadataException('metadataBadTableLayout');
    }

    final int typeCount = typeSize ~/ typeLayout.size;
    final int methodCount = methodSize ~/ methodLayout.size;
    final int fieldCount = fieldSize ~/ fieldLayout.size;
    if (typeCount == 0) {
      throw const Il2CppMetadataException('metadataNoTypes');
    }

    final int imageOffset = offsetOf('images');
    final int imageSize = sizeOf('images');

    Il2CppMetadata metadata = Il2CppMetadata._(
      bytes: bytes,
      rawVersion: version,
      layoutVersion: candidate,
      stringOffset: stringOffset,
      stringSize: stringSize,
      typeOffset: typeOffset,
      typeCount: typeCount,
      typeLayout: typeLayout,
      methodOffset: methodOffset,
      methodCount: methodCount,
      methodLayout: methodLayout,
      fieldOffset: fieldOffset,
      fieldCount: fieldCount,
      fieldLayout: fieldLayout,
      imageOffset: imageOffset,
      imageCount: imageSize >= 32 ? imageSize ~/ 32 : 0,
      stringLiteralOffset: offsetOf('stringLiteral'),
      stringLiteralCount: sizeOf('stringLiteral') ~/ 8,
      stringLiteralDataOffset: offsetOf('stringLiteralData'),
      stringLiteralDataSize: sizeOf('stringLiteralData'),
    );

    _validate(metadata, data);
    return metadata;
  }

  static void _validate(Il2CppMetadata m, ByteData data) {
    final int typeSamples = m.typeCount < 24 ? m.typeCount : 24;
    for (int i = 0; i < typeSamples; i++) {
      final int base = m.typeOffset + i * m.typeLayout.size;
      final int nameIndex = data.getUint32(
        base + m.typeLayout.nameIndex,
        Endian.little,
      );
      if (nameIndex >= m.stringSize || !m._printableName(nameIndex)) {
        throw const Il2CppMetadataException('metadataNameMismatch');
      }
      final int methodStart = data.getInt32(
        base + m.typeLayout.methodStart,
        Endian.little,
      );
      final int methodCount = data.getUint16(
        base + m.typeLayout.methodCount,
        Endian.little,
      );
      if (methodStart < 0 ||
          methodCount < 0 ||
          methodStart + methodCount > m.methodCount) {
        throw const Il2CppMetadataException('metadataMethodRange');
      }
      final int fieldStart = data.getInt32(
        base + m.typeLayout.fieldStart,
        Endian.little,
      );
      final int fieldCount = data.getUint16(
        base + m.typeLayout.fieldCount,
        Endian.little,
      );
      if (fieldStart < 0 ||
          fieldCount < 0 ||
          fieldStart + fieldCount > m.fieldCount) {
        throw const Il2CppMetadataException('metadataFieldRange');
      }
    }
    final int methodSamples = m.methodCount < 16 ? m.methodCount : 16;
    for (int i = 0; i < methodSamples; i++) {
      final int base = m.methodOffset + i * m.methodLayout.size;
      final int nameIndex = data.getUint32(
        base + m.methodLayout.nameIndex,
        Endian.little,
      );
      final int declaring = data.getInt32(
        base + m.methodLayout.declaringType,
        Endian.little,
      );
      if (nameIndex >= m.stringSize || !m._printableName(nameIndex)) {
        throw const Il2CppMetadataException('metadataMethodNameMismatch');
      }
      if (declaring < -1 || declaring >= m.typeCount) {
        throw const Il2CppMetadataException('metadataMethodOwner');
      }
    }
  }

  bool _printableName(int index) {
    final int at = stringOffset + index;
    if (at <= 0 || at >= bytes.length) return false;
    final int end = bytes.indexOf(0, at);
    if (end < 0 || end == at) return true; // 空名字允许，长名字截断也接受
    final int limit = end - at > 256 ? at + 256 : end;
    for (int i = at; i < limit; i++) {
      final int b = bytes[i];
      if (b < 0x20 || b > 0x7e) return false;
    }
    return true;
  }

  static Il2CppTypeLayout _typeLayoutFor(double v) {
    if (v <= 24.1) {
      return const Il2CppTypeLayout(
        size: 104,
        nameIndex: 0,
        namespaceIndex: 4,
        fieldStart: 48,
        methodStart: 52,
        methodCount: 80,
        fieldCount: 84,
        token: 100,
        flags: 44,
      );
    }
    if (v <= 24.4) {
      return const Il2CppTypeLayout(
        size: 92,
        nameIndex: 0,
        namespaceIndex: 4,
        fieldStart: 36,
        methodStart: 40,
        methodCount: 68,
        fieldCount: 72,
        token: 88,
        flags: 32,
      );
    }
    if (v <= 24.5) {
      return const Il2CppTypeLayout(
        size: 88,
        nameIndex: 0,
        namespaceIndex: 4,
        fieldStart: 32,
        methodStart: 36,
        methodCount: 64,
        fieldCount: 68,
        token: 84,
        flags: 28,
      );
    }
    return const Il2CppTypeLayout(
      size: 88,
      nameIndex: 0,
      namespaceIndex: 4,
      fieldStart: 32,
      methodStart: 36,
      methodCount: 64,
      fieldCount: 68,
      token: 84,
      flags: 28,
    );
  }

  static Il2CppMethodLayout _methodLayoutFor(double v) {
    if (v <= 24.1) {
      return const Il2CppMethodLayout(
        size: 56,
        nameIndex: 0,
        declaringType: 4,
        token: 48,
        parameterCount: 54,
        flags: 52,
      );
    }
    if (v >= 31) {
      return const Il2CppMethodLayout(
        size: 36,
        nameIndex: 0,
        declaringType: 4,
        token: 24,
        parameterCount: 34,
        flags: 28,
      );
    }
    return const Il2CppMethodLayout(
      size: 32,
      nameIndex: 0,
      declaringType: 4,
      token: 20,
      parameterCount: 30,
      flags: 24,
    );
  }

  static Il2CppFieldLayout _fieldLayoutFor(double v) {
    if (v <= 24) {
      return const Il2CppFieldLayout(
        size: 16,
        nameIndex: 0,
        typeIndex: 4,
        token: 12,
      );
    }
    return const Il2CppFieldLayout(
      size: 12,
      nameIndex: 0,
      typeIndex: 4,
      token: 8,
    );
  }

  /// 字符串表里的以 NUL 结尾的名字。
  String stringAt(int index) {
    if (index < 0 || index >= stringSize) return '';
    final String? cached = _stringCache[index];
    if (cached != null) return cached;
    final int at = stringOffset + index;
    final int end = bytes.indexOf(0, at);
    final int stop = end < 0 || end > stringOffset + stringSize
        ? stringOffset + stringSize
        : end;
    final String value = utf8.decode(
      bytes.sublist(at, stop),
      allowMalformed: true,
    );
    _stringCache[index] = value;
    return value;
  }

  Il2CppType typeAt(int index) {
    if (index < 0 || index >= typeCount) {
      throw Il2CppMetadataException('typeIndexOutOfRange', detail: '$index');
    }
    final ByteData data = ByteData.sublistView(bytes);
    final int base = typeOffset + index * typeLayout.size;
    final int nameIndex = data.getUint32(
      base + typeLayout.nameIndex,
      Endian.little,
    );
    final int namespaceIndex = data.getUint32(
      base + typeLayout.namespaceIndex,
      Endian.little,
    );
    final String name = stringAt(nameIndex);
    final String namespace = stringAt(namespaceIndex);
    return Il2CppType(
      index: index,
      fullName: namespace.isEmpty ? name : '$namespace.$name',
      namespace: namespace,
      name: name,
      methodStart: data.getInt32(base + typeLayout.methodStart, Endian.little),
      methodCount: data.getUint16(base + typeLayout.methodCount, Endian.little),
      fieldStart: data.getInt32(base + typeLayout.fieldStart, Endian.little),
      fieldCount: data.getUint16(base + typeLayout.fieldCount, Endian.little),
      token: data.getUint32(base + typeLayout.token, Endian.little),
      flags: data.getUint32(base + typeLayout.flags, Endian.little),
    );
  }

  Il2CppMethod methodAt(int index) {
    if (index < 0 || index >= methodCount) {
      throw Il2CppMetadataException('methodIndexOutOfRange', detail: '$index');
    }
    final ByteData data = ByteData.sublistView(bytes);
    final int base = methodOffset + index * methodLayout.size;
    return Il2CppMethod(
      index: index,
      name: stringAt(
        data.getUint32(base + methodLayout.nameIndex, Endian.little),
      ),
      declaringTypeIndex: data.getInt32(
        base + methodLayout.declaringType,
        Endian.little,
      ),
      token: data.getUint32(base + methodLayout.token, Endian.little),
      parameterCount: data.getUint16(
        base + methodLayout.parameterCount,
        Endian.little,
      ),
      flags: data.getUint16(base + methodLayout.flags, Endian.little),
    );
  }

  Il2CppField fieldAt(int index) {
    if (index < 0 || index >= fieldCount) {
      throw Il2CppMetadataException('fieldIndexOutOfRange', detail: '$index');
    }
    final ByteData data = ByteData.sublistView(bytes);
    final int base = fieldOffset + index * fieldLayout.size;
    return Il2CppField(
      index: index,
      name: stringAt(
        data.getUint32(base + fieldLayout.nameIndex, Endian.little),
      ),
      typeIndex: data.getInt32(base + fieldLayout.typeIndex, Endian.little),
      token: data.getUint32(base + fieldLayout.token, Endian.little),
    );
  }

  /// 概览：版本、各表数量与镜像名。
  Map<String, Object?> summary() {
    final List<String> images = <String>[];
    if (imageCount > 0 && imageOffset + imageCount * 32 <= bytes.length) {
      final ByteData data = ByteData.sublistView(bytes);
      for (int i = 0; i < imageCount && images.length < 40; i++) {
        final String name = stringAt(
          data.getUint32(imageOffset + i * 32, Endian.little),
        );
        if (name.isNotEmpty) images.add(name);
      }
    }
    return <String, Object?>{
      'metadataVersion': versionLabel,
      'types': typeCount,
      'methods': methodCount,
      'fields': fieldCount,
      'images': imageCount,
      if (images.isNotEmpty) 'imageNames': images,
      'stringLiterals': stringLiteralCount,
    };
  }

  /// 按名称过滤的 dump；未知区域不会越界。
  Map<String, Object?> dump({
    String filter = '',
    int limit = 800,
    bool includeFields = false,
  }) {
    final String needle = filter.trim().toLowerCase();
    final List<Map<String, Object?>> entries = <Map<String, Object?>>[];
    int matched = 0;
    final int cap = limit.clamp(1, 5000);
    for (int i = 0; i < typeCount; i++) {
      final Il2CppType type = typeAt(i);
      if (needle.isNotEmpty && !type.fullName.toLowerCase().contains(needle)) {
        continue;
      }
      matched += 1;
      if (entries.length >= cap) continue;
      final List<String> methods = <String>[];
      for (
        int m = type.methodStart;
        m < type.methodStart + type.methodCount && methods.length < 80;
        m++
      ) {
        if (m < 0 || m >= methodCount) break;
        final Il2CppMethod method = methodAt(m);
        methods.add(
          '${method.name} token=0x${method.token.toRadixString(16)} '
          'params=${method.parameterCount}',
        );
      }
      final List<String> fields = <String>[];
      if (includeFields) {
        for (
          int f = type.fieldStart;
          f < type.fieldStart + type.fieldCount && fields.length < 80;
          f++
        ) {
          if (f < 0 || f >= fieldCount) break;
          fields.add(fieldAt(f).name);
        }
      }
      entries.add(<String, Object?>{
        'index': i,
        'type': type.fullName,
        'token': '0x${type.token.toRadixString(16)}',
        'flags': '0x${type.flags.toRadixString(16)}',
        'methodCount': type.methodCount,
        if (methods.isNotEmpty) 'methods': methods,
        if (fields.isNotEmpty) 'fields': fields,
      });
    }
    return <String, Object?>{
      'filter': filter,
      'matched': matched,
      'returned': entries.length,
      'truncated': matched > entries.length,
      'types': entries,
    };
  }

  /// 在类型名与方法名里搜索。
  Map<String, Object?> search(String query, {int limit = 60}) {
    final String needle = query.trim().toLowerCase();
    if (needle.isEmpty) {
      throw const Il2CppMetadataException('emptyQuery');
    }
    final int cap = limit.clamp(1, 500);
    final List<Map<String, Object?>> matches = <Map<String, Object?>>[];
    int scanned = 0;
    for (int i = 0; i < typeCount && matches.length < cap; i++) {
      final Il2CppType type = typeAt(i);
      scanned = i + 1;
      final bool typeHit = type.fullName.toLowerCase().contains(needle);
      final List<String> methodHits = <String>[];
      for (
        int m = type.methodStart;
        m < type.methodStart + type.methodCount && methodHits.length < 12;
        m++
      ) {
        if (m < 0 || m >= methodCount) break;
        final Il2CppMethod method = methodAt(m);
        if (method.name.toLowerCase().contains(needle)) {
          methodHits.add(method.name);
        }
      }
      if (!typeHit && methodHits.isEmpty) continue;
      matches.add(<String, Object?>{
        'index': i,
        'type': type.fullName,
        if (typeHit) 'typeMatch': true,
        if (methodHits.isNotEmpty) 'methods': methodHits,
      });
    }
    return <String, Object?>{
      'query': query,
      'matched': matches.length,
      'scannedTypes': scanned,
      'truncated': matches.length >= cap,
      'results': matches,
    };
  }

  /// 字符串字面量（string literal 表）。
  List<String> stringLiterals({String query = '', int limit = 80}) {
    final String needle = query.toLowerCase();
    final List<String> values = <String>[];
    final int cap = limit.clamp(1, 2000);
    final ByteData data = ByteData.sublistView(bytes);
    for (int i = 0; i < stringLiteralCount && values.length < cap; i++) {
      final int entry = stringLiteralOffset + i * 8;
      if (entry + 8 > bytes.length) break;
      final int length = data.getUint32(entry, Endian.little);
      final int dataIndex = data.getInt32(entry + 4, Endian.little);
      final int at = stringLiteralDataOffset + dataIndex;
      if (length <= 0 ||
          length > 4096 ||
          dataIndex < 0 ||
          at < 0 ||
          at + length > bytes.length) {
        continue;
      }
      final String value = utf8.decode(
        bytes.sublist(at, at + length),
        allowMalformed: true,
      );
      if (needle.isNotEmpty && !value.toLowerCase().contains(needle)) continue;
      values.add(value);
    }
    return values;
  }

  /// 未解析时也能用：扫描元数据里的可打印字符串，帮模型找到线索。
  static List<String> printableStrings(
    Uint8List bytes, {
    String query = '',
    int minLength = 4,
    int limit = 200,
  }) {
    final String needle = query.toLowerCase();
    final List<String> values = <String>[];
    final StringBuffer current = StringBuffer();
    final int cap = limit.clamp(1, 2000);
    for (int i = 0; i < bytes.length && values.length < cap; i++) {
      final int b = bytes[i];
      if (b >= 0x20 && b <= 0x7e) {
        current.writeCharCode(b);
      } else {
        if (current.length >= minLength) {
          final String value = current.toString();
          if (needle.isEmpty || value.toLowerCase().contains(needle)) {
            values.add(value.length > 300 ? value.substring(0, 300) : value);
          }
        }
        current.clear();
      }
    }
    return values;
  }
}
