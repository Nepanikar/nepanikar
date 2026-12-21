import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepanikar/app/generated/assets.gen.dart';
import 'package:nepanikar/app/l10n/ext.dart';
import 'package:nepanikar/helpers/color_helpers.dart';
import 'package:nepanikar/providers/mood_heatmap_filter_provider.dart';
import 'package:nepanikar/screens/home/my_records/dbt/dbt_records_screen.dart';
import 'package:nepanikar/screens/home/my_records/diary/my_records_diary_records_screen.dart';
import 'package:nepanikar/screens/home/my_records/food_records/my_records_food_records_list_screen.dart';
import 'package:nepanikar/screens/home/my_records/journal/my_records_journal_records_screen.dart';
import 'package:nepanikar/screens/home/my_records/mood/mood_records_screen.dart';
import 'package:nepanikar/screens/home/my_records/my_records_sleep_track_screen.dart';
import 'package:nepanikar/widgets/long_tile.dart';
import 'package:nepanikar/widgets/nepanikar_screen_wrapper.dart';
import 'package:nepanikar_contacts_gen/nepanikar_contacts_gen.dart';
import 'package:provider/provider.dart';

part 'my_records_screen.g.dart';

@TypedGoRoute<MyRecordsRoute>(path: '/home/my-records')
class MyRecordsRoute extends GoRouteData with $MyRecordsRoute {
  const MyRecordsRoute();

  @override
  Widget build(BuildContext context, _) => const MyRecordsScreen();
}

class MyRecordsScreen extends StatelessWidget {
  const MyRecordsScreen({super.key, this.showBottomNavbar = true});

  final bool showBottomNavbar;

  @override
  Widget build(BuildContext context) {
    final colorFilter = svgColorFilterBasedOnDarkMode(context);

    final locale = Localizations.localeOf(context);
    final isCzOrSk = [
      NepanikarLanguages.cs.languageCode,
      NepanikarLanguages.sk.languageCode,
    ].contains(locale.languageCode);

    final modules = <Widget>[
      LongTile(
        text: context.l10n.depression_mood,
        image: Assets.illustrations.modules.moodTracker.svg(colorFilter: colorFilter),
        onTap: () {
          Provider.of<MoodHeatmapFilterProvider>(
            context,
            listen: false,
          ).setFilter(HeatmapFilter.initial);
          context.push(const MoodRecordsRoute(fromMoodPicker: false).location);
        },
      ),
      LongTile(
        text: context.l10n.sleep_title,
        image: Assets.illustrations.modules.sleepTracker.svg(colorFilter: colorFilter),
        onTap: () => context.push(const MyRecordsSleepTrackRoute().location),
      ),
      LongTile(
        text: context.l10n.diary,
        image: Assets.illustrations.modules.diary.svg(colorFilter: colorFilter),
        onTap: () => context.push(const MyRecordsDiaryRecordsRoute().location),
      ),
      LongTile(
        text: context.l10n.journal,
        image: Assets.illustrations.modules.journal.svg(colorFilter: colorFilter),
        onTap: () => context.push(const MyRecordsJournalRecordsRoute().location),
      ),
      LongTile(
        text: context.l10n.food_records,
        image: Assets.illustrations.modules.foodTracker.svg(colorFilter: colorFilter),
        onTap: () => context.push(const MyRecordsFoodRecordsListRoute().location),
      ),
      // The programme's own records — the rescue package among them — used to
      // hang off a single icon inside a week, where nobody found them. Shown
      // to everyone: the access-code gate went with "DBT published", and the
      // programme's tab is now always in the navbar, so hiding its records
      // until someone starts would be the odd one out.
      if (isCzOrSk)
        LongTile(
          text: context.l10n.dbt_programme,
          image: Icon(Icons.self_improvement, size: 32, color: svgColorBasedOnDarkMode(context)),
          onTap: () => context.push(const DbtRecordsRoute().location),
        ),
    ];

    return NepanikarScreenWrapper(
      appBarTitle: context.l10n.my_records,
      showBottomNavbar: showBottomNavbar,
      children: modules,
    );
  }
}
