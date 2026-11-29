// test/payload_compat_test.dart

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/services/encryption_service.dart';
import 'package:kmemo/services/memo_serialization.dart';

Memo _memo({String extras = '{}'}) => Memo(
  uuid: '11111111-1111-1111-1111-111111111111',
  title: 'Nota',
  createdAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 2),
  isSynced: false,
  colorIndex: 0,
  bgImageIndex: -1,
  imageAttachments: '[]',
  audioAttachments: '[]',
  linkAttachments: '[]',
  isArchived: false,
  isDeleted: false,
  isPinned: false,
  sortIndex: 0,
  remoteSchema: 1,
  remoteExtras: extras,
);

/// A payload written by a newer kMemo: one field, one block key and one block
/// type this build does not know.
Map<String, dynamic> _newerPayload() => {
  'schema': 2,
  'memo': {
    'uuid': '11111111-1111-1111-1111-111111111111',
    'title': 'Nova',
    'createdAt': '2026-01-01T00:00:00.000Z',
    'updatedAt': '2026-01-03T00:00:00.000Z',
    'colorIndex': 0,
    'bgImageIndex': -1,
    'imageAttachments': '[]',
    'audioAttachments': '[]',
    'linkAttachments': '[]',
    'isArchived': false,
    'isDeleted': false,
    'isPinned': false,
    'reminder': {'at': '2027-01-01T09:00:00.000Z'},
  },
  'blocks': [
    {
      'uuid': 'bloco-1',
      'type': 'audio',
      'content': {'text': 'oi'},
      'sortOrder': 0,
      'isDeleted': false,
      'durationSeconds': 12,
    },
  ],
  'syncedAt': '2026-01-03T00:00:00.000Z',
  'futureTop': {'a': 1},
};

void main() {
  setUp(EncryptionService.instance.disable);
  tearDown(EncryptionService.instance.disable);

  test('a payload this build writes carries the schema marker', () {
    final payload = buildRemoteMemoPayload(_memo(), const []);
    expect(payload['schema'], remotePayloadSchema);
  });

  test('a payload without the marker reads as schema 0', () {
    final payload = _newerPayload()..remove('schema');
    final decoded = decodeRemoteMemo(utf8.encode(jsonEncode(payload)))!;
    expect(decoded.schema, 0);
  });

  test('unknown fields and block types survive a round trip', () {
    final decoded = decodeRemoteMemo(utf8.encode(jsonEncode(_newerPayload())))!;
    expect(decoded.schema, 2);

    final rebuilt = buildRemoteMemoPayload(decoded.memo, decoded.blocks);
    final memo = rebuilt['memo'] as Map<String, dynamic>;
    expect(memo['reminder'], {'at': '2027-01-01T09:00:00.000Z'});
    // Known fields are written from the note, never from the extras.
    expect(memo['title'], 'Nova');
    expect(rebuilt['futureTop'], {'a': 1});

    final block = (rebuilt['blocks'] as List).single as Map<String, dynamic>;
    expect(block['type'], 'audio');
    expect(block['durationSeconds'], 12);
    expect(block['content'], {'text': 'oi'});
  });

  test('a block whose type this build cannot represent keeps the original', () {
    final decoded = decodeRemoteMemo(utf8.encode(jsonEncode(_newerPayload())))!;
    // "audio" is read as text, so the editor can show it at all.
    expect(decoded.blocks.single.type, BlockType.text);

    final rebuilt = buildRemoteMemoPayload(decoded.memo, decoded.blocks);
    final block = (rebuilt['blocks'] as List).single as Map<String, dynamic>;
    // Writing it back as text would destroy the block on every newer device.
    expect(block['type'], 'audio');
  });

  test('known fields are not stored as extras', () {
    final decoded = decodeRemoteMemo(utf8.encode(jsonEncode(_newerPayload())))!;
    final extras = decodePayloadExtras(decoded.memo.remoteExtras);
    expect((extras['memo'] as Map).containsKey('title'), isFalse);
    expect((extras['memo'] as Map).containsKey('uuid'), isFalse);
    expect((extras['top'] as Map).containsKey('schema'), isFalse);
    expect((extras['top'] as Map).containsKey('blocks'), isFalse);
  });

  test('a payload with nothing unknown stores no extras', () {
    final payload = buildRemoteMemoPayload(_memo(), const []);
    final decoded = decodeRemoteMemo(utf8.encode(jsonEncode(payload)))!;
    expect(decoded.memo.remoteExtras, isNull);
  });

  test('merging keeps what the older payload does not carry', () {
    final stored = decodePayloadExtras(
      jsonEncode({
        'top': {'onlyHere': true},
        'memo': {'reminder': 1},
        'blocks': {
          'bloco-1': {
            'type': 'audio',
            'keys': {'durationSeconds': 12, 'waveform': 'x'},
          },
          'bloco-removido': {'type': 'audio'},
        },
      }),
    );
    final incoming = decodePayloadExtras(
      jsonEncode({
        'memo': {'outro': 2},
        'blocks': {
          'bloco-1': {
            'type': 'audio',
            'keys': {'durationSeconds': 30, 'novo': true},
          },
        },
      }),
    );

    final merged = mergePayloadExtras(stored, incoming);
    expect(merged['top'], {'onlyHere': true});
    // The incoming value wins, the one only the stored copy has is kept.
    expect(merged['memo'], {'reminder': 1, 'outro': 2});
    final blocks = merged['blocks'] as Map;
    // A block the incoming note no longer has is dropped.
    expect(blocks.containsKey('bloco-removido'), isFalse);
    final block = blocks['bloco-1'] as Map;
    expect(block['type'], 'audio');
    expect(block['keys'], {
      'durationSeconds': 30,
      'waveform': 'x',
      'novo': true,
    });
  });

  test('remapping moves the block extras to the copy uuids', () {
    final extras = jsonEncode({
      'memo': {'reminder': 1},
      'blocks': {
        'velho': {
          'type': 'audio',
          'keys': {'durationSeconds': 12},
        },
      },
    });

    final remapped = remapBlockExtras(extras, {'velho': 'novo'});
    final decoded = decodePayloadExtras(remapped);
    expect((decoded['blocks'] as Map).keys, ['novo']);
    expect(decoded['memo'], {'reminder': 1});
  });
}
