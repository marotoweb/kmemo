// test/sync_message_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/l10n/app_localizations_en.dart';
import 'package:kmemo/ui/sync_message.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('nothing to do says everything is up to date', () {
    expect(
      syncResultMessage(l10n, synced: 0, deleted: 0),
      'Everything is up to date.',
    );
  });

  test('a cycle that only deletes reports the deletions', () {
    expect(
      syncResultMessage(l10n, synced: 0, deleted: 1),
      'Sync completed: 1 note(s) deleted.',
    );
  });

  test('a cycle that only syncs reports the notes', () {
    expect(
      syncResultMessage(l10n, synced: 2, deleted: 0),
      'Sync completed: 2 note(s) synced.',
    );
  });

  test('a mixed cycle reports both counts', () {
    expect(
      syncResultMessage(l10n, synced: 2, deleted: 1),
      'Sync completed: 2 synced, 1 deleted.',
    );
  });
}
