// test/attachment_payload_test.dart

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/models/attachment_paths.dart';
import 'package:kmemo/services/encryption_service.dart';
import 'package:kmemo/services/memo_serialization.dart';

Uint8List _jpeg() => Uint8List.fromList(<int>[
  0xFF,
  0xD8,
  0xFF,
  0xE0,
  0x00,
  0x10,
  0x4A,
  0x46,
  0x49,
  0x46,
]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(EncryptionService.instance.disable);
  tearDown(EncryptionService.instance.disable);

  group('attachment encoding', () {
    test('writes plain bytes when encryption is off', () {
      final encoded = encodeAttachment(_jpeg(), encryptionRequired: false);
      expect(encoded, _jpeg());
      expect(attachmentLooksEncrypted(encoded), isFalse);
    });

    test('refuses to write a plain photo when encryption is required', () {
      expect(
        () => encodeAttachment(_jpeg(), encryptionRequired: true),
        throwsStateError,
      );
    });

    test('encrypted bytes carry the magic and round trip', () {
      EncryptionService.instance.enable('a passphrase for the photos');
      final encoded = encodeAttachment(_jpeg(), encryptionRequired: true);

      expect(attachmentLooksEncrypted(encoded), isTrue);
      // Magic, IV and ciphertext: more than the plain file, and not it.
      expect(encoded.length, greaterThan(_jpeg().length));
      expect(encoded.sublist(0, 6), EncryptionService.attachmentMagic);

      final decoded = decodeAttachment(encoded);
      expect(decoded, _jpeg());
    });

    test('an encrypted file cannot be read without the passphrase', () {
      EncryptionService.instance.enable('the right passphrase');
      final encoded = encodeAttachment(_jpeg(), encryptionRequired: true);

      EncryptionService.instance.disable();
      expect(decodeAttachment(encoded), isNull);

      EncryptionService.instance.enable('the wrong passphrase');
      expect(decodeAttachment(encoded), isNull);
    });

    test('a plain photo is read without a passphrase', () {
      final encoded = encodeAttachment(_jpeg(), encryptionRequired: false);
      expect(decodeAttachment(encoded), _jpeg());
    });
  });

  group('attachment paths', () {
    test('the id is the file name without the extension', () {
      expect(attachmentIdFromPath('attachments/memo-1/8f3a.jpg'), '8f3a');
      expect(attachmentIdFromPath(r'attachments\memo-1\8f3a.png'), '8f3a');
    });

    test('the remote name is neutral and reversible', () {
      final name = attachmentRemoteName('8f3a');
      expect(name, '8f3a.kmemo');
      expect(attachmentIdFromRemoteName(name), '8f3a');
      expect(attachmentIdFromRemoteName('memo.json'), isNull);
    });

    test('a malformed list reads as empty instead of throwing', () {
      expect(attachmentPathsFromJson('not json'), isEmpty);
      expect(attachmentPathsFromJson('[]'), isEmpty);
      expect(attachmentPathsFromJson('["attachments/a/b.jpg"]'), [
        'attachments/a/b.jpg',
      ]);
    });

    test('paths outside the attachments folder are dropped', () {
      expect(isSafeAttachmentPath('attachments/a/b.jpg'), isTrue);
      expect(isSafeAttachmentPath('kmemo.sqlite'), isFalse);
      expect(isSafeAttachmentPath('../kmemo.sqlite'), isFalse);
      expect(isSafeAttachmentPath('attachments/../../kmemo.sqlite'), isFalse);
      expect(isSafeAttachmentPath('/etc/passwd'), isFalse);
      expect(isSafeAttachmentPath(r'C:\Users\b.jpg'), isFalse);
      expect(isSafeAttachmentPath(r'\\\\server\\share\\b.jpg'), isFalse);

      expect(
        attachmentPathsFromJson(
          '["attachments/a/b.jpg","../../kmemo.sqlite","/etc/passwd",'
          '"attachments/../x.jpg","attachments/c/d.png"]',
        ),
        ['attachments/a/b.jpg', 'attachments/c/d.png'],
      );
    });
  });
}
