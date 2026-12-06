// test/tags_test.dart

import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/database/database.dart';
import 'package:kmemo/l10n/app_localizations_en.dart';
import 'package:kmemo/l10n/app_localizations_fr.dart';
import 'package:kmemo/l10n/app_localizations_pt.dart';
import 'package:kmemo/models/tags.dart';
import 'package:kmemo/providers/memo_provider.dart';
import 'package:kmemo/services/encryption_service.dart';
import 'package:kmemo/services/tag_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    EncryptionService.instance.disable();
  });

  test('a tag with no notes does not read as one note', () {
    // Portuguese and French treat 0 as the "one" plural category, so the
    // zero branch has to be explicit or the row says "1 nota" for no notes.
    expect(AppLocalizationsPt().tagsNoteCount(0), 'Sem notas');
    expect(AppLocalizationsEn().tagsNoteCount(0), 'No notes');
    expect(AppLocalizationsFr().tagsNoteCount(0), 'Aucune note');
    expect(AppLocalizationsPt().tagsNoteCount(1), '1 nota');
    expect(AppLocalizationsPt().tagsNoteCount(2), '2 notas');
  });

  test('tagKey folds case, accents and spaces', () {
    expect(tagKey('  Casa  '), 'casa');
    expect(tagKey('CÁSA'), 'casa');
    expect(tagKey('Casa da Praia'), 'casa da praia');
    expect(tagKey('  Casa   da   Praia '), 'casa da praia');
    expect(tagKey('Ação'), 'acao');
    expect(tagKey('Straße'), 'strasse');
  });

  test('the config round-trips plain and encrypted', () {
    final now = DateTime.utc(2026, 12, 5, 10);
    final tags = [
      Tag(
        id: 'tag-1',
        name: 'Casa',
        key: 'casa',
        color: 3,
        createdAt: now,
        changedAt: now,
        deletedAt: null,
      ),
      Tag(
        id: 'tag-2',
        name: 'Ideias',
        key: 'ideias',
        color: null,
        createdAt: now,
        changedAt: now,
        deletedAt: null,
      ),
    ];

    final plain = decodeTagConfig(
      encodeTagConfig(tags, encryptionRequired: false),
    );
    expect(plain, isNotNull);
    expect(plain!.encrypted, isFalse);
    expect(plain.tags.first.id, 'tag-1');
    expect(plain.tags.first.name, 'Casa');
    expect(plain.tags.last.color, isNull);

    EncryptionService.instance.enable('segredo123');
    final encryptedBytes = encodeTagConfig(tags, encryptionRequired: true);
    // The header is readable and says the body is encrypted.
    expect(String.fromCharCodes(encryptedBytes), contains('"e2ee":true'));
    expect(String.fromCharCodes(encryptedBytes), isNot(contains('Casa')));
    final encrypted = decodeTagConfig(encryptedBytes);
    expect(encrypted, isNotNull);
    expect(encrypted!.encrypted, isTrue);
    expect(encrypted.tags.first.name, 'Casa');
  });

  test('the readable header tells whether the passphrase is needed', () {
    final now = DateTime.utc(2026, 12, 5, 10);
    final tags = [
      Tag(
        id: 'tag-1',
        name: 'Casa',
        key: 'casa',
        color: 3,
        createdAt: now,
        changedAt: now,
        deletedAt: null,
      ),
    ];

    expect(
      tagConfigRequiresPassphrase(
        encodeTagConfig(tags, encryptionRequired: false),
      ),
      isFalse,
    );
    EncryptionService.instance.enable('segredo123');
    expect(
      tagConfigRequiresPassphrase(
        encodeTagConfig(tags, encryptionRequired: true),
      ),
      isTrue,
    );
    expect(tagConfigRequiresPassphrase(utf8.encode('not a config')), isFalse);
  });

  test('a remote tag with the same name adopts its uuid', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final provider = MemoProvider(db);

    final memo = await provider.createNewMemo();
    await db.saveMemoRow(memo.copyWith(isSynced: true));
    final local = await provider.createTag('Home', color: 1);
    await provider.setMemoTags(memo.uuid, [local.id]);

    final at = DateTime.utc(2026, 12, 5, 18);
    await provider.mergeTagConfig([
      TagConfigEntry(
        id: 'remote-home',
        name: 'Home',
        key: 'home',
        color: 5,
        createdAt: at,
        changedAt: at,
      ),
    ]);

    // The local row is replaced by the remote uuid, the link moves and the
    // note is marked for sync because its payload now carries the new id.
    expect(await db.tagById(local.id), isNull);
    expect((await db.tagById('remote-home'))!.color, 5);
    expect((await provider.loadTagsFor(memo.uuid)).single.id, 'remote-home');
    final stored = await (db.select(
      db.memos,
    )..where((t) => t.uuid.equals(memo.uuid))).getSingle();
    expect(stored.isSynced, isFalse);
  });

  test('the tags are created, renamed, deduplicated and deleted', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final provider = MemoProvider(db);

    final memo = await provider.createNewMemo();
    final casa = await provider.createTag('Casa', color: 3);
    expect(casa.key, 'casa');
    expect(casa.id, isNotEmpty);

    // The same normalised name returns the existing tag.
    final again = await provider.createTag('casa');
    expect(again.id, casa.id);

    // No colour given: the tag is created without a colour.
    final ideas = await provider.createTag('Ideias');
    expect(ideas.color, isNull);

    await provider.setMemoTags(memo.uuid, [casa.id]);
    expect((await provider.loadTagsFor(memo.uuid)).map((t) => t.name), [
      'Casa',
    ]);
    final counts = await provider.allTagsWithCounts();
    expect(counts.firstWhere((entry) => entry.tag.id == casa.id).count, 1);

    // The home search matches the tag name as well as the note content.
    expect(
      (await provider.searchMemos('casa')).map((m) => m.uuid),
      contains(memo.uuid),
    );
    expect(
      (await provider.searchMemos('cas')).map((m) => m.uuid),
      contains(memo.uuid),
    );

    // Renaming is metadata: the note keeps the same id.
    await provider.updateTag(casa.id, name: 'Lar', color: 5);
    final renamed = (await provider.loadTagsFor(memo.uuid)).single;
    expect(renamed.id, casa.id);
    expect(renamed.name, 'Lar');
    expect(renamed.color, 5);

    // A rename to an existing name is refused.
    final work = await provider.createTag('Trabalho');
    await expectLater(
      provider.updateTag(casa.id, name: 'Trabalho'),
      throwsStateError,
    );

    // Deleting leaves a tombstone and removes the links.
    await provider.deleteTag(work.id);
    final tombstone = await db.tagByKey('trabalho');
    expect(tombstone, isNotNull);
    expect(tombstone!.deletedAt, isNotNull);

    await provider.deleteTag(casa.id);
    expect(await provider.loadTagsFor(memo.uuid), isEmpty);
  });
}
