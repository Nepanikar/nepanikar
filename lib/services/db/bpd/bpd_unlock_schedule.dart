/// When the programme opens the next day or week.
///
/// Unlocks land at **midnight local time**, not at the clock time the user
/// happened to press "Začít svou cestu". Someone who starts at 23:50 would
/// otherwise wait until 23:50 the following evening for day 2 — the app would
/// be holding a lesson back for almost a whole day the user experiences as
/// "tomorrow".
library;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepanikar/app/l10n/app_localizations.dart';
import 'package:nepanikar/app/l10n/ext.dart';

/// Midnight at the start of [date], in local time.
DateTime startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);

/// Midnight [days] calendar days after [from].
///
/// Counts in calendar days, not in hours. `add(Duration(days: n))` adds exactly
/// 24n hours, and the day the clocks go back is 23 — so on 25 October 2026 that
/// arithmetic slid a day backwards and every lesson after it landed one day
/// early. Weeks 6 and 7 of the pilot would have opened on a Sunday.
///
/// `DateTime` normalises an out-of-range day field, so this stays on the
/// calendar and stays at local midnight through any offset change.
DateTime unlockDayAfter(DateTime from, int days) =>
    DateTime(from.year, from.month, from.day + days);

/// The day the pilot cohort started: Monday 21 September 2026.
///
/// One fixed date for everyone, because the pilot was one cohort in one study:
/// the researcher supported them together, and she needed "everybody is on day
/// 9 today" to be a true sentence.
///
/// The study ends with 2026, so this is nobody's day one any more. It is kept
/// as the anchor the pilot's phones keep: recounting them from their own first
/// tap would move every lesson later and lock ones they already have open.
/// Everyone else is counted from their own start — see
/// `UserSettingsDao.getBpdProgrammeStart`.
///
/// Not `const`: `DateTime` has no const constructor.
DateTime get bpdPilotCohortStartDate => DateTime(2026, 9, 21);

/// Days into the programme that week [weekNumber], day [dayNumber] sits at.
///
/// One lesson per calendar day, straight through the weeks: week 1 day 1 is
/// day 0, week 2 day 1 is day 7.
int bpdDayIndex(int weekNumber, int dayNumber) => (weekNumber - 1) * 7 + (dayNumber - 1);

/// Midnight of the day a given lesson opens, counted from [programmeStart].
///
/// [programmeStart] is this person's own day one, not a date shared with
/// anybody else. Someone who falls behind finds several lessons open at once;
/// the sequence rule (see [BpdDaysDao.firstUnfinishedDayBefore]) still holds
/// them to the order, so the calendar is a ceiling rather than a timetable.
DateTime bpdDayUnlockDate(DateTime programmeStart, int weekNumber, int dayNumber) =>
    unlockDayAfter(programmeStart, bpdDayIndex(weekNumber, dayNumber));

/// Midnight of the day a week's first lesson opens.
DateTime bpdWeekUnlockDate(DateTime programmeStart, int weekNumber) =>
    bpdDayUnlockDate(programmeStart, weekNumber, 1);

/// "21. září (zítra)" — the date plus how far off it is.
///
/// One implementation for the whole programme. There were two, and the one on
/// the day list was written in Slovak ("Odomkne sa 22. September"), which is
/// the kind of thing that survives precisely because it is duplicated.
///
/// The clock time is deliberately left out: lessons open at midnight, so an
/// hour on the label only suggests there is one worth waiting for.
String formatBpdUnlockDate(BuildContext context, DateTime date) =>
    formatUnlockDateIn(context.l10n, Localizations.localeOf(context).toString(), date);

/// [formatBpdUnlockDate] without a [BuildContext], so it can be tested directly.
///
/// The month comes from `intl` rather than a table of our own: Czech needs the
/// genitive ("21. září", not "Září"), which is exactly the form `MMMMd` uses,
/// and every other locale then gets its own convention for free.
String formatUnlockDateIn(AppLocalizations l10n, String locale, DateTime date) {
  final days = startOfDay(date).difference(startOfDay(DateTime.now())).inDays;

  final String relative;
  if (days <= 0) {
    relative = l10n.dbt_unlocks_today;
  } else if (days == 1) {
    relative = l10n.dbt_unlocks_tomorrow;
  } else {
    // Czech counts 2–4 differently from 5 and up ("za 3 dny" / "za 9 dní");
    // Intl picks whichever form the active locale asks for.
    relative = Intl.plural(
      days,
      few: l10n.dbt_unlocks_in_days_few(days),
      other: l10n.dbt_unlocks_in_days_other(days),
      locale: locale,
    );
  }

  return l10n.dbt_unlocks_date(DateFormat.MMMMd(locale).format(date), relative);
}
