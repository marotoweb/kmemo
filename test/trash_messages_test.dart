// test/trash_messages_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/l10n/app_localizations_en.dart';
import 'package:kmemo/ui/trash_messages.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('"never" keeps the wording without a deadline', () {
    expect(trashMessage(l10n, retentionDays: 0), 'Note moved to trash');
    expect(
      trashMessage(l10n, retentionDays: 0, count: 3),
      '3 notes moved to trash',
    );
  });

  test('the configured days are named in the message', () {
    expect(
      trashMessage(l10n, retentionDays: 30),
      'Note moved to trash. It is deleted in 30 days.',
    );
    expect(
      trashMessage(l10n, retentionDays: 7, count: 2),
      '2 notes moved to trash. They are deleted in 7 days.',
    );
  });
}
