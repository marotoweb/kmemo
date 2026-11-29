// test/webdav_storage_test.dart

import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/services/encryption_service.dart';
import 'package:kmemo/services/storage_repository.dart';
import 'package:kmemo/services/webdav_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// In-memory WebDAV server: MKCOL, PUT, GET, DELETE and PROPFIND.
class _FakeServer {
  final Map<String, List<int>> files = {};
  final Set<String> collections = {};
  final List<String> requests = [];

  /// When non-zero, every PUT fails with this status (folder/permission tests).
  int putStatus = 0;
  bool requireAuth = true;
  String user = 'maria';
  String password = 'secret';

  Future<http.Response> handle(http.Request request) async {
    requests.add('${request.method} ${request.url.path}');

    if (requireAuth) {
      final auth = request.headers['Authorization'] ?? '';
      final expected = 'Basic ${base64Encode(utf8.encode('$user:$password'))}';
      if (auth != expected) return http.Response('unauthorized', 401);
    }

    final path = request.url.path;
    switch (request.method) {
      case 'MKCOL':
        collections.add(path);
        return http.Response('', 201);
      case 'PUT':
        if (putStatus != 0) return http.Response('rejected', putStatus);
        files[path] = request.bodyBytes;
        return http.Response('', 201);
      case 'GET':
        final body = files[path];
        if (body == null) return http.Response('not found', 404);
        return http.Response.bytes(body, 200);
      case 'DELETE':
        if (files.remove(path) == null) return http.Response('', 404);
        return http.Response('', 204);
      case 'PROPFIND':
        final depth = request.headers['Depth'] ?? '1';
        final folder = path.endsWith('/') ? path : '$path/';
        final entries = <String>[];
        entries.add('''<d:response>
  <d:href>$folder</d:href>
  <d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype></d:prop>
  <d:status>HTTP/1.1 200 OK</d:status></d:propstat>
</d:response>''');
        if (depth != '0') {
          for (final file in files.keys) {
            if (!file.startsWith(folder) || file == folder) continue;
            final name = file.substring(folder.length);
            if (name.contains('/')) continue;
            entries.add('''<d:response>
  <d:href>$file</d:href>
  <d:propstat><d:prop><d:resourcetype/>
  <d:getlastmodified>Wed, 21 Oct 2015 07:28:00 GMT</d:getlastmodified></d:prop>
  <d:status>HTTP/1.1 200 OK</d:status></d:propstat>
</d:response>''');
          }
        }
        return http.Response(
          '<?xml version="1.0" encoding="utf-8"?>\n'
          '<d:multistatus xmlns:d="DAV:">${entries.join()}</d:multistatus>',
          207,
        );
      default:
        return http.Response('method not allowed', 405);
    }
  }
}

Memo _memo({String uuid = '11111111-1111-1111-1111-111111111111'}) {
  return Memo(
    uuid: uuid,
    title: 'Shopping list',
    createdAt: DateTime.utc(2026, 1, 2, 10),
    updatedAt: DateTime.utc(2026, 1, 3, 11),
    isSynced: false,
    colorIndex: 4,
    bgImageIndex: -1,
    imageAttachments: '[]',
    audioAttachments: '[]',
    linkAttachments: '[]',
    isArchived: false,
    isDeleted: false,
    isPinned: true,
    sortIndex: 0,
  );
}

List<Block> _blocks() => [
  Block(
    id: 0,
    uuid: 'block-1',
    memoUuid: '11111111-1111-1111-1111-111111111111',
    type: BlockType.checklist,
    content: const {'text': 'Coffee', 'checked': false},
    sortOrder: 0,
    isDeleted: false,
  ),
];

Future<WebDAVStorage> _configured(
  _FakeServer server, {
  bool encryption = false,
  String? passphrase,
}) async {
  final storage = WebDAVStorage(client: MockClient(server.handle));
  await storage.configure(
    baseUrl: 'https://cloud.example.com/dav/',
    username: server.user,
    password: server.password,
    folder: 'kmemo/notes',
    encryptionEnabled: encryption,
    passphrase: passphrase,
  );
  return storage;
}

void main() {
  group('upload retries', () {
    test('a 4xx is not retried', () async {
      // A wrong folder or password answers 405/403: repeating the request
      // cannot succeed, and it made a misconfigured sync look very slow.
      final server = _FakeServer()..putStatus = 405;
      final storage = await _configured(server);

      await expectLater(
        storage.uploadMemo(_memo(), _blocks()),
        throwsA(isA<RemoteHttpException>()),
      );
      expect(server.requests.where((r) => r.startsWith('PUT')).length, 1);
    });

    test('transient statuses are worth a retry', () {
      expect(RemoteHttpException(408, '').isRetryable, isTrue);
      expect(RemoteHttpException(429, '').isRetryable, isTrue);
      expect(RemoteHttpException(500, '').isRetryable, isTrue);
      expect(RemoteHttpException(503, '').isRetryable, isTrue);
      expect(RemoteHttpException(401, '').isRetryable, isFalse);
      expect(RemoteHttpException(403, '').isRetryable, isFalse);
      expect(RemoteHttpException(405, '').isRetryable, isFalse);
      expect(RemoteHttpException(422, '').isRetryable, isFalse);
    });
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    EncryptionService.instance.disable();
  });

  group('normalizeWebdavUrl', () {
    test('assumes https when the scheme is missing', () {
      expect(
        normalizeWebdavUrl('cloud.example.com/dav'),
        'https://cloud.example.com/dav/',
      );
      expect(
        normalizeWebdavUrl('  nas.local:5006  '),
        'https://nas.local:5006/',
      );
    });

    test('keeps an explicit scheme (http included)', () {
      expect(
        normalizeWebdavUrl('http://192.168.1.10:5005'),
        'http://192.168.1.10:5005/',
      );
      expect(
        normalizeWebdavUrl('https://cloud.example.com/dav'),
        'https://cloud.example.com/dav/',
      );
    });

    test('an empty value stays empty', () {
      expect(normalizeWebdavUrl('   '), '');
    });
  });

  test('configure accepts a URL without scheme and normalises it', () async {
    final server = _FakeServer();
    final storage = WebDAVStorage(client: MockClient(server.handle));
    await storage.configure(
      baseUrl: 'cloud.example.com/dav',
      username: server.user,
      password: server.password,
      folder: 'kmemo/notes',
      encryptionEnabled: false,
    );

    expect(storage.baseUrl, 'https://cloud.example.com/dav/');

    await storage.uploadMemo(_memo(), _blocks());
    expect(
      server.requests,
      contains(
        'PUT /dav/kmemo/notes/11111111-1111-1111-1111-111111111111.json',
      ),
    );
  });

  test('configure marks the storage as ready and keeps the password', () async {
    final server = _FakeServer();
    final storage = await _configured(server);

    expect(storage.isConfigured, isTrue);
    expect(storage.baseUrl, 'https://cloud.example.com/dav/');
    expect(storage.username, 'maria');
    expect(storage.hasPassword, isTrue);
    expect(storage.folder, 'kmemo/notes');
    expect(storage.supportsVersionHistory, isFalse);
  });

  test('upload creates the folders and PUTs the note payload', () async {
    final server = _FakeServer();
    final storage = await _configured(server);

    final id = await storage.uploadMemo(_memo(), _blocks());

    expect(id, 'kmemo/notes/11111111-1111-1111-1111-111111111111.json');
    expect(
      server.requests,
      containsAllInOrder([
        'MKCOL /dav/kmemo/',
        'MKCOL /dav/kmemo/notes/',
        'PUT /dav/kmemo/notes/11111111-1111-1111-1111-111111111111.json',
      ]),
    );

    final body = utf8.decode(
      server
          .files['/dav/kmemo/notes/11111111-1111-1111-1111-111111111111.json']!,
    );
    final payload = jsonDecode(body) as Map<String, dynamic>;
    expect((payload['memo'] as Map)['title'], 'Shopping list');
    expect((payload['memo'] as Map)['isPinned'], isTrue);
    expect((payload['blocks'] as List).first['type'], 'checklist');
  });

  test(
    'listRemoteMemos parses PROPFIND and ignores folders and other files',
    () async {
      final server = _FakeServer();
      final storage = await _configured(server);
      await storage.uploadMemo(_memo(), _blocks());
      server.files['/dav/kmemo/notes/readme.txt'] = utf8.encode('not a note');

      final notes = await storage.listRemoteMemos();

      expect(notes, hasLength(1));
      expect(notes.single.name, '11111111-1111-1111-1111-111111111111.json');
      expect(
        notes.single.remoteFileId,
        'kmemo/notes/11111111-1111-1111-1111-111111111111.json',
      );
      expect(notes.single.updatedAt.year, 2015);
    },
  );

  test('download returns the note and its blocks', () async {
    final server = _FakeServer();
    final storage = await _configured(server);
    final id = await storage.uploadMemo(_memo(), _blocks());

    final downloaded = await storage.downloadMemo(id!);

    expect(downloaded, isNotNull);
    expect(downloaded!.memo.title, 'Shopping list');
    expect(downloaded.memo.colorIndex, 4);
    expect(downloaded.blocks.single.type, BlockType.checklist);
    expect(downloaded.blocks.single.content['text'], 'Coffee');
  });

  test('delete removes the remote file', () async {
    final server = _FakeServer();
    final storage = await _configured(server);
    final id = await storage.uploadMemo(_memo(), _blocks());

    await storage.deleteMemo(id!);

    expect(server.files, isEmpty);
    expect(server.requests.last, startsWith('DELETE /dav/kmemo/notes/'));
  });

  group('uploadFile', () {
    test('PUTs the file into the notes folder', () async {
      final server = _FakeServer();
      final storage = await _configured(server);

      final remoteId = await storage.uploadFile(
        fileName: 'Reuniao.docx',
        bytes: utf8.encode('docx-bytes'),
      );

      expect(remoteId, 'kmemo/notes/Reuniao.docx');
      expect(server.requests, contains('PUT /dav/kmemo/notes/Reuniao.docx'));
      expect(
        utf8.decode(server.files['/dav/kmemo/notes/Reuniao.docx']!),
        'docx-bytes',
      );
    });

    test('is not encrypted even when encryption is enabled', () async {
      final server = _FakeServer();
      final storage = await _configured(
        server,
        encryption: true,
        passphrase: 'correct horse battery staple',
      );

      await storage.uploadFile(
        fileName: 'export.docx',
        bytes: utf8.encode('plain document'),
      );

      // The .docx export is a user-requested document, not the note payload.
      expect(
        utf8.decode(server.files['/dav/kmemo/notes/export.docx']!),
        'plain document',
      );
    });

    test('returns null when the backend is not configured', () async {
      final storage = WebDAVStorage(
        client: MockClient((_) async {
          fail('no request expected');
        }),
      );

      expect(
        await storage.uploadFile(fileName: 'x.docx', bytes: const [1, 2, 3]),
        isNull,
      );
    });

    test('rejects a file name that would escape the notes folder', () async {
      final server = _FakeServer();
      final storage = await _configured(server);

      expect(
        () => storage.uploadFile(
          fileName: '../segredo.docx',
          bytes: const [1, 2, 3],
        ),
        throwsArgumentError,
      );
      expect(server.files, isEmpty);
    });
  });

  test('upload refuses to write plain text when encryption is on', () async {
    final server = _FakeServer();
    final storage = await _configured(server, encryption: true);

    expect(storage.encryptionEnabled, isTrue);
    expect(EncryptionService.instance.isEnabled, isFalse);

    await expectLater(
      storage.uploadMemo(_memo(), _blocks()),
      throwsA(isA<StateError>()),
    );
    expect(server.files, isEmpty);
  });

  test('encrypted notes round-trip and are unreadable on the server', () async {
    final server = _FakeServer();
    final storage = await _configured(
      server,
      encryption: true,
      passphrase: 'correct horse battery staple',
    );

    final id = await storage.uploadMemo(_memo(), _blocks());
    final raw = utf8.decode(
      server
          .files['/dav/kmemo/notes/11111111-1111-1111-1111-111111111111.json']!,
    );

    expect(raw, isNot(contains('Shopping list')));
    expect(raw, contains(':')); // iv:ciphertext

    final downloaded = await storage.downloadMemo(id!);
    expect(downloaded!.memo.title, 'Shopping list');
  });

  test(
    'wrong passphrase fails to decrypt instead of returning garbage',
    () async {
      final server = _FakeServer();
      final writer = await _configured(
        server,
        encryption: true,
        passphrase: 'first passphrase',
      );
      final id = await writer.uploadMemo(_memo(), _blocks());

      final read = WebDAVStorage(client: MockClient(server.handle));
      await read.configure(
        baseUrl: 'https://cloud.example.com/dav/',
        username: server.user,
        password: server.password,
        folder: 'kmemo/notes',
        encryptionEnabled: true,
      );
      // The configuration loaded the right passphrase; force a wrong one, as a
      // user typing a different passphrase would.
      EncryptionService.instance.enable('another passphrase');

      expect(await read.downloadMemo(id!), isNull);
    },
  );

  test('testConnectionWith reports bad credentials without saving', () async {
    final server = _FakeServer();
    final storage = await _configured(server);

    await expectLater(
      storage.testConnectionWith(
        baseUrl: 'https://cloud.example.com/dav/',
        username: server.user,
        password: 'wrong',
      ),
      throwsA(isA<Exception>()),
    );

    await storage.testConnectionWith(
      baseUrl: 'https://cloud.example.com/dav/',
      username: server.user,
      password: server.password,
    );
  });

  test('the destination folder has no default', () async {
    // A silent default wrote a new note library into a folder nobody chose.
    final storage = WebDAVStorage(
      client: MockClient((_) async => http.Response('', 200)),
    );
    expect(storage.folder, isEmpty);

    await expectLater(
      storage.configure(
        baseUrl: 'https://cloud.example.com/dav/',
        username: 'maria',
        password: 'secret',
        folder: '   ',
        encryptionEnabled: false,
      ),
      throwsArgumentError,
    );
    expect(storage.folder, isEmpty);
    expect(storage.isConfigured, isFalse);
  });

  group('request timeout', () {
    test('a server that never answers fails with a clear error', () async {
      // A blocked or closed port swallows the connection instead of refusing
      // it: without a limit the call waits for the system timeout.
      final storage = WebDAVStorage(
        client: MockClient((_) => Completer<http.Response>().future),
        requestTimeout: const Duration(milliseconds: 100),
      );
      await storage.configure(
        baseUrl: 'https://silent.example.com/',
        username: 'maria',
        password: 'secret',
        folder: 'kmemo/notes',
        encryptionEnabled: false,
      );

      await expectLater(
        storage.testConnectionWith(
          baseUrl: 'https://silent.example.com/',
          username: 'maria',
          password: 'secret',
        ),
        throwsA(
          isA<RemoteTimeoutException>().having(
            (e) => e.timeout,
            'timeout',
            const Duration(milliseconds: 100),
          ),
        ),
      );
    });
  });

  group('attachments', () {
    test(
      'are written under the notes folder and can be listed and removed',
      () async {
        final server = _FakeServer();
        final storage = await _configured(server);

        final remoteId = await storage.uploadAttachment('photo-1', [1, 2, 3]);
        const file = '/dav/kmemo/notes/attachments/photo-1.kmemo';
        expect(remoteId, 'kmemo/notes/attachments/photo-1.kmemo');
        expect(server.files[file], [1, 2, 3]);
        // The subfolder is created inside the notes folder, so the notes listing
        // still sees a single ignored entry.
        expect(
          server.collections.any((c) => c.endsWith('kmemo/notes/attachments/')),
          isTrue,
        );

        final listed = await storage.listRemoteAttachments();
        expect(listed.single.name, 'photo-1.kmemo');
        expect(await storage.downloadAttachment('photo-1'), [1, 2, 3]);

        await storage.deleteAttachment(listed.single.remoteFileId);
        expect(server.files.containsKey(file), isFalse);
        expect(await storage.listRemoteAttachments(), isEmpty);
      },
    );

    test('a missing attachment answers 404, not a generic failure', () async {
      final server = _FakeServer();
      final storage = await _configured(server);

      await expectLater(
        storage.downloadAttachment('nope'),
        throwsA(
          isA<RemoteHttpException>().having(
            (e) => e.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    });
  });
}
