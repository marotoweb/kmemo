import 'dart:convert';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

/// Result of an in-app update check against the GitHub releases.
class UpdateInfo {
  final String currentVersion;
  final String latestVersion;
  final bool hasUpdate;
  final String releaseNotes;
  final String downloadUrl;
  final String releaseUrl;
  final String error;

  const UpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.hasUpdate,
    required this.releaseNotes,
    required this.downloadUrl,
    required this.releaseUrl,
    this.error = '',
  });
}

/// Checks GitHub releases for a newer version of kMemo.
class UpdateService {
  static const String _latestReleaseUrl =
      'https://api.github.com/repos/marotoweb/kmemo/releases/latest';
  static const String _releasesUrl =
      'https://api.github.com/repos/marotoweb/kmemo/releases?per_page=100';

  final http.Client? _client;
  final Future<String> Function() _versionProvider;
  final TargetPlatform _platform;

  UpdateService({
    http.Client? client,
    Future<String> Function()? versionProvider,
    TargetPlatform? platform,
  }) : _client = client,
       _versionProvider = versionProvider ?? _platformVersion,
       _platform = platform ?? defaultTargetPlatform;

  static Future<String> _platformVersion() async =>
      (await PackageInfo.fromPlatform()).version;

  Future<UpdateInfo> checkForUpdate() async {
    final currentVersion = await _versionProvider();
    final isBeta = isPrereleaseVersion(currentVersion);
    final uri = Uri.parse(isBeta ? _releasesUrl : _latestReleaseUrl);

    try {
      final headers = <String, String>{
        'Accept': 'application/vnd.github+json',
        'User-Agent': 'kMemo/$currentVersion',
      };
      final client = _client;
      final request = client == null
          ? http.get(uri, headers: headers)
          : client.get(uri, headers: headers);
      final response = await request.timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        return UpdateInfo(
          currentVersion: currentVersion,
          latestVersion: currentVersion,
          hasUpdate: false,
          releaseNotes: '',
          downloadUrl: '',
          releaseUrl: '',
          error: 'HTTP ${response.statusCode}',
        );
      }

      final dynamic decoded = jsonDecode(response.body);
      final List<Map<String, dynamic>> releases;
      if (isBeta) {
        if (decoded is! List) {
          throw const FormatException('Expected a release list');
        }
        releases = decoded.whereType<Map<String, dynamic>>().toList();
      } else {
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('Expected a release object');
        }
        releases = <Map<String, dynamic>>[decoded];
      }

      final release = selectRelease(
        releases,
        currentVersion,
        includePrereleases: isBeta,
      );
      if (release == null) {
        return UpdateInfo(
          currentVersion: currentVersion,
          latestVersion: currentVersion,
          hasUpdate: false,
          releaseNotes: '',
          downloadUrl: '',
          releaseUrl: '',
        );
      }
      return _buildUpdateInfo(release, currentVersion, _platform);
    } catch (e) {
      return UpdateInfo(
        currentVersion: currentVersion,
        latestVersion: currentVersion,
        hasUpdate: false,
        releaseNotes: '',
        downloadUrl: '',
        releaseUrl: '',
        error: e.toString(),
      );
    }
  }

  /// Picks the highest release newer than [currentVersion].
  ///
  /// Stable builds only accept stable releases. Beta builds accept both
  /// pre-releases and stable releases, so the next stable release with the same
  /// version still replaces the beta. Drafts are ignored.
  static Map<String, dynamic>? selectRelease(
    Iterable<Map<String, dynamic>> releases,
    String currentVersion, {
    required bool includePrereleases,
  }) {
    Map<String, dynamic>? best;
    String? bestVersion;
    for (final release in releases) {
      if (release['draft'] == true) continue;
      final tagName = (release['tag_name'] as String? ?? '').trim();
      if (tagName.isEmpty) continue;
      final version = _withoutV(tagName);
      final isPrerelease =
          release['prerelease'] == true || isPrereleaseVersion(version);
      if (!includePrereleases && isPrerelease) continue;
      if (compareVersions(version, currentVersion) <= 0) continue;
      if (bestVersion == null || compareVersions(version, bestVersion) > 0) {
        best = release;
        bestVersion = version;
      }
    }
    return best;
  }

  /// Returns true when [version] carries a pre-release suffix such as `-beta2`.
  static bool isPrereleaseVersion(String version) =>
      _parseVersion(version).prerelease.isNotEmpty;

  static UpdateInfo _buildUpdateInfo(
    Map<String, dynamic> data,
    String currentVersion,
    TargetPlatform platform,
  ) {
    final tagName = (data['tag_name'] as String? ?? '').trim();
    final latestVersion = _withoutV(tagName);
    final releaseNotes = (data['body'] as String? ?? '').trim();
    final releaseUrl = (data['html_url'] as String? ?? '').trim();

    final assets = (data['assets'] as List<dynamic>? ?? const <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .toList();
    final String downloadUrl;
    if (platform == TargetPlatform.linux) {
      downloadUrl = _assetUrl(
        assets,
        suffix: '.appimage',
        preferred: const ['x86_64'],
      );
    } else if (platform == TargetPlatform.android) {
      downloadUrl = _assetUrl(
        assets,
        suffix: '.apk',
        preferred: const ['arm64-v8a', 'armeabi-v7a', 'x86_64'],
      );
    } else {
      downloadUrl = '';
    }

    final hasUpdate = compareVersions(latestVersion, currentVersion) > 0;

    return UpdateInfo(
      currentVersion: currentVersion,
      latestVersion: latestVersion,
      hasUpdate: hasUpdate,
      releaseNotes: releaseNotes,
      downloadUrl: downloadUrl,
      releaseUrl: releaseUrl,
    );
  }

  /// Returns the download URL of the first release asset with [suffix].
  ///
  /// An asset whose name contains an entry of [preferred] wins over the first
  /// match, so a Linux download never falls back to an Android APK and an
  /// x86_64 AppImage wins when several architectures are published.
  static String _assetUrl(
    List<Map<String, dynamic>> assets, {
    required String suffix,
    required List<String> preferred,
  }) {
    final matches = assets
        .where(
          (asset) =>
              (asset['name'] as String? ?? '').toLowerCase().endsWith(suffix),
        )
        .toList();
    if (matches.isEmpty) return '';
    for (final tag in preferred) {
      for (final asset in matches) {
        final name = (asset['name'] as String? ?? '').toLowerCase();
        if (name.contains(tag)) {
          return (asset['browser_download_url'] as String? ?? '').trim();
        }
      }
    }
    return (matches.first['browser_download_url'] as String? ?? '').trim();
  }

  /// Removes the platform tags from the release notes.
  ///
  /// `CHANGELOG.md` tags every entry with `[All]`, `[Android]`, `[Desktop]` or
  /// `[CI]` to decide what reaches the store releases, and those tags travel in
  /// the GitHub release body. They mean nothing to a user reading the update
  /// dialog, so they are hidden there. The tag is only removed at the start of
  /// a line (with or without the bullet marker).
  static String withoutPlatformTags(String notes) {
    final pattern = RegExp(
      r'^(\s*(?:[-*+]\s+)?)\[(?:All|Android|Desktop|CI)\]\s*',
      multiLine: true,
      caseSensitive: false,
    );
    return notes.replaceAllMapped(pattern, (match) => match.group(1) ?? '');
  }

  /// Returns negative if [a] < [b], 0 if equal, positive if [a] > [b].
  ///
  /// The comparison follows semantic versioning: the numeric core comes first,
  /// build metadata is ignored, and a pre-release is lower than the matching
  /// final version. Pre-release identifiers with letters and numbers compare
  /// naturally, so `beta10` is above `beta2`.
  static int compareVersions(String a, String b) {
    final pa = _parseVersion(a);
    final pb = _parseVersion(b);
    final len = pa.core.length > pb.core.length
        ? pa.core.length
        : pb.core.length;
    for (int i = 0; i < len; i++) {
      final va = i < pa.core.length ? pa.core[i] : 0;
      final vb = i < pb.core.length ? pb.core[i] : 0;
      if (va != vb) return va.compareTo(vb);
    }
    return _comparePrerelease(pa.prerelease, pb.prerelease);
  }

  static _ParsedVersion _parseVersion(String v) {
    var cleaned = v.trim().toLowerCase();
    if (cleaned.startsWith('v')) cleaned = cleaned.substring(1);
    final plus = cleaned.indexOf('+');
    if (plus >= 0) cleaned = cleaned.substring(0, plus);

    var core = cleaned;
    var prerelease = <String>[];
    final dash = cleaned.indexOf('-');
    if (dash >= 0) {
      core = cleaned.substring(0, dash);
      final suffix = cleaned.substring(dash + 1);
      if (suffix.isNotEmpty) prerelease = suffix.split('.');
    }

    return _ParsedVersion(
      core: core.split('.').map((p) => int.tryParse(p.trim()) ?? 0).toList(),
      prerelease: prerelease,
    );
  }

  static int _comparePrerelease(List<String> a, List<String> b) {
    if (a.isEmpty && b.isEmpty) return 0;
    if (a.isEmpty) return 1;
    if (b.isEmpty) return -1;
    final len = a.length < b.length ? a.length : b.length;
    for (int i = 0; i < len; i++) {
      final result = _compareIdentifier(a[i], b[i]);
      if (result != 0) return result;
    }
    return a.length.compareTo(b.length);
  }

  static int _compareIdentifier(String a, String b) {
    final aNumeric = _isNumeric(a);
    final bNumeric = _isNumeric(b);
    if (aNumeric && bNumeric) return _compareNumeric(a, b);
    if (aNumeric) return -1;
    if (bNumeric) return 1;
    return _compareNatural(a, b);
  }

  static int _compareNatural(String a, String b) {
    final aTokens = _tokenize(a);
    final bTokens = _tokenize(b);
    final len = aTokens.length < bTokens.length
        ? aTokens.length
        : bTokens.length;
    for (int i = 0; i < len; i++) {
      final x = aTokens[i];
      final y = bTokens[i];
      final int result;
      if (_isNumeric(x) && _isNumeric(y)) {
        result = _compareNumeric(x, y);
      } else {
        result = x.compareTo(y);
      }
      if (result != 0) return result;
    }
    return aTokens.length.compareTo(bTokens.length);
  }

  static List<String> _tokenize(String value) => RegExp(
    r'[0-9]+|[^0-9]+',
  ).allMatches(value).map((match) => match.group(0)!).toList();

  static bool _isNumeric(String value) =>
      value.isNotEmpty && RegExp(r'^[0-9]+$').hasMatch(value);

  static int _compareNumeric(String a, String b) {
    final na = a.replaceFirst(RegExp(r'^0+'), '');
    final nb = b.replaceFirst(RegExp(r'^0+'), '');
    if (na.length != nb.length) return na.length.compareTo(nb.length);
    return na.compareTo(nb);
  }

  static String _withoutV(String version) =>
      version.startsWith('v') || version.startsWith('V')
      ? version.substring(1)
      : version;
}

class _ParsedVersion {
  final List<int> core;
  final List<String> prerelease;

  const _ParsedVersion({required this.core, required this.prerelease});
}
