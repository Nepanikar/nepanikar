import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart' as flutter_localizations;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepanikar/app/generated/fonts.gen.dart';
import 'package:nepanikar/app/l10n/app_localizations.dart';
import 'package:nepanikar/app/theme/dark_theme.dart';
import 'package:nepanikar/app/theme/theme.dart';
import 'package:nepanikar/helpers/localization_helpers.dart';
import 'package:nepanikar/providers/mood_chart_filter_provider.dart';
import 'package:nepanikar/providers/mood_heatmap_filter_provider.dart';
import 'package:nepanikar/providers/mood_state_provider.dart';
import 'package:nepanikar/services/db/my_records/emotions_dao.dart';
import 'package:nepanikar/services/db/my_records/mood_track_dao.dart';
import 'package:nepanikar/services/db/user_settings/user_settings_dao.dart';
import 'package:nepanikar/utils/app_setup.dart';
import 'package:nepanikar/utils/registry.dart';
import 'package:nepanikar/widgets/nepanikar_scroll_behavior.dart';
import 'package:nepanikar_contacts_gen/nepanikar_contacts_gen.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setup();
  runApp(const Nepanikar());
}

class Nepanikar extends StatelessWidget {
  const Nepanikar({super.key});

  GoRouter get _goRouter => registry.get<GoRouter>();

  UserSettingsDao get _userSettingsDao => registry.get<UserSettingsDao>();
  EmotionsDao get _emotionsDao => registry.get<EmotionsDao>();
  MoodTrackDao get _trackDao => registry.get<MoodTrackDao>();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<MoodChartFilterProvider>(create: (_) => MoodChartFilterProvider()),
        ChangeNotifierProvider<MoodState>(create: (_) => MoodState(_emotionsDao, _trackDao)),
        ChangeNotifierProvider<MoodHeatmapFilterProvider>(
          create: (_) => MoodHeatmapFilterProvider(),
        ),
      ],
      child: StreamBuilder<Locale>(
        stream: _userSettingsDao.localeStream,
        builder: (_, snapshot) {
          final locale = snapshot.data;
          return StreamBuilder<ThemeMode>(
            stream: _userSettingsDao.themeModeStream,
            builder: (context, snapshot) {
              final themeMode = snapshot.data ?? ThemeMode.system;
              return StreamBuilder<Color>(
                stream: _userSettingsDao.mainColorStream,
                builder: (context, snapshot) {
                  final inputMainColor = snapshot.data ?? Theme.of(context).primaryColor;
                  return MaterialApp.router(
                    debugShowCheckedModeBanner: false,
                    title: _getAppNameFromLocale(locale),
                    theme: NepanikarTheme.getThemeData(
                      fontFamily: locale?.languageCode == NepanikarLanguages.uk.languageCode
                          ? null
                          : FontFamily.satoshi,
                      mainColor: inputMainColor,
                    ),
                    darkTheme: darkTheme.getThemeData(
                      fontFamily: locale?.languageCode == NepanikarLanguages.uk.languageCode
                          ? null
                          : FontFamily.satoshi,
                      mainColor: inputMainColor,
                    ),
                    themeMode: themeMode,
                    localizationsDelegates: const [
                      AppLocalizations.delegate,
                      GlobalMaterialLocalizations.delegate,
                      flutter_localizations.GlobalWidgetsLocalizations.delegate,
                      GlobalCupertinoLocalizations.delegate,
                    ],
                    supportedLocales: AppLocalizations.supportedLocales,
                    locale: locale,
                    routerConfig: _goRouter,
                    builder: (context, child) {
                      return child != null
                          // ignore: deprecated_member_use
                          ? MaterialUiCompatibilityBridge(
                              child: ScrollConfiguration(
                                behavior: NepanikarScrollBehavior(),
                                child: MediaQuery(
                                  // To not influence app's font size by the system font size.
                                  // TODO: Should be resolved, accessibility is important.
                                  data: MediaQuery.of(
                                    context,
                                  ).copyWith(textScaler: TextScaler.noScaling),
                                  child: child,
                                ),
                              ),
                            )
                          : const SizedBox.shrink();
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

String _getAppNameFromLocale(Locale? locale) {
  final appLangCode = locale?.languageCode ?? platformLocale;

  if (appLangCode == NepanikarLanguages.cs.languageCode) {
    return 'Nepanikař';
  } else if (appLangCode == NepanikarLanguages.sk.languageCode) {
    return 'Nepanikár';
  }
  return "Don't panic";
}
