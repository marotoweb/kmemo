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

    final colors = File(
      'android/app/src/main/res/values/colors.xml',
    ).readAsStringSync();
    expect(
      colors,
      contains('<color name="ic_launcher_background">#1E1E1E</color>'),
    );
    expect(colors, isNot(contains('#B3261E')));
  });
}
