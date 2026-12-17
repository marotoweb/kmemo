// lib/services/encryption_service.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter/foundation.dart' show debugPrint;

/// Optional encryption service for notes before sending to the cloud.
///
/// When the user sets a passphrase, each note's content is
/// encrypted on the client before upload and decrypted after download.
/// Without a passphrase, notes are stored in plain text (JSON).
class EncryptionService {
  EncryptionService._();

  static EncryptionService? _instance;
  static EncryptionService get instance => _instance ??= EncryptionService._();

  enc.Encrypter? _encrypter;
  bool _enabled = false;

  /// Enables encryption with the provided passphrase.
  ///
  /// An empty passphrase is ignored: it would encrypt with a key made of 32
  /// spaces, and the note would look unencrypted on the next start (the empty
  /// value is what "no passphrase saved" means). Leaving encryption disabled
  /// makes the upload guard refuse to write anything in plain text.
  void enable(String passphrase) {
    if (passphrase.trim().isEmpty) {
      debugPrint(
        '[EncryptionService] enable(): empty passphrase ignored, '
        'encryption stays disabled',
      );
      return;
    }
    final key = enc.Key.fromUtf8(passphrase.padRight(32).substring(0, 32));
    _encrypter = enc.Encrypter(enc.AES(key));
    _enabled = true;
  }

  /// Disables encryption.
  void disable() {
    _encrypter = null;
    _enabled = false;
  }

  bool get isEnabled => _enabled && _encrypter != null;

  /// Encrypts a string. Returns the original string if encryption is disabled.
  String encrypt(String plaintext) {
    if (!_enabled || _encrypter == null) {
      return plaintext;
    }
    final iv = enc.IV.fromSecureRandom(16);
    final encrypted = _encrypter!.encrypt(plaintext, iv: iv);
    return '${base64UrlEncode(iv.bytes)}:${base64UrlEncode(encrypted.bytes)}';
  }

  /// Whether [text] has the `iv:ciphertext` shape written by [encrypt].
  ///
  /// Lets the sync tell an encrypted remote copy from a plain one without
  /// needing the passphrase. A JSON payload never has this shape: it starts
  /// with `{` and contains more than one colon.
  static bool looksEncrypted(String text) {
    final parts = text.split(':');
    if (parts.length != 2) return false;
    try {
      return base64Url.decode(parts[0]).length == 16;
    } catch (_) {
      return false;
    }
  }

  /// Decrypts a string. Returns the original string if encryption is disabled.
  /// Returns null if decryption fails (wrong passphrase or corrupted data).
  String? tryDecrypt(String ciphertext) {
    if (!_enabled || _encrypter == null) {
      return ciphertext;
    }
    try {
      final parts = ciphertext.split(':');
      if (parts.length != 2) {
        return ciphertext; // may be non-encrypted text
      }
      final iv = enc.IV(base64Url.decode(parts[0]));
      final encrypted = enc.Encrypted(base64Url.decode(parts[1]));
      return _encrypter!.decrypt(encrypted, iv: iv);
    } catch (e) {
      debugPrint('[EncryptionService] Failed to decrypt: $e');
      return null;
    }
  }

  /// Decrypts a string. Returns the original string if encryption is disabled or if decryption fails (wrong passphrase or corrupted data).
  String decrypt(String ciphertext) {
    final result = tryDecrypt(ciphertext);
    return result ?? ciphertext;
  }

  // ---------------------------------------------------------------------
  // Binary payloads (image attachments)
  // ---------------------------------------------------------------------

  /// Header of an encrypted attachment file.
  ///
  /// An attachment is a JPEG/PNG, so the `iv:ciphertext` text shape of a note
  /// cannot be used. A fixed six-byte magic lets a reader tell an encrypted
  /// file from a plain image without the passphrase; the 16-byte IV follows it
  /// and the AES-CBC ciphertext comes after that.
  static const List<int> attachmentMagic = <int>[
    0x4B, // K
    0x4D, // M
    0x45, // E
    0x4D, // M
    0x4F, // O
    0x31, // 1
  ];

  static const int _attachmentIvLength = 16;

  /// Key for [passphrase], shared by the sync session and the backup files.
  ///
  /// An empty passphrase is refused: it would derive a key of 32 spaces and
  /// produce a file that nothing can open, because "no passphrase" is what an
  /// empty value means everywhere else.
  static enc.Encrypter encrypterFor(String passphrase) {
    if (passphrase.trim().isEmpty) {
      throw ArgumentError.value(passphrase, 'passphrase', 'must not be empty');
    }
    final key = enc.Key.fromUtf8(passphrase.padRight(32).substring(0, 32));
    return enc.Encrypter(enc.AES(key));
  }

  /// Encrypts [data] with [passphrase] outside the sync session.
  ///
  /// A local backup can be protected even when the sync is off or not
  /// configured, so it must not depend on the passphrase enabled in
  /// [EncryptionService.instance].
  static List<int> encryptBytesWith(String passphrase, List<int> data) {
    final encrypter = encrypterFor(passphrase);
    final iv = enc.IV.fromSecureRandom(_attachmentIvLength);
    final encrypted = encrypter.encryptBytes(data, iv: iv);
    return <int>[...attachmentMagic, ...iv.bytes, ...encrypted.bytes];
  }

  /// Decrypts a `KMEMO1` file with [passphrase].
  ///
  /// Returns [data] untouched when it is not encrypted, and null when the
  /// passphrase is wrong or the data is corrupt.
  static List<int>? tryDecryptBytesWith(String passphrase, List<int> data) {
    if (!looksEncryptedBytes(data)) return data;
    try {
      final encrypter = encrypterFor(passphrase);
      final iv = enc.IV(
        Uint8List.fromList(
          data.sublist(
            attachmentMagic.length,
            attachmentMagic.length + _attachmentIvLength,
          ),
        ),
      );
      final ciphertext = enc.Encrypted(
        Uint8List.fromList(
          data.sublist(attachmentMagic.length + _attachmentIvLength),
        ),
      );
      return encrypter.decryptBytes(ciphertext, iv: iv);
    } catch (e) {
      debugPrint('[EncryptionService] Failed to decrypt with a passphrase: $e');
      return null;
    }
  }

  /// Whether [data] carries the header written by [encryptBytes].
  static bool looksEncryptedBytes(List<int> data) {
    if (data.length <= attachmentMagic.length + _attachmentIvLength) {
      return false;
    }
    for (var i = 0; i < attachmentMagic.length; i++) {
      if (data[i] != attachmentMagic[i]) return false;
    }
    return true;
  }

  /// Encrypts [data] for the remote storage. Returns it untouched when
  /// encryption is disabled.
  List<int> encryptBytes(List<int> data) {
    if (!_enabled || _encrypter == null) return data;
    final iv = enc.IV.fromSecureRandom(_attachmentIvLength);
    final encrypted = _encrypter!.encryptBytes(data, iv: iv);
    return <int>[...attachmentMagic, ...iv.bytes, ...encrypted.bytes];
  }

  /// Decrypts an attachment file.
  ///
  /// Returns [data] untouched when it is not encrypted. Returns null when it is
  /// encrypted and the passphrase is missing or wrong: the caller must keep the
  /// file out of the note and retry later instead of storing garbage.
  List<int>? tryDecryptBytes(List<int> data) {
    if (!looksEncryptedBytes(data)) return data;
    if (!_enabled || _encrypter == null) return null;
    try {
      final iv = enc.IV(
        Uint8List.fromList(
          data.sublist(
            attachmentMagic.length,
            attachmentMagic.length + _attachmentIvLength,
          ),
        ),
      );
      final ciphertext = enc.Encrypted(
        Uint8List.fromList(
          data.sublist(attachmentMagic.length + _attachmentIvLength),
        ),
      );
      return _encrypter!.decryptBytes(ciphertext, iv: iv);
    } catch (e) {
      debugPrint('[EncryptionService] Failed to decrypt attachment: $e');
      return null;
    }
  }
}
