import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:nepanikar/app/l10n/app_localizations.dart';
import 'package:nepanikar/services/db/bpd/bpd_unlock_schedule.dart';

/// The programme's pacing is arithmetic, and arithmetic is where off-by-one lives.
///
/// Everything here is a pure function of the start date it is given, so it can
/// be checked without a database, a device or a seven-week wait — which matters,
/// because the alternative way to find a mistake in this file is for a
/// participant to be shown the wrong lesson on the wrong day.
void main() {
  // The formatter reads its words from the ARB and its month names from
  // `intl`, so both have to be loaded before the labels can be checked.
  late AppLocalizations cs;
  setUpAll(() async {
    await initializeDateFormatting('cs');
    cs = await AppLocalizations.delegate.load(const Locale('cs'));
  });

  group('per-user calendar', () {
    // Each person is counted from their own day one, so the arithmetic is
    // checked from an arbitrary start rather than from one date in the code.
    // Deliberately a start whose seven weeks run over the spring clock change
    // (28 March 2027): that day is 23 hours long, so anything counting in
    // hours rather than in calendar days slides a lesson onto the wrong date.
    final start = DateTime(2027, 3, 11);

    /// The calendar day after [date] — what the dates are compared against,
    /// because `Duration.inDays` is 0 across a 23-hour day and 1 across a
    /// 25-hour one.
    DateTime nextDay(DateTime date) => DateTime(date.year, date.month, date.day + 1);

    test('the first lesson opens on the day the programme is started', () {
      expect(bpdDayUnlockDate(start, 1, 1), start);
      expect(bpdWeekUnlockDate(start, 1), start);
    });

    test('every one of the 49 lessons lands on its own consecutive day', () {
      final dates = <DateTime>[
        for (var week = 1; week <= 7; week++)
          for (var day = 1; day <= 7; day++) bpdDayUnlockDate(start, week, day),
      ];

      expect(dates, hasLength(49));
      expect(dates.toSet(), hasLength(49), reason: 'two lessons share a day');

      for (var i = 1; i < dates.length; i++) {
        expect(dates[i], nextDay(dates[i - 1]), reason: 'gap before lesson ${i + 1}');
      }
    });

    test('weeks run straight on from each other, with no seam', () {
      // The bug this guards against is a week restarting its own count: week 2
      // day 1 has to be the day after week 1 day 7, not seven days after
      // week 1 day 1.
      for (var week = 1; week < 7; week++) {
        expect(
          bpdDayUnlockDate(start, week + 1, 1),
          nextDay(bpdDayUnlockDate(start, week, 7)),
          reason: 'seam before week ${week + 1}',
        );
      }
      expect(bpdWeekUnlockDate(start, 7), DateTime(2027, 4, 22));
    });

    test('every week falls on the same weekday the person started on', () {
      for (var week = 1; week <= 7; week++) {
        expect(bpdWeekUnlockDate(start, week).weekday, start.weekday, reason: 'week $week');
      }
    });

    test('the last lesson is seven weeks in', () {
      expect(bpdDayIndex(7, 7), 48);
      expect(bpdDayUnlockDate(start, 7, 7), DateTime(2027, 4, 28));
    });

    test('unlock dates are midnight, so a lesson opens on the day it says', () {
      for (var week = 1; week <= 7; week++) {
        for (var day = 1; day <= 7; day++) {
          final date = bpdDayUnlockDate(start, week, day);
          expect(date.hour, 0);
          expect(date.minute, 0);
          expect(date.second, 0);
        }
      }
    });

    test('a start just before the clocks change still counts calendar days', () {
      // Counting in hours slides a day backwards across the autumn change,
      // and anyone may now start in the week before one.
      final beforeAutumnChange = DateTime(2027, 10, 25);
      for (var day = 1; day <= 7; day++) {
        final date = bpdDayUnlockDate(beforeAutumnChange, 1, day);
        expect(date, DateTime(2027, 10, 24 + day), reason: 'day $day');
        expect(date.hour, 0, reason: 'day $day');
      }
    });

    test('the pilot cohort keeps the date its phones were scheduled on', () {
      // Not a live calendar any more: it is the anchor a pilot phone is
      // migrated onto, so updating in January does not move its lessons.
      expect(bpdPilotCohortStartDate, DateTime(2026, 9, 21));
      expect(bpdPilotCohortStartDate.weekday, DateTime.monday);
      expect(bpdDayUnlockDate(bpdPilotCohortStartDate, 7, 7), DateTime(2026, 11, 8));
    });
  });

  group('formatUnlockDateIn', () {
    String format(DateTime date) => formatUnlockDateIn(cs, 'cs', date);

    test('uses the Czech genitive month, not the nominative or Slovak', () {
      // Regression: the day list used to print "22. September" from a Slovak
      // month table of its own.
      expect(format(DateTime(2026, 9, 22)), startsWith('22. září'));
      expect(format(DateTime(2026, 10, 5)), startsWith('5. října'));
      expect(format(DateTime(2026, 1, 3)), startsWith('3. ledna'));
      expect(format(DateTime(2026, 5, 9)), startsWith('9. května'));
    });

    // Counted in calendar days, not by adding 24-hour durations: run this in
    // the week before a DST change and `add(Duration(days: 9))` lands at 23:00
    // on the eighth day, so the test asked for nine days and checked eight.
    // The same trap GEN-06 fixed in the unlock dates themselves.
    DateTime daysFromToday(int n) {
      final today = startOfDay(DateTime.now());
      return DateTime(today.year, today.month, today.day + n);
    }

    test('says how far off the day is', () {
      expect(format(daysFromToday(0)), contains('(dnes)'));
      expect(format(daysFromToday(1)), contains('(zítra)'));
      expect(format(daysFromToday(3)), contains('(za 3 dny)'));
      // Czech switches counted nouns after four.
      expect(format(daysFromToday(9)), contains('(za 9 dní)'));
    });

    test('a date already past reads as today rather than going negative', () {
      final yesterday = daysFromToday(-1);
      expect(format(yesterday), contains('(dnes)'));
    });
  });

  group('unlockDayAfter', () {
    test('floors to midnight whatever time of day it is given', () {
      final lateEvening = DateTime(2026, 9, 21, 23, 50);
      expect(unlockDayAfter(lateEvening, 1), DateTime(2026, 9, 22));
      expect(unlockDayAfter(lateEvening, 0), DateTime(2026, 9, 21));
    });

    test('crossing the October DST change still lands on midnight', () {
      // Adding a Duration across the boundary is 23 or 25 hours, which is what
      // the flooring in this helper exists to absorb.
      final beforeDst = DateTime(2026, 10, 24);
      final after = unlockDayAfter(beforeDst, 3);
      expect(after.hour, 0);
      expect(after.day, 27);
      expect(after.month, 10);
    });
  });
}
