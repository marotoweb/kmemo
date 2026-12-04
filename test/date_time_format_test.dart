// test/date_time_format_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:kmemo/models/date_time_format.dart';

void main() {
  // A Sunday afternoon in December, so month and day are never ambiguous.
  final when = DateTime(2026, 12, 31, 14, 5);

  test('automatic follows the language', () {
    String format(String language) => formatNoteDateTime(
      when,
      dateChoice: DateFormatChoice.automatic,
      timeChoice: TimeFormatChoice.automatic,
      languageCode: language,
    );

    expect(format('pt'), '31/12/2026 14:05');
    expect(format('fr'), '31/12/2026 14:05');
    expect(format('it'), '31/12/2026 14:05');
    expect(format('es'), '31/12/2026 14:05');
    expect(format('de'), '31.12.2026 14:05');
    // English puts the month first and uses a 12-hour clock.
    expect(format('en'), '12/31/2026 2:05 PM');
  });

  test('the date choices win over the language', () {
    String date(DateFormatChoice choice, String language) => formatNoteDate(
      when,
      choice: choice,
      languageCode: language,
    );

    expect(date(DateFormatChoice.dayMonthYear, 'en'), '31/12/2026');
    expect(date(DateFormatChoice.monthDayYear, 'pt'), '12/31/2026');
    expect(date(DateFormatChoice.yearMonthDay, 'pt'), '2026-12-31');
    expect(date(DateFormatChoice.dayMonthYear, 'de'), '31/12/2026');
  });

  test('the time choices win over the language', () {
    String time(TimeFormatChoice choice, String language) => formatNoteTime(
      when,
      choice: choice,
      languageCode: language,
    );

    expect(time(TimeFormatChoice.h24, 'en'), '14:05');
    expect(time(TimeFormatChoice.h12, 'pt'), '2:05 PM');
    // Midnight and noon are the two cases a naive modulo gets wrong.
    expect(
      formatNoteTime(
        DateTime(2026, 12, 31, 0, 5),
        choice: TimeFormatChoice.h12,
        languageCode: 'pt',
      ),
      '12:05 AM',
    );
    expect(
      formatNoteTime(
        DateTime(2026, 12, 31, 12, 5),
        choice: TimeFormatChoice.h12,
        languageCode: 'pt',
      ),
      '12:05 PM',
    );
  });

  test('the note cards keep the order without the year', () {
    String card(DateFormatChoice choice, String language) => formatNoteDate(
      when,
      choice: choice,
      languageCode: language,
      includeYear: false,
    );

    expect(card(DateFormatChoice.automatic, 'en'), '12/31');
    expect(card(DateFormatChoice.automatic, 'pt'), '31/12');
    expect(card(DateFormatChoice.automatic, 'de'), '31.12');
    expect(card(DateFormatChoice.yearMonthDay, 'pt'), '12-31');
  });
}
