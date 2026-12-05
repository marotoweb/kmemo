// lib/services/kdrive_storage.dart

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../database/database.dart';
import 'encryption_service.dart';
import '../../models/attachment_paths.dart';
import 'memo_serialization.dart';
import 'tag_config.dart';
import 'remote_http_client.dart';
import 'secret_store.dart';
import 'storage_repository.dart';

const String _apiBase = 'https://api.infomaniak.com';

const String _prefsToken = 'infomaniak_token';
const String _prefsDriveId = 'infomaniak_drive_id';
const String _prefsRemoteFolder = 'infomaniak_remote_folder';
const String _prefsFolderId = 'infomaniak_folder_id';
const String _prefsFolderName = 'infomaniak_folder_name';
const String _prefsFolderPath = 'infomaniak_folder_path';
const String _prefsEncryptionEnabled = 'infomaniak_encryption_enabled';
const String _prefsEncryptionPassphrase = 'infomaniak_encryption_passphrase';
const String _prefsLastSync = 'infomaniak_last_sync';

/// Default folder inside kDrive where kMemo notes are stored.
const String _defaultRemoteFolder = 'kmemo/notes';

/// Minimum interval between automatic syncs (respects the 60 req/min rate limit).
const Duration _minSyncInterval = Duration(seconds: 5);

class KDriveStorage extends StorageRepository {
  KDriveStorage({
    http.Client? client,
    FlutterSecureStorage? secureStorage,
    this.requestTimeout = _defaultRequestTimeout,
  }) : _client = TimeoutClient(
         client ?? http.Client(),
         timeout: requestTimeout,
       ),
       _secureStorage = SecretStore(secureStorage);

  /// How long a request may wait for the server before it fails.
  static const Duration _defaultRequestTimeout = Duration(seconds: 20);
  final Duration requestTimeout;

  final http.Client _client;
  final SecretStore _secureStorage;

  String? _token;
  int? _driveId;
  String? _folderId;
  String? _folderName;
  List<Map<String, String>> _folderPath = [];
  String _remoteFolder = _defaultRemoteFolder;
  bool _encryptionEnabled = false;
  DateTime? _lastSync;

  @override
  bool get isConfigured => _token != null && _driveId != null;

  @override
  String get storageName => 'kDrive';

  @override
  String get backendId => kSyncBackendKDrive;

  /// Selected drive id (null if not configured).
  int? get driveId => _driveId;

  /// Selected destination folder id (null if not configured).
  String? get folderId => _folderId;

  /// Selected destination folder name (for display to the user).
  String? get folderName => _folderName;

  /// Breadcrumb path of the selected destination folder.
  List<Map<String, String>> get folderPath => _folderPath;

  /// Configured remote folder (path or numeric id).
  String get remoteFolder => _remoteFolder;

  /// Indicates whether encryption is active.
  @override
  bool get encryptionEnabled => _encryptionEnabled;

  @override
  bool get supportsVersionHistory => true;

  /// Last full sync date/time.
  @override
  DateTime? get lastSync => _lastSync;

  /// Loads the saved configuration.
  ///
  /// [applyEncryption] is false when this is not the active backend: the
  /// passphrase belongs to whichever backend syncs, so loading it here would
  /// switch [EncryptionService] behind the active backend's back.
  @override
  Future<void> init({bool applyEncryption = true}) async {
    final prefs = await SharedPreferences.getInstance();
    _token = await _secureStorage.read(key: _prefsToken);

    // Read driveId: may be stored as int (old version) or String (new version)
    final driveIdRaw = prefs.get(_prefsDriveId);
    if (driveIdRaw is int) {
      _driveId = driveIdRaw;
    } else if (driveIdRaw is String) {
      _driveId = int.tryParse(driveIdRaw);
    } else {
      _driveId = null;
    }

    _folderId = prefs.getString(_prefsFolderId);
    _folderName = prefs.getString(_prefsFolderName);
    final folderPathRaw = prefs.getString(_prefsFolderPath);
    if (folderPathRaw != null && folderPathRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(folderPathRaw) as List<dynamic>;
        _folderPath = decoded
            .map((e) => Map<String, String>.from(e as Map))
            .toList();
      } catch (_) {
        _folderPath = [];
      }
    }
    if (_folderId == null || _folderId!.isEmpty) {
      _folderId = '5';
      _folderName = _folderName ?? 'Private';
      await prefs.setString(_prefsFolderId, _folderId!);
      await prefs.setString(_prefsFolderName, _folderName!);
    }
    _remoteFolder = prefs.getString(_prefsRemoteFolder) ?? _defaultRemoteFolder;
    _encryptionEnabled = prefs.getBool(_prefsEncryptionEnabled) ?? false;

    final lastSyncMs = prefs.getInt(_prefsLastSync);
    if (lastSyncMs != null) {
      _lastSync = DateTime.fromMillisecondsSinceEpoch(lastSyncMs);
    }

    debugPrint('[KDriveStorage] init(): READING from prefs...');
    debugPrint(
      // Never log the token itself: logcat is readable by other tools.
      '[KDriveStorage] init(): token=${_token != null ? 'present' : 'null'}, '
      'driveId_raw=$driveIdRaw (${driveIdRaw.runtimeType}), '
      'folderId_raw=$_folderId, remoteFolder_raw=$_remoteFolder, '
      'encryptionEnabled_raw=$_encryptionEnabled, lastSync_raw=$_lastSync',
    );
    debugPrint(
      '[KDriveStorage] init(): driveId=$_driveId, remoteFolder=$_remoteFolder, '
      'encryptionEnabled=$_encryptionEnabled, lastSync=$_lastSync',
    );

    if (_encryptionEnabled && applyEncryption) {
      final passphrase = await _secureStorage.read(
        key: _prefsEncryptionPassphrase,
      );
      if (passphrase != null && passphrase.isNotEmpty) {
        EncryptionService.instance.enable(passphrase);
        debugPrint(
          '[KDriveStorage] init(): passphrase loaded from secure storage',
        );
      } else {
        debugPrint(
          '[KDriveStorage] init(): encryption enabled but no passphrase found',
        );
      }
    }
  }

  /// Temporarily sets the OAuth token to allow account
  /// and drive discovery before full configuration.
  Future<void> setToken(String token) async {
    _token = token;
    await _secureStorage.write(key: _prefsToken, value: token);
    debugPrint('[KDriveStorage] setToken(): token saved to secure storage');
  }

  /// Reads the token stored in secure storage.
  Future<String?> getStoredToken() async {
    final token = await _secureStorage.read(key: _prefsToken);
    debugPrint(
      '[KDriveStorage] getStoredToken(): token=${token != null ? 'present (length=${token.length})' : 'null'}',
    );
    return token;
  }

  /// Reads the stored encryption passphrase (if any).
  @override
  Future<String?> getEncryptionPassphrase() async {
    return await _secureStorage.read(key: _prefsEncryptionPassphrase);
  }

  @override
  Future<bool> adoptEncryption(String passphrase) async {
    final pass = passphrase.trim();
    if (pass.isEmpty) return false;
    _encryptionEnabled = true;
    EncryptionService.instance.enable(pass);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsEncryptionEnabled, true);
    return _secureStorage.write(key: _prefsEncryptionPassphrase, value: pass);
  }

  /// Sets only the driveId (without token) to allow listing root folders.
  /// Used when the user selects a drive but has not entered the token yet.
  Future<void> setDriveId(int driveId) async {
    final prefs = await SharedPreferences.getInstance();
    _driveId = driveId;
    await prefs.setString(_prefsDriveId, driveId.toString());
    debugPrint('[KDriveStorage] setDriveId(): driveId=$driveId saved to prefs');
  }

  /// Stores the breadcrumb path of the selected destination folder.
  Future<void> setFolderPath(List<Map<String, dynamic>> path) async {
    final prefs = await SharedPreferences.getInstance();
    _folderPath = path
        .map(
          (e) => {
            'id': e['id']?.toString() ?? '',
            'name': e['name']?.toString() ?? '',
          },
        )
        .toList();
    await prefs.setString(_prefsFolderPath, jsonEncode(_folderPath));
  }

  // ------------------------------------------------------------------------
  // Configuration of storage (token, drive, folder, encryption)
  // ------------------------------------------------------------------------

  Future<void> configure({
    required String token,
    required int driveId,
    required String driveName,
    String remoteFolder = _defaultRemoteFolder,
    String? folderId,
    String? folderName,
    bool encryptionEnabled = false,
    String? encryptionPassphrase,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    debugPrint(
      '[KDriveStorage] configure() INPUT: remoteFolder="$remoteFolder" (empty=${remoteFolder.isEmpty}), folderId=$folderId, folderName=$folderName',
    );

    _token = token;
    _driveId = driveId;
    _folderId = folderId;
    _folderName = folderName;
    _remoteFolder = remoteFolder.isEmpty ? _defaultRemoteFolder : remoteFolder;
    _encryptionEnabled = encryptionEnabled;
    // The attachments folder belongs to the previous destination.
    _attachmentsFolderId = null;
    _attachmentsListing = null;
    _attachmentsListingAt = null;

    debugPrint(
      '[KDriveStorage] configure() BEFORE SAVE: _remoteFolder=$_remoteFolder, _folderId=$_folderId, _folderName=$_folderName',
    );

    // A keychain that cannot store the token must be reported: the
    // configuration would work this session and be gone after a restart.
    if (!await _secureStorage.write(key: _prefsToken, value: token)) {
      throw const SecretStoreUnavailable();
    }
    await prefs.setString(_prefsDriveId, driveId.toString());
    await prefs.setString(_prefsFolderId, _folderId ?? '');
    await prefs.setString(_prefsFolderName, _folderName ?? '');
    await prefs.setString(_prefsRemoteFolder, _remoteFolder);
    await prefs.setBool(_prefsEncryptionEnabled, encryptionEnabled);

    debugPrint(
      '[KDriveStorage] configure() AFTER SAVE: wrote remoteFolder=$_remoteFolder to prefs',
    );

    debugPrint(
      '[KDriveStorage] configure() Verifying: reading back from prefs...',
    );
    final verifyDriveId = prefs.getString(_prefsDriveId);
    final verifyRemoteFolder = prefs.getString(_prefsRemoteFolder);
    final verifyEncryption = prefs.getBool(_prefsEncryptionEnabled);
    debugPrint(
      '[KDriveStorage] configure() Verified: driveId=$verifyDriveId, remoteFolder=$verifyRemoteFolder, encryptionEnabled=$verifyEncryption',
    );

    if (!encryptionEnabled) {
      EncryptionService.instance.disable();
      await _secureStorage.delete(key: _prefsEncryptionPassphrase);
    } else if ((encryptionPassphrase ?? '').trim().isNotEmpty) {
      EncryptionService.instance.enable(encryptionPassphrase!.trim());
      if (!await _secureStorage.write(
        key: _prefsEncryptionPassphrase,
        value: encryptionPassphrase.trim(),
      )) {
        throw const SecretStoreUnavailable();
      }
    } else {
      // The passphrase field is intentionally left empty when the user only
      // changes the token or the folder. Keep the saved passphrase instead of
      // overwriting it with an empty string: an empty key encrypts with 32
      // spaces, and after the next start it looks like "no passphrase", which
      // used to make every upload plain text.
      final stored = await _secureStorage.read(key: _prefsEncryptionPassphrase);
      if (stored != null && stored.isNotEmpty) {
        EncryptionService.instance.enable(stored);
      }
      // If nothing is stored the service stays disabled on purpose: the push
      // guard refuses to upload instead of writing plain text.
    }

    debugPrint(
      '[KDriveStorage] configure(): driveId=$driveId, driveName=$driveName, '
      'remoteFolder=$_remoteFolder, encryptionEnabled=$encryptionEnabled',
    );
    debugPrint(
      '[KDriveStorage] configure(): saved to SharedPreferences and secure storage',
    );
  }

  @override
  Future<void> clearConfiguration() async {
    final prefs = await SharedPreferences.getInstance();
    _token = null;
    _driveId = null;
    _folderId = null;
    _folderPath = [];
    _remoteFolder = _defaultRemoteFolder;
    _encryptionEnabled = false;
    _lastSync = null;
    _attachmentsFolderId = null;
    _attachmentsListing = null;
    _attachmentsListingAt = null;

    await _secureStorage.delete(key: _prefsToken);
    await _secureStorage.delete(key: _prefsEncryptionPassphrase);
    await prefs.remove(_prefsDriveId);
    await prefs.remove(_prefsFolderId);
    await prefs.remove(_prefsFolderPath);
    await prefs.remove(_prefsRemoteFolder);
    await prefs.remove(_prefsEncryptionEnabled);
    await prefs.remove(_prefsLastSync);

    debugPrint('[KDriveStorage] clearConfiguration(): all config cleared');
  }

  // ------------------------------------------------------------------------
  // Discovery of accounts, drives, folders, and files
  // ------------------------------------------------------------------------

  /// Lists the user's Infomaniak accounts (needed to obtain account_id).
  Future<List<Map<String, dynamic>>> listAccounts() async {
    if (_token == null) throw StateError('Token not configured');
    debugPrint('[KDriveStorage] listAccounts(): calling GET /1/accounts');
    return await _request<List<Map<String, dynamic>>>(
      uri: Uri.parse('$_apiBase/1/accounts'),
      method: 'GET',
      parser: (data) =>
          (data['data'] as List<dynamic>).cast<Map<String, dynamic>>(),
    );
  }

  /// Lists the contents of any kDrive folder (files and subfolders).
  /// Useful for hierarchical navigation.
  /// [folderId] is the folder id (use '1' for root).
  Future<List<Map<String, dynamic>>> listFolderContents(String folderId) async {
    if (_driveId == null) throw StateError('Drive not configured');
    debugPrint(
      '[KDriveStorage] listFolderContents($folderId): calling GET /3/drive/$_driveIdValue/files/$folderId/files',
    );
    final files = await _listFolderContentsV3(folderId);
    debugPrint(
      '[KDriveStorage] listFolderContents($folderId): ${files.length} items',
    );
    for (var f in files) {
      debugPrint(
        '[KDriveStorage] listFolderContents($folderId): item id=${f['id']}, name=${f['name']}, type=${f['type']}',
      );
    }
    return files;
  }

  /// Lists only the folders inside the given parent folder.
  Future<List<Map<String, dynamic>>> listFolders(String folderId) async {
    final all = await listFolderContents(folderId);
    final folders = all
        .where((f) {
          final t = f['type']?.toString().toLowerCase();
          return t == 'directory' || t == 'dir' || t == 'folder';
        })
        .cast<Map<String, dynamic>>()
        .toList();
    debugPrint(
      '[KDriveStorage] listFolders($folderId): ${folders.length} folders encontradas',
    );
    for (var f in folders) {
      debugPrint(
        '[KDriveStorage] listFolders($folderId): folder id=${f['id']}, name=${f['name']}',
      );
    }
    return folders;
  }

  /// Creates a new directory inside an existing folder.
  /// [parentId] is the parent folder id (use '1' for root).
  /// [name] is the name of the new folder.
  /// Returns the id of the newly created folder.
  Future<String?> createDirectory(String parentId, String name) async {
    if (_driveId == null) throw StateError('Drive not configured');
    debugPrint(
      '[KDriveStorage] createDirectory($parentId, $name): creating folder...',
    );
    final response = await _client.post(
      Uri.parse('$_apiBase/3/drive/$_driveIdValue/files/$parentId/directory'),
      headers: _authHeaders(),
      body: jsonEncode({'name': name}),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      debugPrint(
        '[KDriveStorage] createDirectory($parentId, $name): status=${response.statusCode} body=${response.body}',
      );
      throw Exception(
        'Failed to create folder: ${response.statusCode} ${response.body}',
      );
    }

    try {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['result'] == 'success') {
        final dirData = data['data'] as Map<String, dynamic>?;
        if (dirData != null && dirData['id'] != null) {
          debugPrint(
            '[KDriveStorage] createDirectory($parentId, $name): created id=${dirData['id']}',
          );
          return dirData['id'].toString();
        }
      }
      throw Exception(
        'Failed to create folder: invalid API response (${response.body})',
      );
    } catch (e) {
      debugPrint(
        '[KDriveStorage] createDirectory($parentId, $name): error: $e',
      );
      rethrow;
    }
  }

  /// Lists the drives accessible to the account, with pagination support.
  /// The Infomaniak API may return paginated results with total/pages/items_per_page fields.
  Future<List<Map<String, dynamic>>> listDrives(int accountId) async {
    if (_token == null) throw StateError('Token not configured');

    final allDrives = <Map<String, dynamic>>[];
    int page = 1;
    int? totalPages;

    while (true) {
      final uri = Uri.parse(
        '$_apiBase/2/drive?account_id=$accountId&page=$page&per_page=100',
      );
      debugPrint(
        '[KDriveStorage] listDrives(account_id=$accountId): calling GET /2/drive page=$page',
      );

      final data = await _request<Map<String, dynamic>>(
        uri: uri,
        method: 'GET',
        parser: (d) => d,
      );

      debugPrint(
        '[KDriveStorage] listDrives(account_id=$accountId): page=$page response keys=${data.keys.toList()}',
      );

      final drivesPage =
          (data['data'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [];
      debugPrint(
        '[KDriveStorage] listDrives(account_id=$accountId): page=$page drives=${drivesPage.length}',
      );
      allDrives.addAll(drivesPage);

      // Check pagination info
      totalPages = data['pages'] as int?;
      final itemsPerPage = data['items_per_page'] as int?;
      final total = data['total'] as int?;

      debugPrint(
        '[KDriveStorage] listDrives(account_id=$accountId): total=$total, items_per_page=$itemsPerPage, pages=$totalPages, accumulated=${allDrives.length}',
      );

      if (totalPages != null && page >= totalPages) break;
      if (drivesPage.isEmpty) break;
      if (itemsPerPage != null && drivesPage.length < itemsPerPage) break;

      page++;
      if (page > 10) {
        debugPrint(
          '[KDriveStorage] listDrives(account_id=$accountId): safety limit reached (10 pages)',
        );
        break;
      }
    }

    debugPrint(
      '[KDriveStorage] listDrives(account_id=$accountId): total drives found=${allDrives.length}',
    );
    for (var d in allDrives) {
      debugPrint(
        '[KDriveStorage] listDrives(account_id=$accountId): drive id=${d['id']}, name=${d['name']}',
      );
    }

    return allDrives;
  }

  // ------------------------------------------------------------------------
  // Helpers for HTTP requests with authentication and error handling
  // ------------------------------------------------------------------------

  Map<String, String> _authHeaders() {
    if (_token == null) throw StateError('Token not configured');
    return {
      'Authorization': 'Bearer $_token',
      'Content-Type': 'application/json',
    };
  }

  Future<T> _request<T>({
    required Uri uri,
    required String method,
    T Function(Map<String, dynamic> data)? parser,
    Map<String, String>? extraHeaders,
    dynamic body,
  }) async {
    int attempts = 0;
    const maxAttempts = 3;

    while (attempts < maxAttempts) {
      attempts++;
      final headers = <String, String>{
        ..._authHeaders(),
        if (extraHeaders != null) ...extraHeaders,
      };

      http.StreamedResponse response;
      if (method == 'GET') {
        response = await _client.send(
          http.Request('GET', uri)..headers.addAll(headers),
        );
      } else if (method == 'POST') {
        final request = http.Request('POST', uri)..headers.addAll(headers);
        if (body is String) {
          request.body = body;
        } else if (body is Map) {
          request.body = jsonEncode(body);
        } else if (body is List<int>) {
          request.bodyBytes = body;
        }
        response = await _client.send(request);
      } else if (method == 'DELETE') {
        response = await _client.send(
          http.Request('DELETE', uri)..headers.addAll(headers),
        );
      } else {
        throw UnsupportedError('HTTP method not supported: $method');
      }

      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 429) {
        // Rate limit exceeded, wait and retry
        continue;
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (parser != null) {
          final data = jsonDecode(responseBody) as Map<String, dynamic>;
          if (data['result'] == 'error') {
            throw Exception(data['error']?['description'] ?? 'API error');
          }
          return parser(data);
        }
        // No parser: success with no body expected (e.g. DELETE).
        return null as T;
      }

      if (response.statusCode == 302) {
        // Redirect for download
        final location = response.headers['location'];
        if (location != null) {
          return await _request<T>(
            uri: Uri.parse(location),
            method: 'GET',
            parser: parser,
            extraHeaders: extraHeaders,
          );
        }
      }

      throw RemoteHttpException(
        response.statusCode,
        '$method ${uri.path}: $responseBody',
      );
    }

    throw Exception('Rate limit exceeded after $maxAttempts attempts');
  }

  // ------------------------------------------------------------------------
  // Remote file/folder management
  // ------------------------------------------------------------------------

  static const String _rootFolderId = '1';

  /// Lists the folder contents in kDrive (v3).
  /// If typeFilter is provided, adds the type[] parameter to filter (e.g. 'directory').
  ///
  /// This endpoint uses cursor-based pagination (not page/per_page, which the
  /// API rejects with HTTP 422). Every response carries a `cursor` and a
  /// `has_more` flag; the cursor is passed back to fetch the next page.
  Future<List<Map<String, dynamic>>> _listFolderContentsV3(
    String folderId, {
    String? typeFilter,
  }) async {
    final allFiles = <Map<String, dynamic>>[];
    String? cursor;
    // Safety limit: 200 pages * 10 items = 2000 entries.
    const int maxPages = 200;

    for (var page = 1; page <= maxPages; page++) {
      final params = <String, String>{};
      if (typeFilter != null) {
        params['type[]'] = typeFilter;
      }
      if (cursor != null) {
        params['cursor'] = cursor;
      }
      final uri = Uri.parse(
        '$_apiBase/3/drive/$_driveIdValue/files/$folderId/files',
      ).replace(queryParameters: params.isEmpty ? null : params);
      final response = await _client.get(uri, headers: _authHeaders());

      if (response.statusCode != 200) {
        debugPrint(
          '[KDriveStorage] _listFolderContentsV3($folderId): status=${response.statusCode} page=$page',
        );
        break;
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['result'] == 'error') {
        debugPrint(
          '[KDriveStorage] _listFolderContentsV3($folderId): API error',
        );
        break;
      }

      final pageFiles = (data['data'] as List<dynamic>?) ?? [];
      final nextCursor = data['cursor']?.toString();

      // A cursor that does not advance would keep returning the same page.
      if (cursor != null && nextCursor == cursor) {
        debugPrint(
          '[KDriveStorage] _listFolderContentsV3($folderId): cursor did not advance, stopping at ${allFiles.length} items',
        );
        break;
      }

      allFiles.addAll(pageFiles.cast<Map<String, dynamic>>());

      // `has_more` is documented as required; fall back to the cursor when it
      // is missing so an older API response cannot silently truncate the list.
      final hasMore = data.containsKey('has_more')
          ? data['has_more'] == true
          : (nextCursor != null && nextCursor.isNotEmpty);
      debugPrint(
        '[KDriveStorage] _listFolderContentsV3($folderId): page=$page items=${pageFiles.length} total=${allFiles.length} has_more=$hasMore',
      );

      if (!hasMore) break;
      if (nextCursor == null || nextCursor.isEmpty) {
        debugPrint(
          '[KDriveStorage] _listFolderContentsV3($folderId): no usable cursor, stopping at ${allFiles.length} items',
        );
        break;
      }
      cursor = nextCursor;
    }

    return allFiles;
  }

  // Getter helper for the drive id (non-null when configured)
  int get _driveIdValue => _driveId!;

  // ------------------------------------------------------------------------
  // Upload / Download notes (memos) and their blocks
  // ------------------------------------------------------------------------

  /// Uploads an arbitrary file (e.g. a .docx export) to the configured kDrive folder.
  @override
  Future<String?> uploadFile({
    required String fileName,
    required List<int> bytes,
  }) async {
    if (_token == null || _driveId == null) {
      debugPrint('[KDriveStorage] uploadFile: NOT CONFIGURED');
      return null;
    }

    final driveIdValue = _driveId!.toString();
    final apiBase = 'https://api.infomaniak.com';

    final paramsBase = <String, String>{
      'total_size': bytes.length.toString(),
      'file_name': fileName,
      'conflict': 'version',
    };

    final dirIdsToTry = <String>[];
    if (_folderId != null && _folderId!.isNotEmpty) {
      final dirIdInt = int.tryParse(_folderId!);
      if (dirIdInt != null) dirIdsToTry.add(_folderId!);
    }
    if (_remoteFolder.isNotEmpty && _remoteFolder != _defaultRemoteFolder) {
      final dirIdInt = int.tryParse(_remoteFolder);
      if (dirIdInt != null && !dirIdsToTry.contains(_remoteFolder)) {
        dirIdsToTry.add(_remoteFolder);
      }
    }
    dirIdsToTry.add('none');
    dirIdsToTry.add(_rootFolderId);

    String? lastError;
    for (final dirId in dirIdsToTry) {
      if (dirId == 'none') {
        final uri = Uri.parse(
          '$apiBase/3/drive/$driveIdValue/upload',
        ).replace(queryParameters: paramsBase);
        debugPrint(
          '[KDriveStorage] uploadFile: POST without directory_id to $uri',
        );
        var response = await _client.post(
          uri,
          headers: {
            'Authorization': 'Bearer $_token',
            'Content-Type': 'application/octet-stream',
          },
          body: bytes,
        );
        debugPrint(
          '[KDriveStorage] uploadFile: status=${response.statusCode} body=${response.body}',
        );
        if (response.statusCode == 200 || response.statusCode == 201) {
          final remoteId = _extractFileIdFromUploadResponse(response.body);
          debugPrint('[KDriveStorage] uploadFile: remoteId=$remoteId');
          return remoteId;
        }
        lastError =
            'Failed to upload file (without directory_id): ${response.statusCode} ${response.body}';
        continue;
      }

      final params = <String, String>{...paramsBase, 'directory_id': dirId};
      final uri = Uri.parse(
        '$apiBase/3/drive/$driveIdValue/upload',
      ).replace(queryParameters: params);
      debugPrint(
        '[KDriveStorage] uploadFile: POST directory_id=$dirId to $uri',
      );
      var response = await _client.post(
        uri,
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/octet-stream',
        },
        body: bytes,
      );
      debugPrint(
        '[KDriveStorage] uploadFile: status=${response.statusCode} body=${response.body}',
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final remoteId = _extractFileIdFromUploadResponse(response.body);
        debugPrint('[KDriveStorage] uploadFile: remoteId=$remoteId');
        return remoteId;
      }
      lastError =
          'Failed to upload file (directory_id=$dirId): ${response.statusCode} ${response.body}';
    }

    debugPrint('[KDriveStorage] uploadFile: all attempts failed: $lastError');
    throw Exception(lastError ?? 'Unknown upload error');
  }

  @override
  Future<String?> uploadMemo(
    Memo memo,
    List<Block> blocks, {
    List<String> tags = const [],
  }) async {
    if (!isConfigured) {
      debugPrint('[KDriveStorage] uploadMemo(${memo.uuid}): NOT CONFIGURED');
      return null;
    }

    // Never write a note in plain text when encryption is configured: a lost
    // passphrase (secure storage unreadable, wrong passphrase, app started
    // before the passphrase was loaded) must fail the upload instead of
    // silently leaking the note to the remote storage.
    if (encryptionEnabled && !EncryptionService.instance.isEnabled) {
      throw StateError(
        'Encryption is enabled but the passphrase is not loaded; '
        'refusing to upload ${memo.uuid} in plain text',
      );
    }

    // Retry logic with exponential backoff
    int maxRetries = 3;
    Duration backoff = const Duration(seconds: 2);

    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        debugPrint(
          '[KDriveStorage] uploadMemo(${memo.uuid}): attempt $attempt/$maxRetries',
        );
        return await _uploadMemoInternal(memo, blocks, tags: tags);
      } catch (e) {
        debugPrint(
          '[KDriveStorage] uploadMemo(${memo.uuid}): attempt $attempt failed: $e',
        );
        // A 4xx (bad request, revoked token, missing folder) cannot succeed
        // on a retry: fail at once instead of waiting for the backoff.
        if (e is RemoteHttpException && !e.isRetryable) rethrow;
        if (attempt < maxRetries) {
          debugPrint(
            '[KDriveStorage] uploadMemo(${memo.uuid}): waiting ${backoff.inSeconds}s before trying again',
          );
          await Future.delayed(backoff);
          backoff = backoff * 2; // Exponential backoff
        } else {
          debugPrint(
            '[KDriveStorage] uploadMemo(${memo.uuid}): all attempts failed',
          );
          rethrow;
        }
      }
    }
    return null;
  }

  Future<String?> _uploadMemoInternal(
    Memo memo,
    List<Block> blocks, {
    List<String> tags = const [],
  }) async {
    debugPrint(
      '[KDriveStorage] uploadMemo(${memo.uuid}): starting upload to $_remoteFolder (remoteFileId=${memo.remoteFileId})',
    );

    if (blocks.isEmpty) {
      debugPrint(
        '[KDriveStorage] uploadMemo(${memo.uuid}): no blocks, skip upload',
      );
      return null;
    }

    // Serialising, encrypting and refusing to write plain text is shared with
    // the WebDAV backend (lib/services/memo_serialization.dart).
    final bytes = encodeRemoteMemo(
      memo,
      blocks,
      tags: tags,
      encryptionRequired: _encryptionEnabled,
    );

    if (bytes.isEmpty) {
      debugPrint(
        '[KDriveStorage] uploadMemo(${memo.uuid}): empty bytes after encryption, skip upload',
      );
      return null;
    }

    debugPrint(
      '[KDriveStorage] uploadMemo(${memo.uuid}): payload size=${bytes.length} bytes, encrypted=${EncryptionService.instance.isEnabled}',
    );
    debugPrint(
      '[KDriveStorage] uploadMemo(${memo.uuid}): colorIndex=${memo.colorIndex}, bgImageIndex=${memo.bgImageIndex}, imageAttachments=${memo.imageAttachments}',
    );

    return _uploadBytes(remoteNoteName(memo.uuid), bytes, label: memo.uuid);
  }

  /// Overwrites the note's file with its tombstone.
  ///
  /// The upload keeps `conflict=version`, so the note's content survives as a
  /// version of the same file: a permanent deletion is published, not erased,
  /// and can still be recovered from the drive's version history.
  @override
  Future<String?> uploadTombstone(
    String uuid,
    DateTime deletedAt, {
    String? remoteFileId,
  }) async {
    if (!isConfigured) return null;
    final bytes = encodeTombstone(
      uuid,
      deletedAt,
      encryptionRequired: _encryptionEnabled,
    );
    return _uploadBytes(remoteNoteName(uuid), bytes, label: 'tombstone $uuid');
  }

  /// Uploads [bytes] as [fileName] in the notes folder.
  ///
  /// The kDrive upload endpoint has no "update by file id": an existing file is
  /// overwritten by uploading the same name into the same folder, which
  /// `conflict=version` turns into a new version of that file. Passing
  /// `file_id` together with `file_name`/`conflict` is rejected with HTTP 422,
  /// so there is a single upload path for new and existing files.
  Future<String?> _uploadBytes(
    String fileName,
    List<int> bytes, {
    required String label,
    String? directoryId,
  }) async {
    final paramsBase = <String, String>{
      'total_size': bytes.length.toString(),
      'file_name': fileName,
      'conflict': 'version',
    };

    final dirIdsToTry = <String>[];
    if (directoryId != null) {
      dirIdsToTry.add(directoryId);
    } else {
      if (_folderId != null && _folderId!.isNotEmpty) {
        final dirIdInt = int.tryParse(_folderId!);
        if (dirIdInt != null) dirIdsToTry.add(_folderId!);
      }
      if (_remoteFolder.isNotEmpty && _remoteFolder != _defaultRemoteFolder) {
        final dirIdInt = int.tryParse(_remoteFolder);
        if (dirIdInt != null && !dirIdsToTry.contains(_remoteFolder)) {
          dirIdsToTry.add(_remoteFolder);
        }
      }
      dirIdsToTry.add('none');
      dirIdsToTry.add(_rootFolderId);
    }

    String? lastError;
    for (final dirId in dirIdsToTry) {
      if (dirId == 'none') {
        final uri = Uri.parse(
          '$_apiBase/3/drive/$_driveIdValue/upload',
        ).replace(queryParameters: paramsBase);
        debugPrint(
          '[KDriveStorage] upload($label): POST without directory_id to $uri',
        );
        var response = await _client.post(
          uri,
          headers: {
            'Authorization': 'Bearer $_token',
            'Content-Type': 'application/octet-stream',
          },
          body: bytes,
        );
        debugPrint(
          '[KDriveStorage] upload($label): status=${response.statusCode} body=${response.body}',
        );
        if (response.statusCode == 200 || response.statusCode == 201) {
          final remoteId = _extractFileIdFromUploadResponse(response.body);
          debugPrint('[KDriveStorage] upload($label): remoteId=$remoteId');
          return remoteId;
        }
        lastError =
            'Failed to upload (without directory_id): ${response.statusCode} ${response.body}';
        continue;
      }

      final params = <String, String>{...paramsBase, 'directory_id': dirId};
      final uri = Uri.parse(
        '$_apiBase/3/drive/$_driveIdValue/upload',
      ).replace(queryParameters: params);
      debugPrint(
        '[KDriveStorage] upload($label): POST directory_id=$dirId to $uri',
      );
      var response = await _client.post(
        uri,
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/octet-stream',
        },
        body: bytes,
      );
      debugPrint(
        '[KDriveStorage] upload($label): status=${response.statusCode} body=${response.body}',
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final remoteId = _extractFileIdFromUploadResponse(response.body);
        debugPrint('[KDriveStorage] upload($label): remoteId=$remoteId');
        return remoteId;
      }
      lastError =
          'Failed to upload $fileName: ${response.statusCode} ${response.body}';
    }

    throw Exception(lastError ?? 'Failed to upload $fileName');
  }

  String? _extractFileIdFromUploadResponse(String body) {
    try {
      final data = jsonDecode(body) as Map<String, dynamic>;
      if (data['result'] == 'success') {
        final dataField = data['data'];
        if (dataField is Map<String, dynamic> && dataField['id'] != null) {
          return dataField['id'].toString();
        }
      }
    } catch (_) {
      // Non JSON response or missing id: ignore
    }
    return null;
  }

  @override
  Future<void> deleteMemo(String remoteFileId) async {
    if (!isConfigured) return;

    try {
      await _request(
        uri: Uri.parse('$_apiBase/2/drive/$_driveIdValue/files/$remoteFileId'),
        method: 'DELETE',
      );
    } catch (e) {
      debugPrint('[KDriveStorage] error deleting remote $remoteFileId: $e');
    }
  }

  // ---------------------------------------------------------------------
  // Attachments
  // ---------------------------------------------------------------------

  /// Id of the `attachments` folder inside the notes folder.
  String? _attachmentsFolderId;

  /// Last listing of the attachments folder, with its age.
  ///
  /// A sync downloads every missing image of every note, and kDrive resolves a
  /// download by file id, not by name: without this cache each image would cost
  /// an extra listing against the 60 requests per minute limit.
  List<Map<String, dynamic>>? _attachmentsListing;
  DateTime? _attachmentsListingAt;
  static const Duration _attachmentsCacheTtl = Duration(seconds: 60);

  static bool _isDirectoryEntry(Map<String, dynamic> file) {
    final type = file['type']?.toString().toLowerCase();
    return type == 'dir' || type == 'directory' || type == 'folder';
  }

  /// Finds the attachments folder, or null when nothing was uploaded yet.
  Future<String?> _findAttachmentsFolder() async {
    if (_attachmentsFolderId != null) return _attachmentsFolderId;
    final parentId = _folderId ?? _rootFolderId;
    final parentFiles = await _listFolderContentsV3(parentId);
    for (final file in parentFiles) {
      if (_isDirectoryEntry(file) &&
          file['name']?.toString() == 'attachments') {
        final id = file['id']?.toString();
        if (id != null && id.isNotEmpty) {
          _attachmentsFolderId = id;
          return id;
        }
      }
    }
    return null;
  }

  /// Finds the attachments folder, creating it inside the notes folder when it
  /// does not exist yet.
  Future<String> _ensureAttachmentsFolder() async {
    final existing = await _findAttachmentsFolder();
    if (existing != null) return existing;
    final parentId = _folderId ?? _rootFolderId;
    final created = await createDirectory(parentId, 'attachments');
    if (created == null || created.isEmpty) {
      throw Exception('Cannot create the attachments folder in kDrive');
    }
    _attachmentsFolderId = created;
    return created;
  }

  /// Contents of the attachments folder (empty when it does not exist).
  Future<List<Map<String, dynamic>>> _attachmentFiles({
    bool create = false,
  }) async {
    final cached = _attachmentsListing;
    final cachedAt = _attachmentsListingAt;
    if (cached != null &&
        cachedAt != null &&
        DateTime.now().difference(cachedAt) < _attachmentsCacheTtl) {
      return cached;
    }
    final folderId = create
        ? await _ensureAttachmentsFolder()
        : await _findAttachmentsFolder();
    if (folderId == null) {
      _attachmentsListing = const [];
      _attachmentsListingAt = DateTime.now();
      return const [];
    }
    final files = await _listFolderContentsV3(folderId);
    _attachmentsListing = files;
    _attachmentsListingAt = DateTime.now();
    return files;
  }

  @override
  Future<String?> uploadAttachment(String attachmentId, List<int> bytes) async {
    if (!isConfigured) return null;
    final folderId = await _ensureAttachmentsFolder();
    try {
      final remoteId = await _uploadBytes(
        attachmentRemoteName(attachmentId),
        bytes,
        label: 'attachment $attachmentId',
        directoryId: folderId,
      );
      // A new file invalidates the cached listing, which is what a download of
      // the same name would look at.
      _attachmentsListing = null;
      _attachmentsListingAt = null;
      debugPrint(
        '[KDriveStorage] uploadAttachment($attachmentId): '
        'size=${bytes.length}, id=$remoteId',
      );
      return remoteId;
    } catch (e) {
      // The cached folder id may be stale (the folder was removed on the
      // server): forget it so the next cycle looks for, or creates, it again.
      _attachmentsFolderId = null;
      _attachmentsListing = null;
      _attachmentsListingAt = null;
      rethrow;
    }
  }

  @override
  Future<List<int>> downloadAttachment(String attachmentId) async {
    if (!isConfigured) throw StateError('Storage not configured');
    final wanted = attachmentRemoteName(attachmentId);
    final files = await _attachmentFiles();
    for (final file in files) {
      if (file['name']?.toString() != wanted) continue;
      final id = file['id']?.toString();
      if (id == null || id.isEmpty) break;
      return _downloadFileBytes(id);
    }
    throw RemoteHttpException(404, 'Attachment $wanted not found');
  }

  @override
  Future<List<RemoteAttachmentInfo>> listRemoteAttachments() async {
    if (!isConfigured) return const [];
    final files = await _attachmentFiles();
    final result = <RemoteAttachmentInfo>[];
    for (final file in files) {
      final name = file['name']?.toString() ?? '';
      if (attachmentIdFromRemoteName(name) == null) continue;
      final id = file['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      result.add(RemoteAttachmentInfo(remoteFileId: id, name: name));
    }
    return result;
  }

  /// Deletes an attachment file.
  ///
  /// Unlike [deleteMemo] this throws when the request fails: the caller must
  /// keep the local file (and retry) instead of losing the only copy while the
  /// remote one stays behind.
  @override
  Future<void> deleteAttachment(String remoteFileId) async {
    if (!isConfigured) return;
    await _request(
      uri: Uri.parse('$_apiBase/2/drive/$_driveIdValue/files/$remoteFileId'),
      method: 'DELETE',
    );
    _attachmentsListing = null;
    _attachmentsListingAt = null;
  }

  /// Downloads the bytes of [fileId], following the redirect kDrive answers
  /// with.
  Future<List<int>> _downloadFileBytes(String fileId) async {
    final response = await _client.get(
      Uri.parse('$_apiBase/2/drive/$_driveIdValue/files/$fileId/download'),
      headers: _authHeaders(),
    );
    if (response.statusCode == 302) {
      final location = response.headers['location'];
      if (location == null) {
        throw RemoteHttpException(302, 'Download redirect without a location');
      }
      final download = await _client.get(
        Uri.parse(location),
        headers: _authHeaders(),
      );
      if (download.statusCode != 200) {
        throw RemoteHttpException(download.statusCode, download.body);
      }
      return download.bodyBytes;
    }
    if (response.statusCode != 200) {
      throw RemoteHttpException(response.statusCode, response.body);
    }
    return response.bodyBytes;
  }

  /// Deletes the version history of a remote note, keeping the current file.
  ///
  /// The kDrive upload endpoint always keeps the previous content as a new
  /// version (`conflict=version`), so old copies accumulate as the note is
  /// edited. Those versions preserve the content they were written with,
  /// including plain text saved before encryption was enabled, which is why
  /// the settings screen offers an explicit cleanup. A failure here is
  /// non-fatal: the current note is never touched.
  Future<bool> clearVersions(String remoteFileId) async {
    if (!isConfigured) return false;
    try {
      await _request(
        uri: Uri.parse(
          '$_apiBase/2/drive/$_driveIdValue/files/$remoteFileId/versions',
        ),
        method: 'DELETE',
      );
      debugPrint('[KDriveStorage] clearVersions($remoteFileId): ok');
      return true;
    } catch (e) {
      debugPrint('[KDriveStorage] clearVersions($remoteFileId): failed: $e');
      return false;
    }
  }

  @override
  Future<List<RemoteMemoInfo>> listRemoteMemos() async {
    if (!isConfigured) return [];

    // List selected destination folder for note payloads
    final folderId = _folderId ?? _rootFolderId;
    final files = await _listFolderContentsV3(folderId);

    final result = <RemoteMemoInfo>[];
    for (var file in files) {
      final name = file['name'] as String? ?? '';
      if (!name.endsWith(remoteNoteSuffix)) continue;
      final id = file['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final revisionSeconds = _fileRevisionSeconds(file);
      result.add(
        RemoteMemoInfo(
          remoteFileId: id,
          name: name,
          updatedAt: revisionSeconds == null
              ? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)
              : DateTime.fromMillisecondsSinceEpoch(
                  revisionSeconds * 1000,
                  isUtc: true,
                ),
        ),
      );
    }
    debugPrint(
      '[KDriveStorage] listRemoteMemos(): ${result.length} notes found in folder $folderId',
    );
    return result;
  }

  /// Seconds since the epoch at which the content of [file] last changed.
  ///
  /// kDrive reports several timestamps per file, and only `revised_at` changes
  /// when another device uploads a new version of the note. `updated_at` and
  /// `last_modified_at` follow the file metadata, so using them as the
  /// revision made every device keep the value it recorded: an edit uploaded
  /// by the other device was never inspected and never downloaded.
  ///
  /// The API documents all of them as integer seconds. A string or a
  /// milliseconds value is accepted anyway, so a field that changes format
  /// cannot break the listing again (it used to throw for a string).
  static int? _fileRevisionSeconds(Map<String, dynamic> file) {
    for (final key in const [
      'revised_at',
      'updated_at',
      'last_modified_at',
      'added_at',
    ]) {
      final raw = file[key];
      int? value;
      if (raw is num) {
        value = raw.toInt();
      } else if (raw is String) {
        value = int.tryParse(raw);
        if (value == null) {
          final iso = DateTime.tryParse(raw);
          if (iso != null) value = iso.millisecondsSinceEpoch ~/ 1000;
        }
      }
      if (value == null) continue;
      // Anything past year 5138 is a milliseconds value, not seconds.
      return value > 100000000000 ? value ~/ 1000 : value;
    }
    return null;
  }

  @override
  Future<RemoteConfigInfo?> getRemoteConfig() async {
    if (!isConfigured) return null;
    final folderId = _folderId ?? _rootFolderId;
    final files = await _listFolderContentsV3(folderId);
    for (final file in files) {
      final name = file['name'] as String? ?? '';
      if (name != kTagConfigFileName) continue;
      final id = file['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final seconds = _fileRevisionSeconds(file);
      return RemoteConfigInfo(
        remoteFileId: id,
        updatedAt: seconds == null
            ? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true)
            : DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true),
      );
    }
    return null;
  }

  @override
  Future<List<int>?> downloadConfig(RemoteConfigInfo info) =>
      _downloadFileBytes(info.remoteFileId);

  @override
  Future<RemoteMemo?> downloadMemo(String remoteFileId) async {
    if (!isConfigured) throw StateError('Storage not configured');

    // Try to download the file directly (may respond with 302 redirect)
    final response = await _client.get(
      Uri.parse(
        '$_apiBase/2/drive/$_driveIdValue/files/$remoteFileId/download',
      ),
      headers: _authHeaders(),
    );

    if (response.statusCode == 302) {
      final location = response.headers['location'];
      if (location != null) {
        final downloadResponse = await _client.get(
          Uri.parse(location),
          headers: _authHeaders(),
        );
        final result = _parseDownloadedMemo(downloadResponse.bodyBytes);
        if (result == null) {
          debugPrint(
            '[KDriveStorage] downloadMemo($remoteFileId): decrypt fail (wrong passphrase or corrupted file)',
          );
        }
        return result;
      }
      throw Exception('Failed to follow download redirect');
    }

    if (response.statusCode != 200) {
      throw Exception('Failed to download note: ${response.statusCode}');
    }

    final result = _parseDownloadedMemo(response.bodyBytes);
    if (result == null) {
      debugPrint(
        '[KDriveStorage] downloadMemo($remoteFileId): decrypt fail (wrong passphrase or corrupted file)',
      );
    }
    return result;
  }

  /// Decrypts and parses a downloaded note (shared with the WebDAV backend).
  RemoteMemo? _parseDownloadedMemo(List<int> bytes) {
    final result = decodeRemoteMemo(bytes);
    if (result == null) {
      debugPrint(
        '[KDriveStorage] _parseDownloadedMemo: decrypt/parse fail '
        '(${bytes.length} bytes)',
      );
    }
    return result;
  }

  // ------------------------------------------------------------------------
  // Sync: rate-limit guards for MemoProvider
  // ------------------------------------------------------------------------

  /// Indicates whether the minimum interval since the last sync has passed
  /// (respects the 60 requests/minute limit of the Infomaniak API).
  @override
  bool get syncAllowed {
    final last = _lastSync;
    if (last == null) return true;
    return DateTime.now().difference(last) >= _minSyncInterval;
  }

  /// Records the end of the sync cycle (persisted).
  @override
  void markSyncedNow() {
    _lastSync = DateTime.now();
    _persistLastSync();
    debugPrint('[KDriveStorage] markSyncedNow(): lastSync=$_lastSync');
  }

  Future<void> _persistLastSync() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefsLastSync, _lastSync!.millisecondsSinceEpoch);
  }
}
