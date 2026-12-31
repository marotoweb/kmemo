import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kmemo/services/update_service.dart';

Map<String, dynamic> _release(
  String tag, {
  bool prerelease = false,
  bool draft = false,
  String body = '',
  List<Map<String, dynamic>> assets = const <Map<String, dynamic>>[],
}) {
  return <String, dynamic>{
    'tag_name': tag,
    'prerelease': prerelease,
    'draft': draft,
    'body': body,
    'html_url': 'https://github.com/marotoweb/kmemo/releases/tag/$tag',
    'assets': assets,
  };
}

void main() {
  group('UpdateService.compareVersions', () {
    test('equal versions', () {
      expect(UpdateService.compareVersions('0.1.13', '0.1.13'), 0);
    });
    test('latest greater (patch)', () {
      expect(UpdateService.compareVersions('0.1.13', '0.1.14'), -1);
    });
    test('current greater', () {
      expect(UpdateService.compareVersions('0.2.0', '0.1.13'), 1);
    });
    test('handles v prefix', () {
      expect(UpdateService.compareVersions('v0.1.13', '0.1.13'), 0);
    });
    test('handles missing parts', () {
      expect(UpdateService.compareVersions('0.1', '0.1.0'), 0);
    });
    test('build metadata is ignored', () {
      expect(UpdateService.compareVersions('0.5.1+5', '0.5.1+9'), 0);
    });
    test('pre-release is lower than the final release', () {
      expect(UpdateService.compareVersions('0.1.13-rc1', '0.1.13'), -1);
      expect(UpdateService.compareVersions('0.5.0-beta2', '0.5.0'), -1);
      expect(UpdateService.compareVersions('0.5.0', '0.5.0-beta2'), 1);
    });
    test('pre-release identifiers compare in order', () {
      expect(UpdateService.compareVersions('0.5.0-beta1', '0.5.0-beta2'), -1);
      expect(UpdateService.compareVersions('0.5.0-beta2', '0.5.0-beta10'), -1);
      expect(UpdateService.compareVersions('0.5.0-beta10', '0.5.0-rc1'), -1);
    });
    test('numeric pre-release identifier is lower than an alphabetic one', () {
      expect(UpdateService.compareVersions('0.6.0-1', '0.6.0-alpha'), -1);
    });
  });

  group('UpdateService.isPrereleaseVersion', () {
    test('detects a suffix after a hyphen', () {
      expect(UpdateService.isPrereleaseVersion('0.5.1-beta2'), isTrue);
    });
    test('ignores build metadata', () {
      expect(UpdateService.isPrereleaseVersion('0.5.1+32'), isFalse);
    });
    test('final version is not a pre-release', () {
      expect(UpdateService.isPrereleaseVersion('0.5.1'), isFalse);
    });
  });

  group('UpdateService.selectRelease', () {
    test('stable channel ignores a higher pre-release', () {
      final chosen = UpdateService.selectRelease(
        [_release('v0.6.0-beta1', prerelease: true)],
        '0.5.1',
        includePrereleases: false,
      );
      expect(chosen, isNull);
    });

    test('stable channel picks the higher final release', () {
      final chosen = UpdateService.selectRelease(
        [_release('v0.5.2')],
        '0.5.1',
        includePrereleases: false,
      );
      expect(chosen?['tag_name'], 'v0.5.2');
    });

    test('drafts are ignored', () {
      final chosen = UpdateService.selectRelease(
        [
          _release('v0.6.0', draft: true),
          _release('v0.5.2-beta1', prerelease: true, draft: true),
        ],
        '0.5.1-beta1',
        includePrereleases: true,
      );
      expect(chosen, isNull);
    });

    test('beta channel accepts a higher beta', () {
      final chosen = UpdateService.selectRelease(
        [_release('v0.5.2-beta1', prerelease: true)],
        '0.5.1-beta2',
        includePrereleases: true,
      );
      expect(chosen?['tag_name'], 'v0.5.2-beta1');
    });

    test('beta channel accepts the final release with the same number', () {
      final chosen = UpdateService.selectRelease(
        [_release('v0.5.1')],
        '0.5.1-beta2',
        includePrereleases: true,
      );
      expect(chosen?['tag_name'], 'v0.5.1');
    });

    test('beta channel picks the highest eligible release', () {
      final chosen = UpdateService.selectRelease(
        [
          _release('v0.5.1'),
          _release('v0.5.2-beta1', prerelease: true),
          _release('v0.5.2-beta2', prerelease: true),
        ],
        '0.5.1-beta2',
        includePrereleases: true,
      );
      expect(chosen?['tag_name'], 'v0.5.2-beta2');
    });

    test('beta channel ignores an older final release', () {
      final chosen = UpdateService.selectRelease(
        [_release('v0.5.0')],
        '0.5.1-beta2',
        includePrereleases: true,
      );
      expect(chosen, isNull);
    });
  });

  group('UpdateService.checkForUpdate', () {
    test('stable build requests the latest stable release', () async {
      final requested = <Uri>[];
      final client = MockClient((request) async {
        requested.add(request.url);
        return http.Response(jsonEncode(_release('v0.5.2')), 200);
      });
      final service = UpdateService(
        client: client,
        versionProvider: () async => '0.5.1',
      );

      final info = await service.checkForUpdate();

      expect(requested.single.path, endsWith('/releases/latest'));
      expect(info.hasUpdate, isTrue);
      expect(info.latestVersion, '0.5.2');
    });

    test(
      'beta build requests the release list and can move to stable',
      () async {
        final requested = <Uri>[];
        final client = MockClient((request) async {
          requested.add(request.url);
          return http.Response(
            jsonEncode([
              _release('v0.5.2-beta1', prerelease: true),
              _release('v0.5.1'),
            ]),
            200,
          );
        });
        final service = UpdateService(
          client: client,
          versionProvider: () async => '0.5.1-beta2',
        );

        final info = await service.checkForUpdate();

        expect(requested.single.path, endsWith('/releases'));
        expect(requested.single.queryParameters['per_page'], '100');
        expect(info.hasUpdate, isTrue);
        expect(info.latestVersion, '0.5.2-beta1');
      },
    );

    test('no newer eligible release reports the installed version', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode([_release('v0.5.1-beta2', prerelease: true)]),
          200,
        );
      });
      final service = UpdateService(
        client: client,
        versionProvider: () async => '0.5.1-beta2',
      );

      final info = await service.checkForUpdate();

      expect(info.hasUpdate, isFalse);
      expect(info.latestVersion, '0.5.1-beta2');
    });

    test('matches the APK to the device ABI', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode(
            _release(
              'v0.5.2',
              assets: [
                {
                  'name': 'kMemo-v0.5.2-armeabi-v7a.apk',
                  'browser_download_url': 'https://example.test/armv7.apk',
                },
                {
                  'name': 'kMemo-v0.5.2-arm64-v8a.apk',
                  'browser_download_url': 'https://example.test/arm64.apk',
                },
              ],
            ),
          ),
          200,
        );
      });
      final service = UpdateService(
        client: client,
        versionProvider: () async => '0.5.1',
        platform: TargetPlatform.android,
      );

      final info = await service.checkForUpdate();

      expect(info.downloadUrl, 'https://example.test/arm64.apk');
    });

    test('matches the AppImage on Linux instead of the APK', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode(
            _release(
              'v0.5.3',
              assets: [
                {
                  'name': 'kMemo-v0.5.3-arm64-v8a.apk',
                  'browser_download_url': 'https://example.test/arm64.apk',
                },
                {
                  'name': 'kMemo-v0.5.3-x86_64.AppImage.zsync',
                  'browser_download_url': 'https://example.test/app.zsync',
                },
                {
                  'name': 'kMemo-v0.5.3-x86_64.AppImage',
                  'browser_download_url': 'https://example.test/app.AppImage',
                },
              ],
            ),
          ),
          200,
        );
      });
      final service = UpdateService(
        client: client,
        versionProvider: () async => '0.5.2',
        platform: TargetPlatform.linux,
      );

      final info = await service.checkForUpdate();

      expect(info.downloadUrl, 'https://example.test/app.AppImage');
    });

    test('Linux does not offer the Android APK', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode(
            _release(
              'v0.5.3',
              assets: [
                {
                  'name': 'kMemo-v0.5.3-arm64-v8a.apk',
                  'browser_download_url': 'https://example.test/arm64.apk',
                },
              ],
            ),
          ),
          200,
        );
      });
      final service = UpdateService(
        client: client,
        versionProvider: () async => '0.5.2',
        platform: TargetPlatform.linux,
      );

      final info = await service.checkForUpdate();

      expect(info.downloadUrl, isEmpty);
    });
  });

  group('UpdateService.withoutPlatformTags', () {
    test('removes the tag after a bullet', () {
      expect(
        UpdateService.withoutPlatformTags('- [All] **A note:** text'),
        '- **A note:** text',
      );
    });

    test('removes the tag at the start of a line', () {
      expect(
        UpdateService.withoutPlatformTags('[Android] Only phones'),
        'Only phones',
      );
    });

    test('keeps indentation and the bullet marker', () {
      expect(
        UpdateService.withoutPlatformTags('  - [Desktop] Linux only'),
        '  - Linux only',
      );
    });

    test('leaves an unrelated bracket alone', () {
      expect(
        UpdateService.withoutPlatformTags('- [WIP] not a platform tag'),
        '- [WIP] not a platform tag',
      );
    });

    test('cleans every line of a release body', () {
      expect(
        UpdateService.withoutPlatformTags(
          '### New\n- [All] first\n- [CI] second\n',
        ),
        '### New\n- first\n- second\n',
      );
    });
  });
}
