// test/release_identity_test.dart

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the release source keeps the published package identity', () {
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(gradle, contains('applicationId = "com.marotoweb.kmemo"'));
    expect(gradle, isNot(contains('com.marotoweb.kmemo.test')));

    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    expect(manifest, contains('android:label="kMemo"'));
    expect(manifest, isNot(contains('android:label="kMemo test"')));

    // Orange marks a final release, black marks a beta, and red is only for
    // the test build's temporary overlay.
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version =
        RegExp(
          r'^version:\s*(\S+)',
          multiLine: true,
        ).firstMatch(pubspec)?.group(1) ??
        '';
    final expectedColor = version.contains('-beta') ? '#1E1E1E' : '#EB5A01';
    final colors = File(
      'android/app/src/main/res/values/colors.xml',
    ).readAsStringSync();
    expect(
      colors,
      contains('<color name="ic_launcher_background">$expectedColor</color>'),
    );
    expect(colors, isNot(contains('#B3261E')));
    final icons = File('flutter_launcher_icons.yaml').readAsStringSync();
    expect(icons, contains('adaptive_icon_background: "$expectedColor"'));
    expect(icons, isNot(contains('#B3261E')));
  });
}
