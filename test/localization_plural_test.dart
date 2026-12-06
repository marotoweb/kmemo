// test/localization_plural_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/l10n/app_localizations_en.dart';
import 'package:kmemo/l10n/app_localizations_fr.dart';
import 'package:kmemo/l10n/app_localizations_pt.dart';

void main() {
  test('zero tag counts do not read as one in Portuguese and French', () {
    // Portuguese and French treat 0 as the "one" plural category, so every
    // count needs an explicit zero branch.
    final pt = AppLocalizationsPt();
    final fr = AppLocalizationsFr();
    expect(pt.tagsNoteCount(0), 'Sem notas');
    expect(fr.tagsNoteCount(0), 'Aucune note');
    expect(AppLocalizationsEn().tagsNoteCount(0), 'No notes');
    expect(pt.tagsNoteCount(1), '1 nota');
    expect(pt.tagsNoteCount(2), '2 notas');
  });

  test('zero license counts do not read as one in Portuguese and French', () {
    final pt = AppLocalizationsPt();
    final fr = AppLocalizationsFr();
    expect(pt.licensesCount(0), 'Sem bibliotecas');
    expect(pt.licenseCount(0), 'Sem licenças');
    expect(fr.licensesCount(0), 'Aucune bibliothèque');
    expect(fr.licenseCount(0), 'Aucune licence');
    expect(AppLocalizationsEn().licensesCount(0), 'No libraries');
    expect(AppLocalizationsEn().licenseCount(0), 'No licenses');
  });
}
