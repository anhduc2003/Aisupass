import 'dart:convert';
import 'dart:typed_data';

import 'package:Aisupass/features/il2cpp/domain/models/il2cpp_metadata.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/il2cpp_fixture.dart';

void main() {
  test('parses a v29 metadata fixture end to end', () {
    final Il2CppMetadata metadata = Il2CppMetadata.parse(buildIl2CppMetadata());
    expect(metadata.rawVersion, 29);
    expect(metadata.versionLabel, '29');
    expect(metadata.typeCount, 1);
    expect(metadata.methodCount, 1);
    expect(metadata.fieldCount, 1);

    final Map<String, Object?> summary = metadata.summary();
    expect(summary['types'], 1);
    expect(summary['imageNames'], <String>['Assembly-CSharp.dll']);

    final Map<String, Object?> dump = metadata.dump(filter: 'game.');
    final List<Map<String, Object?>> types = (dump['types'] as List<Object?>)
        .cast<Map<String, Object?>>();
    expect(types, hasLength(1));
    expect(types.single['type'], 'Game.Player');
    expect(
      (types.single['methods'] as List<Object?>).first,
      contains('Update'),
    );

    final Map<String, Object?> search = metadata.search('updat');
    expect(search['matched'], 1);

    expect(metadata.stringLiterals(), <String>['hello il2cpp']);
  });

  test('dump without a filter includes fields on request', () {
    final Il2CppMetadata metadata = Il2CppMetadata.parse(buildIl2CppMetadata());
    final Map<String, Object?> dump = metadata.dump(includeFields: true);
    final Map<String, Object?> type =
        ((dump['types'] as List<Object?>).single as Map<String, Object?>);
    expect(type['fields'], <String>['health']);
  });

  test('rejects files without the metadata magic', () {
    final Uint8List bytes = Uint8List(64);
    expect(
      () => Il2CppMetadata.parse(bytes),
      throwsA(
        isA<Il2CppMetadataException>().having(
          (Il2CppMetadataException e) => e.code,
          'code',
          'metadataBadMagic',
        ),
      ),
    );
  });

  test('printableStrings finds literals in an undecoded blob', () {
    final Uint8List bytes = Uint8List.fromList(<int>[
      ...utf8.encode('hello'),
      0,
      ...utf8.encode('world'),
      0,
    ]);
    expect(Il2CppMetadata.printableStrings(bytes, query: 'wor'), <String>[
      'world',
    ]);
  });
}
