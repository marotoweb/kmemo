// test/sync_prompts_test.dart

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/l10n/app_localizations.dart';
import 'package:kmemo/services/tag_config.dart';
import 'package:kmemo/ui/widgets/sync_prompts.dart';

Widget _app(String remoteFileId) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () =>
                requestSyncPassphrase(context, remoteFileId: remoteFileId),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the passphrase prompt names the tag config, not a note', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app(kTagConfigFileName));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Config encrypted in cloud'), findsOneWidget);
    expect(find.textContaining('shared tag config'), findsOneWidget);
    expect(find.text('Note encrypted in cloud'), findsNothing);
  });

  testWidgets('the passphrase prompt keeps the note wording for a note', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_app('some-note.json'));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Note encrypted in cloud'), findsOneWidget);
    expect(find.textContaining('This note is encrypted'), findsOneWidget);
    expect(find.text('Config encrypted in cloud'), findsNothing);
  });
}
