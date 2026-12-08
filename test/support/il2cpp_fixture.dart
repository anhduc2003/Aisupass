import 'dart:convert';
import 'dart:typed_data';

import 'package:Aisupass/features/il2cpp/domain/models/il2cpp_metadata.dart';

/// 与 Il2CppGlobalMetadataHeader 相同的字段顺序；测试自己算偏移，
/// 顺带证明解析器没有把字符串/表位置读错。
const List<(String, double?, double?)> _fields = <(String, double?, double?)>[
  ('stringLiteral', null, null),
  ('stringLiteralData', null, null),
  ('string', null, null),
  ('events', null, null),
  ('properties', null, null),
  ('methods', null, null),
  ('parameterDefaultValues', null, null),
  ('fieldDefaultValues', null, null),
  ('fieldAndParameterDefaultValueData', null, null),
  ('fieldMarshaledSizes', null, null),
  ('parameters', null, null),
  ('fields', null, null),
  ('genericParameters', null, null),
  ('genericParameterConstraints', null, null),
  ('genericContainers', null, null),
  ('nestedTypes', null, null),
  ('interfaces', null, null),
  ('vtableMethods', null, null),
  ('interfaceOffsets', null, null),
  ('typeDefinitions', null, null),
  ('rgctxEntries', null, 24.1),
  ('images', null, null),
  ('assemblies', null, null),
  ('metadataUsageLists', 19, 24.5),
  ('metadataUsagePairs', 19, 24.5),
  ('fieldRefs', 19, null),
  ('referencedAssemblies', 20, null),
  ('attributesInfo', 21, 27.2),
  ('attributeTypes', 21, 27.2),
  ('attributeData', 29, null),
  ('attributeDataRange', 29, null),
  ('unresolvedVirtualCallParameterTypes', 22, null),
  ('unresolvedVirtualCallParameterRanges', 22, null),
  ('windowsRuntimeTypeNames', 23, null),
  ('windowsRuntimeStrings', 27, null),
  ('exportedTypeDefinitions', 24, null),
];

bool _present((String, double?, double?) field, double version) {
  final double? min = field.$2;
  final double? max = field.$3;
  return (min == null || version >= min) && (max == null || version <= max);
}

Uint8List buildIl2CppMetadata({double version = 29}) {
  const String typeName = 'Player';
  const String namespace = 'Game';
  const String methodName = 'Update';
  const String fieldName = 'health';
  const String imageName = 'Assembly-CSharp.dll';
  const String literal = 'hello il2cpp';

  final BytesBuilder strings = BytesBuilder();
  int addString(String value) {
    final int at = strings.length;
    strings.add(utf8.encode(value));
    strings.addByte(0);
    return at;
  }

  strings.addByte(0);
  final int typeNameAt = addString(typeName);
  final int namespaceAt = addString(namespace);
  final int methodNameAt = addString(methodName);
  final int fieldNameAt = addString(fieldName);
  final int imageAt = addString(imageName);
  final Uint8List stringBytes = strings.takeBytes();

  final int headerSize =
      8 + _fields.where((f) => _present(f, version)).length * 8;
  const int typeDefSize = 88;
  const int methodSize = 32;
  const int fieldSize = 12;
  const int imageSize = 32;
  const int literalTableSize = 8;

  final int stringLiteralDataOffset = headerSize + literalTableSize;
  final int stringLiteralDataSize = utf8.encode(literal).length;
  final int stringOffset = stringLiteralDataOffset + stringLiteralDataSize;
  final int typeOffset = stringOffset + stringBytes.length;
  final int methodOffset = typeOffset + typeDefSize;
  final int fieldOffset = methodOffset + methodSize;
  final int imageOffset = fieldOffset + fieldSize;
  final int total = imageOffset + imageSize;

  final Uint8List bytes = Uint8List(total);
  final ByteData data = ByteData.sublistView(bytes);
  data.setUint32(0, il2CppMetadataMagic, Endian.little);
  data.setInt32(4, version.toInt(), Endian.little);

  final Map<String, (int, int)> values = <String, (int, int)>{
    'stringLiteral': (headerSize, literalTableSize),
    'stringLiteralData': (stringLiteralDataOffset, stringLiteralDataSize),
    'string': (stringOffset, stringBytes.length),
    'methods': (methodOffset, methodSize),
    'fields': (fieldOffset, fieldSize),
    'typeDefinitions': (typeOffset, typeDefSize),
    'images': (imageOffset, imageSize),
  };
  int cursor = 8;
  for (final (String, double?, double?) field in _fields) {
    if (!_present(field, version)) continue;
    final (int offset, int size) = values[field.$1] ?? (0, 0);
    data.setUint32(cursor, offset, Endian.little);
    data.setInt32(cursor + 4, size, Endian.little);
    cursor += 8;
  }

  bytes.setRange(
    stringLiteralDataOffset,
    stringLiteralDataOffset + stringLiteralDataSize,
    utf8.encode(literal),
  );
  data.setUint32(headerSize, utf8.encode(literal).length, Endian.little);
  data.setInt32(headerSize + 4, 0, Endian.little);
  bytes.setRange(stringOffset, stringOffset + stringBytes.length, stringBytes);

  // Il2CppTypeDefinition（v29：88 字节）。
  data.setUint32(typeOffset, typeNameAt, Endian.little);
  data.setUint32(typeOffset + 4, namespaceAt, Endian.little);
  data.setInt32(typeOffset + 36, 0, Endian.little); // methodStart
  data.setUint16(typeOffset + 64, 1, Endian.little); // methodCount
  data.setInt32(typeOffset + 32, 0, Endian.little); // fieldStart
  data.setUint16(typeOffset + 68, 1, Endian.little); // fieldCount
  data.setUint32(typeOffset + 84, 0x02000001, Endian.little);

  // Il2CppMethodDefinition（v29：32 字节）。
  data.setUint32(methodOffset, methodNameAt, Endian.little);
  data.setInt32(methodOffset + 4, 0, Endian.little);
  data.setUint32(methodOffset + 20, 0x06000002, Endian.little);
  data.setUint16(methodOffset + 30, 2, Endian.little);

  // Il2CppFieldDefinition（v29：12 字节）。
  data.setUint32(fieldOffset, fieldNameAt, Endian.little);
  data.setUint32(fieldOffset + 8, 0x04000003, Endian.little);

  // Il2CppImageDefinition。
  data.setUint32(imageOffset, imageAt, Endian.little);

  return bytes;
}
