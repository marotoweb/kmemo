// lib/models/date_time_format.dart

/// How a date is shown in the app.
///
/// [automatic] follows the language: English puts the month first, German uses
/// dots, and the other languages use day/month/year.
enum DateFormatChoice { automatic, dayMonthYear, monthDayYear, yearMonthDay }

/// How a time is shown in the app.
///
/// [automatic] follows the language: English uses a 12-hour clock, the other
/// languages use 24 hours.
enum TimeFormatChoice { automatic, h24, h12 }

/// The date part of [when], formatted with the choice and [languageCode].
///
/// [includeYear] is false for the note cards, where the year would take space
/// the preview needs. A month/day/year order without a year keeps the same
/// order.
String formatNoteDate(
  DateTime when, {
  required DateFormatChoice choice,
  required String languageCode,
  bool includeYear = true,
}) {
  final day = _two(when.day);
  final month = _two(when.month);
  switch (choice) {
    case DateFormatChoice.automatic:
      if (languageCode == 'en') {
        return includeYear
            ? '${when.month}/${when.day}/${when.year}'
            : '${when.month}/${when.day}';
      }
      if (languageCode == 'de') {
        return includeYear
            ? '$day.$month.${when.year}'
            : '$day.$month';
      }
      return includeYear ? '$day/$month/${when.year}' : '$day/$month';
    case DateFormatChoice.dayMonthYear:
      return includeYear ? '$day/$month/${when.year}' : '$day/$month';
    case DateFormatChoice.monthDayYear:
      return includeYear
          ? '${when.month}/${when.day}/${when.year}'
          : '${when.month}/${when.day}';
    case DateFormatChoice.yearMonthDay:
      return includeYear ? '${when.year}-$month-$day' : '$month-$day';
  }
}

/// The time part of [when], formatted with the choice and [languageCode].
String formatNoteTime(
  DateTime when, {
  required TimeFormatChoice choice,
  required String languageCode,
}) {
  final use12 = switch (choice) {
    TimeFormatChoice.h12 => true,
    TimeFormatChoice.h24 => false,
    TimeFormatChoice.automatic => languageCode == 'en',
  };
  if (!use12) return '${_two(when.hour)}:${_two(when.minute)}';
  final hour = when.hour % 12 == 0 ? 12 : when.hour % 12;
  final suffix = when.hour < 12 ? 'AM' : 'PM';
  return '$hour:${_two(when.minute)} $suffix';
}

/// Date and time of [when] for the places where an exact moment is shown (the
/// note editor and the sync status).
String formatNoteDateTime(
  DateTime when, {
  required DateFormatChoice dateChoice,
  required TimeFormatChoice timeChoice,
  required String languageCode,
  bool includeYear = true,
}) {
  return '${formatNoteDate(when, choice: dateChoice, languageCode: languageCode, includeYear: includeYear)} '
      '${formatNoteTime(when, choice: timeChoice, languageCode: languageCode)}';
}

String _two(int value) => value.toString().padLeft(2, '0');
