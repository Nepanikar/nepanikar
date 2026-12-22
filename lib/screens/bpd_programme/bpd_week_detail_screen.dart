import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepanikar/app/l10n/ext.dart';
import 'package:nepanikar/app/theme/colors.dart';
import 'package:nepanikar/screens/bpd_programme/shared/day_pause_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week1/day1_onboarding/day1_onboarding_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week1/day2_spoko/day2_spoko_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week1/day7_reflection/day7_reflection_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week1/spoko_day/spoko_day_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week2/day1_mindfulness_intro/day1_mindfulness_intro_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week2/day2_what_skills/day2_what_skills_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week2/day3_how_skills/day3_how_skills_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week2/day4_breathing/day4_breathing_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week2/day6_techniques/day6_techniques_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week2/day7_summary/day7_summary_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week3/day1_emotions/day1_emotions_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week3/day2_describe/day2_describe_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week3/day3_check_facts/day3_check_facts_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week3/day4_opposite_action/day4_opposite_action_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week3/day5_spoko_recall/day5_spoko_recall_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week3/day7_summary/day7_summary_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week4/day1_stress/day1_stress_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week4/day2_crisis_skills/day2_crisis_skills_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week4/day4_mindfulness_stress/day4_mindfulness_stress_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week4/day5_uznavam/day5_uznavam_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week4/day7_summary/day7_summary_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week5/day1_impulsivity/day1_impulsivity_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week5/day2_life_threatening/day2_life_threatening_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week5/day4_prevention/day4_prevention_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week5/day5_mindfulness/day5_mindfulness_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week5/day7_summary/day7_summary_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week6/day1_relationships/day1_relationships_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week6/day2_communication/day2_communication_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week6/day3_je_vyzva/day3_je_vyzva_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week6/day5_self_esteem/day5_self_esteem_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week6/day7_summary/day7_summary_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week7/day1_appreciation/day1_appreciation_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week7/day7_conclusion/day7_conclusion_screen.dart';
import 'package:nepanikar/screens/bpd_programme/weeks/week7/recap_days/week7_recap_day_screen.dart';
import 'package:nepanikar/screens/bpd_programme/widgets/bpd_help_button.dart';
import 'package:nepanikar/screens/bpd_programme/widgets/day_preview_sheet.dart';
import 'package:nepanikar/screens/home/my_records/dbt/dbt_records_screen.dart';
import 'package:nepanikar/services/db/bpd/bpd_day_models.dart';
import 'package:nepanikar/services/db/bpd/bpd_days_dao.dart';
import 'package:nepanikar/services/db/bpd/bpd_unlock_schedule.dart';
import 'package:nepanikar/services/db/user_settings/user_settings_dao.dart';
import 'package:nepanikar/utils/registry.dart';

part 'bpd_week_detail_screen.g.dart';

/// Weeks that already have implemented day content. The weeks skill tree
/// unlocks only these; the rest stay locked until their content is built
/// (keep in sync with `_weekDaysContent` below).
const Set<int> kImplementedBpdWeeks = {1, 2, 3, 4, 5, 6, 7};

enum _DayRouteType {
  regular,
  onboarding,
  pause,
  week1Day2Spoko,
  week1Day3Potrava,
  week1Day4Latky,
  week1Day5Kondice,
  week1Day6Onemocneni,
  week1Day7Reflexe,
  // Week 2 - Mindfulness
  week2Day1MindfulnessIntro,
  week2Day2WhatSkills,
  week2Day3HowSkills,
  week2Day4Breathing,
  week2Day6Techniques,
  week2Day7Summary,
  // Week 3 - Emoční regulace
  week3Day1Emotions,
  week3Day2Describe,
  week3Day3CheckFacts,
  week3Day4OppositeAction,
  week3Day5SpokoRecall,
  week3Day7Summary,
  // Week 4 - Snášení tísně
  week4Day1Stress,
  week4Day2CrisisSkills,
  week4Day4Mindfulness,
  week4Day5Uznavam,
  week4Day7Summary,
  // Week 5 - Impulzivní chování
  week5Day1Impulsivity,
  week5Day2LifeThreatening,
  week5Day4Prevention,
  week5Day5Mindfulness,
  week5Day7Summary,
  // Week 6 - Mezilidské vztahy a sebepojetí
  week6Day1Relationships,
  week6Day2Communication,
  week6Day3JeVyzva,
  week6Day5SelfEsteem,
  week6Day7Summary,
  // Week 7 - Závěr programu
  week7Day1Appreciation,
  week7Day2Mindfulness,
  week7Day3Emotions,
  week7Day4Distress,
  week7Day5Impulsivity,
  week7Day6Relationships,
  week7Day7Conclusion,
}

@TypedGoRoute<BpdWeekDetailScreenRoute>(path: '/bpd-programme/week/:weekNumber')
class BpdWeekDetailScreenRoute extends GoRouteData with $BpdWeekDetailScreenRoute {
  const BpdWeekDetailScreenRoute({required this.weekNumber});

  final int weekNumber;

  @override
  Widget build(BuildContext context, _) => BpdWeekDetailScreen(weekNumber: weekNumber);
}

class BpdWeekDetailScreen extends StatefulWidget {
  const BpdWeekDetailScreen({super.key, required this.weekNumber});

  final int weekNumber;

  @override
  State<BpdWeekDetailScreen> createState() => _BpdWeekDetailScreenState();
}

class _BpdWeekDetailScreenState extends State<BpdWeekDetailScreen> {
  BpdDaysDao get _bpdDaysDao => registry.get<BpdDaysDao>();
  UserSettingsDao get _userSettingsDao => registry.get<UserSettingsDao>();

  List<BpdDayProgress> _daysProgress = [];
  bool _isLoading = true;
  Timer? _timer;

  final Map<int, List<_DayContentData>> _weekDaysContent = {
    1: [
      const _DayContentData(
        title: 'Představení průvodce',
        description:
            'Vítej v průvodci! Seznámíš se s tím, co tě čeká během následujících 7 týdnů, dozvíš se něco o HPO a DBT, zaznamenáš si svou náladu a nastavíš si první SMART cíl.',
        estimatedTime: '15-20',
        activityType: _DayActivity.intro,
        routeType: _DayRouteType.onboarding,
      ),
      const _DayContentData(
        title: 'SPOKO + Spánek',
        description:
            'Seznámíš se s modelem SPOKO – základními oblastmi péče o tělo a psychickou stabilitu. Dnešní zaměření je spánek: zmapuješ si svůj současný stav a můžeš si vybrat malou výzvu, kterou dnes zkusíš.',
        estimatedTime: '5-10',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week1Day2Spoko,
      ),
      const _DayContentData(
        title: 'Potrava',
        description:
            'Druhá oblast modelu SPOKO – potrava. Jídlo ovlivňuje nejen tělo, ale i emoce, energii a zvládání stresu. Zmapuješ si svůj současný stav a můžeš si vybrat malou výzvu.',
        estimatedTime: '5-10',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week1Day3Potrava,
      ),
      const _DayContentData(
        title: 'Ne omamným látkám',
        description:
            'Téma omamných látek a jejich vlivu na náladu, spánek a zvládání stresu. Bez hodnocení si všimneš svého vztahu k nim a můžeš si zkusit malou výzvu.',
        estimatedTime: '5-10',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week1Day4Latky,
      ),
      const _DayContentData(
        title: 'Kondice',
        description:
            'Pohyb a fyzická aktivita mají přímý vliv na náladu, stres i energii. Nejde o výkon, ale o to, jak se tělo cítí v pohybu. Vyber si malou pohybovou výzvu.',
        estimatedTime: '5-10',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week1Day5Kondice,
      ),
      const _DayContentData(
        title: 'Léčba onemocnění',
        description:
            'Poslední oblast modelu SPOKO. Tělesné i psychické zdraví jsou propojené. Všimneš si, jak se staráš o své zdraví, a stanovíš si poslední výzvu tohoto týdne.',
        estimatedTime: '5-10',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week1Day6Onemocneni,
      ),
      const _DayContentData(
        title: 'Reflexe SPOKO a týdne',
        description:
            'Máme za sebou první týden! Připomeneš si oblasti modelu SPOKO a zamyslíš se nad tím, co ti přinesly, která byla nejvíc relevantní a co si chceš odnést dál.',
        estimatedTime: '5-10',
        activityType: _DayActivity.reflection,
        routeType: _DayRouteType.week1Day7Reflexe,
      ),
    ],
    2: [
      const _DayContentData(
        title: 'Edukace všímavosti',
        description:
            'Dozvíš se, co je všímavost a proč je v DBT považovaná za základní dovednost, na které stojí všechny ostatní.',
        estimatedTime: '5-10',
        activityType: _DayActivity.education,
        routeType: _DayRouteType.week2Day1MindfulnessIntro,
      ),
      const _DayContentData(
        title: 'Co dovednosti',
        description:
            'Tři dovednosti, které popisují, co vlastně děláš, když praktikuješ všímavost – pozorování, popisování a participace. Z každé si vybereš aspoň dvě cvičení na dnešní den.',
        estimatedTime: '10-15',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week2Day2WhatSkills,
      ),
      const _DayContentData(
        title: 'Jak dovednosti',
        description:
            'Jak ty dovednosti vykonávat – jednomyslně, bez hodnocení a efektivně. Opět si z každé nabídky vybereš aspoň dvě cvičení.',
        estimatedTime: '10-15',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week2Day3HowSkills,
      ),
      const _DayContentData(
        title: 'Všímavé dýchání',
        description:
            'Dech pomáhá zastavit se a ukotvit v přítomném okamžiku. Vybereš si z několika dechových cvičení – zbytek si můžeš uložit do záchranného balíčku.',
        estimatedTime: '5-10',
        activityType: _DayActivity.exercise,
        routeType: _DayRouteType.week2Day4Breathing,
      ),
      const _DayContentData(
        title: 'Pauza',
        description:
            'Dnešek bude ve znamení pauzy od průvodce. Už teď máš za sebou spoustu skvělé práce – využij dnešní den k regeneraci.',
        estimatedTime: '2',
        activityType: _DayActivity.rest,
        routeType: _DayRouteType.pause,
      ),
      const _DayContentData(
        title: 'Techniky všímavosti',
        description:
            'Rozšíříme naši znalost všímavých technik – skenování těla, všímavá chůze, jedení, naslouchání i všech pět smyslů pohromadě. Jedno si dnes vyzkoušíš.',
        estimatedTime: '5-10',
        activityType: _DayActivity.exercise,
        routeType: _DayRouteType.week2Day6Techniques,
      ),
      const _DayContentData(
        title: 'Shrnutí týdne',
        description:
            'Máme za sebou druhý týden. Zamyslíš se nad tím, co pro tebe bylo nejzajímavější, co ses naučil/a a kdy ti všímavost pomohla.',
        estimatedTime: '5-10',
        activityType: _DayActivity.reflection,
        routeType: _DayRouteType.week2Day7Summary,
      ),
    ],
    3: [
      const _DayContentData(
        title: 'Edukace o emocích',
        description:
            'Co je emoční regulace, k čemu jednotlivé emoce slouží a proč je jejich zvládání někdy tak těžké. Na konci si zkusíš zbořit několik mýtů o emocích.',
        estimatedTime: '15-20',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week3Day1Emotions,
      ),
      const _DayContentData(
        title: 'Validace a popis emocí',
        description:
            'Emoce mají strukturu – rozebereme si jednu tvoji situaci jako ve zpomaleném filmu. A naučíš se uznat, že máš právo cítit to, co cítíš.',
        estimatedTime: '15-20',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week3Day2Describe,
      ),
      const _DayContentData(
        title: 'Ověřování faktů',
        description:
            'Mezi událostí a emocí stojí myšlenka. Když ověříš fakta, můžeš změnit i to, co cítíš. Čeká tě nejdelší cvičení průvodce – ale nemusíš ho stihnout naráz.',
        estimatedTime: '15-20',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week3Day3CheckFacts,
      ),
      const _DayContentData(
        title: 'Opačná akce',
        description:
            'Technika, kdy jednáš opačně, než by tě emoce nutila – ve třech rovinách. Dnes je to jen na čtení, žádné vyplňování.',
        estimatedTime: '5-10',
        activityType: _DayActivity.education,
        routeType: _DayRouteType.week3Day4OppositeAction,
      ),
      const _DayContentData(
        title: 'Když to, co děláš, nefunguje',
        description:
            'Krátké připomenutí: když dovednosti nezabírají, bývá to tělo. Vrátíme se k modelu SPOKO z prvního týdne.',
        estimatedTime: '5',
        activityType: _DayActivity.reminder,
        routeType: _DayRouteType.week3Day5SpokoRecall,
      ),
      const _DayContentData(
        title: 'Pauza',
        description:
            'Dnes průvodce vynecháme. Máš za sebou skvělý pokrok a zasloužíš si chvilku odpočinku.',
        estimatedTime: '2',
        activityType: _DayActivity.rest,
        routeType: _DayRouteType.pause,
      ),
      const _DayContentData(
        title: 'Shrnutí týdne',
        description:
            'Uzavíráme třetí týden. Zamyslíš se nad tím, co pro tebe bylo klíčové, co se ti podařilo uvést do praxe a kde dovednost využiješ dál.',
        estimatedTime: '5-10',
        activityType: _DayActivity.reflection,
        routeType: _DayRouteType.week3Day7Summary,
      ),
    ],
    4: [
      const _DayContentData(
        title: 'Edukace o stresu',
        description:
            'Kdy je stres přirozený a užitečný a kdy se mění v distres. Dnes jen čtení – tenhle týden bude o akutních chvílích.',
        estimatedTime: '5-10',
        activityType: _DayActivity.education,
        routeType: _DayRouteType.week4Day1Stress,
      ),
      const _DayContentData(
        title: 'Dovednosti pro překonání krize',
        description:
            'Dva nástroje pro nejtěžší chvíle – STOP a TIPS. Naučíš se i to, kdy je použít a kdy naopak ne. Na konci si zkusíš svalovou relaxaci.',
        estimatedTime: '15-20',
        activityType: _DayActivity.educationTechnique,
        routeType: _DayRouteType.week4Day2CrisisSkills,
      ),
      const _DayContentData(
        title: 'Pauza',
        description:
            'Dnes průvodce vynecháme. Udělal/a jsi velký pokrok a zasloužíš si chvíli klidu pro načerpání nové energie.',
        estimatedTime: '2',
        activityType: _DayActivity.rest,
        routeType: _DayRouteType.pause,
      ),
      const _DayContentData(
        title: 'Všímavost u stresu',
        description:
            'Jak všímavost z druhého týdne pomáhá ve stresu – v daný moment i dlouhodobě. Na konci si jednu techniku vylosuješ.',
        estimatedTime: '10',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week4Day4Mindfulness,
      ),
      const _DayContentData(
        title: 'Techniky pro zvládnutí okamžiku krize',
        description:
            'UZNÁVÁM – sedm drobných triků, které odvedou pozornost, dokud bouře neodezní. Označíš si, co jsi z nich zkusil/a.',
        estimatedTime: '15',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week4Day5Uznavam,
      ),
      const _DayContentData(
        title: 'Pauza',
        description:
            'Dnes si dopřejeme volnější den bez průvodce. Máš za sebou opravdu velký kus práce.',
        estimatedTime: '2',
        activityType: _DayActivity.rest,
        routeType: _DayRouteType.pause,
      ),
      const _DayContentData(
        title: 'Shrnutí týdne',
        description:
            'Uzavíráme čtvrtý týden. Zamyslíš se nad tím, co ti nejvíc dalo, co se ti podařilo použít a kde se dovednost nabídne dál.',
        estimatedTime: '5-10',
        activityType: _DayActivity.reflection,
        routeType: _DayRouteType.week4Day7Summary,
      ),
    ],
    5: [
      const _DayContentData(
        title: 'Edukace o impulzivitě',
        description:
            'Proč jednáme rychle a bez rozmyslu — a co s tím. Rozebereš si jednu '
            'svoji situaci krok za krokem řetězovou analýzou.',
        estimatedTime: '20-25',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week5Day1Impulsivity,
      ),
      const _DayContentData(
        title: 'Život ohrožující chování',
        // The day is voluntary and the source says so first; the list entry
        // has to say it too, because this is read before the warning.
        description:
            'Citlivé téma, dnešek je dobrovolný. Technika STOP a vlastní seznam '
            'toho, co udělat místo ublížení si.',
        estimatedTime: '15',
        activityType: _DayActivity.educationTechnique,
        routeType: _DayRouteType.week5Day2LifeThreatening,
      ),
      const _DayContentData(
        title: 'Pauza',
        // Day-agnostic: Day 2 is voluntary, so this must read the same whether
        // or not it was taken.
        description:
            'Máš za sebou velký kus cesty a je přirozené cítit únavu. Dovol si '
            'zpomalit a postarat se o sebe s laskavostí.',
        estimatedTime: '2',
        activityType: _DayActivity.rest,
        routeType: _DayRouteType.pause,
      ),
      const _DayContentData(
        title: 'Plánování a prevence',
        description:
            'Vlastní plán pro chvíle, kdy přijde silné nutkání — spouštěče, '
            'bezpečnostní kroky, kontakty a každodenní péče.',
        estimatedTime: '15-20',
        activityType: _DayActivity.exercise,
        routeType: _DayRouteType.week5Day4Prevention,
      ),
      const _DayContentData(
        title: 'Všímavost',
        description:
            'Jak všímavost pomáhá zastavit se dřív, než impulz převezme řízení. '
            'Na konci si techniku vylosuješ nebo vybereš.',
        estimatedTime: '10',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week5Day5Mindfulness,
      ),
      const _DayContentData(
        title: 'Pauza',
        description: 'Dnešek bude dnem odpočinku. I pauza je součástí cesty vpřed.',
        estimatedTime: '2',
        activityType: _DayActivity.rest,
        routeType: _DayRouteType.pause,
      ),
      const _DayContentData(
        title: 'Shrnutí týdne',
        description:
            'Uzavíráme pátý týden. Zamyslíš se nad tím, co ti nejvíc dalo, co se '
            'ti podařilo použít a kde se dovednost nabídne dál.',
        estimatedTime: '5-10',
        activityType: _DayActivity.reflection,
        routeType: _DayRouteType.week5Day7Summary,
      ),
    ],
    6: [
      const _DayContentData(
        title: 'Edukace o vztazích',
        description:
            'Proč jsou vztahy těžké a jaké mýty nám v nich brání. Dvacet čtyři '
            'přesvědčení, která si zkusíš zpochybnit vlastními slovy.',
        estimatedTime: '15-20',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week6Day1Relationships,
      ),
      const _DayContentData(
        title: 'Dovednosti pro komunikaci s druhými',
        description:
            'PSANÍČKo — sedm kroků, jak požádat o svoje nebo odmítnout tak, aby '
            'tě druhý slyšel. Na konci si to zkusíš na vlastní situaci.',
        estimatedTime: '15-20',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week6Day2Communication,
      ),
      // The source gives this day no title (it starts at a bare "3."); the
      // author named it afterwards (2026-09-18). "Je VýZVa" is the acronym, so
      // the capitalisation is hers and deliberate.
      const _DayContentData(
        title: 'Dovednost Je VýZVa',
        description:
            'Jak zůstat laskavý/á, pozorný/á a chápavý/á i ve chvíli, kdy jsi '
            'rozrušený/á. Na konci si vybereš všímavé cvičení.',
        estimatedTime: '10-15',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week6Day3JeVyzva,
      ),
      const _DayContentData(
        title: 'Pauza',
        description:
            'Dnes průvodce vynecháme. Máš za sebou skvělý pokrok a zasloužíš si '
            'chvilku odpočinku.',
        estimatedTime: '2',
        activityType: _DayActivity.rest,
        routeType: _DayRouteType.pause,
      ),
      const _DayContentData(
        title: 'Sebeúcta',
        description:
            'neZOUFej — jak chránit své hranice bez zbytečných omluv. Zkusíš to '
            'na situaci, kdy na tebe někdo tlačí nebo tě kritizuje.',
        estimatedTime: '15-20',
        activityType: _DayActivity.educationExercise,
        routeType: _DayRouteType.week6Day5SelfEsteem,
      ),
      const _DayContentData(
        title: 'Pauza',
        description:
            'Dnes si dopřej volno. Zasloužíš si vypnout a nechat všechno, co se '
            'Ti povedlo, trochu doznít.',
        estimatedTime: '2',
        activityType: _DayActivity.rest,
        routeType: _DayRouteType.pause,
      ),
      const _DayContentData(
        title: 'Shrnutí týdne',
        description:
            'Uzavíráme šestý týden. Zamyslíš se nad tím, co ti nejvíc dalo, co '
            'se ti podařilo použít a kde se dovednost nabídne dál.',
        estimatedTime: '5-10',
        activityType: _DayActivity.reflection,
        routeType: _DayRouteType.week6Day7Summary,
      ),
    ],
    // Week 7 is the only week with no rest day - every one of its seven days
    // has content, and the last one ends the whole programme.
    7: [
      const _DayContentData(
        title: 'Ocenění',
        description:
            'Napíšeš si, na co jsi pyšný/á, a vrátíš se ke SMART cílům, které '
            'sis dal/a v prvním týdnu.',
        estimatedTime: '15-20',
        activityType: _DayActivity.reflection,
        routeType: _DayRouteType.week7Day1Appreciation,
      ),
      const _DayContentData(
        title: 'Všímavost',
        description:
            'Vybereš si všímavé cvičení, které ti během průvodce nejvíc sedlo, '
            'a zopakuješ si ho.',
        estimatedTime: '10',
        activityType: _DayActivity.exercise,
        routeType: _DayRouteType.week7Day2Mindfulness,
      ),
      const _DayContentData(
        title: 'Emoční regulace',
        description:
            'Ohlédnutí za prací s emocemi — a výběr toho, co si chceš '
            'procvičit znovu.',
        estimatedTime: '10',
        activityType: _DayActivity.summaryExercise,
        routeType: _DayRouteType.week7Day3Emotions,
      ),
      const _DayContentData(
        title: 'Snášení tísně',
        description:
            'STOP, TIPS a UZNÁVÁM — připomeneš si, co ti v krizi fungovalo '
            'nejlépe.',
        estimatedTime: '10',
        activityType: _DayActivity.summaryExercise,
        routeType: _DayRouteType.week7Day4Distress,
      ),
      const _DayContentData(
        title: 'Impulzivita',
        description:
            'Řetězová analýza a STOP — co ti pomohlo zastavit se dřív, než '
            'zareagoval impulz.',
        estimatedTime: '10',
        activityType: _DayActivity.summaryExercise,
        routeType: _DayRouteType.week7Day5Impulsivity,
      ),
      const _DayContentData(
        title: 'Mezilidské vztahy a sebeúcta',
        description: 'PSANÍČKo, Je VýZVa a neZOUFej — poslední ohlédnutí před závěrem.',
        estimatedTime: '10',
        activityType: _DayActivity.summaryExercise,
        routeType: _DayRouteType.week7Day6Relationships,
      ),
      const _DayContentData(
        title: 'Shrnutí a ohlédnutí',
        description:
            'Poslední den průvodce. Vybereš si tři dovednosti, které si '
            'odnášíš do života, a uzavřeš celou cestu.',
        estimatedTime: '15-20',
        activityType: _DayActivity.reflection,
        routeType: _DayRouteType.week7Day7Conclusion,
      ),
    ],
  };

  @override
  void initState() {
    super.initState();
    _loadDaysProgress();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadDaysProgress() async {
    try {
      // Written on every open, not only when missing: this also corrects a
      // phone still carrying the pilot's cohort dates. Progress is preserved.
      await _bpdDaysDao.initializeDaysForWeek(
        widget.weekNumber,
        programmeStart: await _userSettingsDao.getBpdProgrammeStart(),
      );

      final newDaysProgress = await _bpdDaysDao.getWeekDaysProgress(widget.weekNumber);
      if (mounted) {
        setState(() {
          _daysProgress = newDaysProgress;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading days progress: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getDayTitle(int dayNumber) {
    final content = _weekDaysContent[widget.weekNumber];
    if (content != null && dayNumber > 0 && dayNumber <= content.length) {
      return content[dayNumber - 1].title;
    }
    return context.l10n.dbt_day(dayNumber);
  }

  /// The lesson exists, the calendar has not reached it. Says when, because
  /// "zamčeno" on its own reads as a punishment and this is just a date.
  Future<void> _showNotYetOpenDialog(BpdDayProgress dayProgress) async {
    final content = _getDayContent(dayProgress.dayNumber);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(context.l10n.dbt_day_locked_title),
        content: Text(
          // gen-l10n orders placeholders alphabetically, not by where they
          // appear in the sentence, so `date` comes first.
          context.l10n.dbt_day_locked_description(
            formatBpdUnlockDate(context, dayProgress.unlockDate),
            content == null ? context.l10n.dbt_day_locked_this : '„${content.title}"',
          ),
          style: const TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: isDarkMode ? TextButton.styleFrom(foregroundColor: Colors.white) : null,
            child: Text(context.l10n.dbt_understood),
          ),
        ],
      ),
    );
  }

  /// The lesson is open by the calendar, but an earlier one is unfinished. Offers
  /// the way there rather than only refusing — catching up is the point of the
  /// rule, and making someone hunt for the day is the friction that stops them.
  Future<void> _showOutOfOrderDialog(int week, int day) async {
    final title = _weekDaysContent[week]?.elementAtOrNull(day - 1)?.title;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final shouldGo = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(context.l10n.dbt_day_out_of_order_title),
        content: Text(
          context.l10n.dbt_day_out_of_order_description(
            '${context.l10n.dbt_day_of_week(day, week)}'
            '${title == null ? '' : ', „$title"'}',
          ),
          style: const TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            style: isDarkMode ? TextButton.styleFrom(foregroundColor: Colors.white) : null,
            child: Text(context.l10n.dbt_close),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: isDarkMode ? FilledButton.styleFrom(foregroundColor: Colors.white) : null,
            child: Text(context.l10n.dbt_go_to_it),
          ),
        ],
      ),
    );

    if (shouldGo != true || !mounted) return;

    if (week == widget.weekNumber) {
      for (final progress in _daysProgress) {
        if (progress.dayNumber == day) {
          await _handleDayTap(progress);
          return;
        }
      }
      return;
    }
    await context.push(BpdWeekDetailScreenRoute(weekNumber: week).location);
    if (mounted) await _loadDaysProgress();
  }

  _DayContentData? _getDayContent(int dayNumber) {
    final content = _weekDaysContent[widget.weekNumber];
    if (content != null && dayNumber > 0 && dayNumber <= content.length) {
      return content[dayNumber - 1];
    }
    return null;
  }

  /// Two gates, and they say different things: the calendar gate is "not yet",
  /// the sequence gate is "not this one first". Saying "zamčeno" for the second
  /// would be a lie — the day is open, and they can fix it now.
  Future<void> _handleDayTap(BpdDayProgress dayProgress) async {
    if (!dayProgress.isUnlocked() && !dayProgress.isCompleted) {
      await _showNotYetOpenDialog(dayProgress);
      return;
    }

    if (!dayProgress.isCompleted) {
      final blocking = await _bpdDaysDao.firstUnfinishedDayBefore(
        widget.weekNumber,
        dayProgress.dayNumber,
      );
      if (!mounted) return;
      if (blocking != null) {
        await _showOutOfOrderDialog(blocking.$1, blocking.$2);
        return;
      }
    }

    if (!mounted) return;

    final dayContent = _getDayContent(dayProgress.dayNumber);
    if (dayContent == null) return;

    unawaited(
      showDayPreviewSheet(
        context: context,
        data: DayPreviewData(
          dayNumber: dayProgress.dayNumber,
          weekNumber: widget.weekNumber,
          title: dayContent.title,
          description: dayContent.description,
          estimatedTime: context.l10n.dbt_minutes(dayContent.estimatedTime),
          activityType: dayContent.activityType.label(context),
          isCompleted: dayProgress.isCompleted,
        ),
        onStart: () {
          // Every lesson is opened from here, whichever screen the switch
          // below picks — so this is the one place that can record a day as
          // reached. Fire and forget: telemetry never delays the lesson.
          unawaited(_bpdDaysDao.markDayStarted(widget.weekNumber, dayProgress.dayNumber));
          switch (dayContent.routeType) {
            case _DayRouteType.onboarding:
              const Day1OnboardingScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week1Day2Spoko:
              const Week1Day2SpokoScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week1Day3Potrava:
              const Week1Day3PotravaScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week1Day4Latky:
              const Week1Day4LatkyScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week1Day5Kondice:
              const Week1Day5KondiceScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week1Day6Onemocneni:
              const Week1Day6OnemocneniScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week1Day7Reflexe:
              const Week1Day7ReflexeScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week2Day1MindfulnessIntro:
              const Week2Day1MindfulnessIntroScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week2Day2WhatSkills:
              const Week2Day2WhatSkillsScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week2Day3HowSkills:
              const Week2Day3HowSkillsScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week2Day4Breathing:
              const Week2Day4BreathingScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week2Day6Techniques:
              const Week2Day6TechniquesScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week2Day7Summary:
              const Week2Day7SummaryScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week3Day1Emotions:
              const Week3Day1EmotionsScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week3Day2Describe:
              const Week3Day2DescribeScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week3Day3CheckFacts:
              const Week3Day3CheckFactsScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week3Day4OppositeAction:
              const Week3Day4OppositeActionScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week3Day5SpokoRecall:
              const Week3Day5SpokoRecallScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week3Day7Summary:
              const Week3Day7SummaryScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week4Day1Stress:
              const Week4Day1StressScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week4Day2CrisisSkills:
              const Week4Day2CrisisSkillsScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week4Day4Mindfulness:
              const Week4Day4MindfulnessScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week4Day5Uznavam:
              const Week4Day5UznavamScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week4Day7Summary:
              const Week4Day7SummaryScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week5Day1Impulsivity:
              const Week5Day1ImpulsivityScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week5Day2LifeThreatening:
              const Week5Day2LifeThreateningScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week5Day4Prevention:
              const Week5Day4PreventionScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week5Day5Mindfulness:
              const Week5Day5MindfulnessScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week5Day7Summary:
              const Week5Day7SummaryScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week6Day1Relationships:
              const Week6Day1RelationshipsScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week6Day2Communication:
              const Week6Day2CommunicationScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week6Day3JeVyzva:
              const Week6Day3JeVyzvaScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week6Day5SelfEsteem:
              const Week6Day5SelfEsteemScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week6Day7Summary:
              const Week6Day7SummaryScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week7Day1Appreciation:
              const Week7Day1AppreciationScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week7Day2Mindfulness:
              const Week7Day2MindfulnessScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week7Day3Emotions:
              const Week7Day3EmotionsScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week7Day4Distress:
              const Week7Day4DistressScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week7Day5Impulsivity:
              const Week7Day5ImpulsivityScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week7Day6Relationships:
              const Week7Day6RelationshipsScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.week7Day7Conclusion:
              const Week7Day7ConclusionScreenRoute().push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.pause:
              DayPauseScreenRoute(
                weekNumber: widget.weekNumber,
                dayNumber: dayProgress.dayNumber,
              ).push(context).then((_) {
                _loadDaysProgress();
              });
            case _DayRouteType.regular:
              // TODO: Navigate to regular day content screen
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.dbt_opening_day(dayProgress.dayNumber))),
              );
          }
        },
      ),
    );
  }

  String _formatCountdown(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: isDarkMode
          ? NepanikarColors.containerColor(primaryColor)
          : const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: primaryColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white, size: 28),
                      onPressed: () => context.pop(),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      context.l10n.dbt_programme,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    // Way into the programme's records — the rescue package
                    // among them. The icon used to be a meditating figure
                    // labelled like the screen it sits on, which told nobody
                    // where their saved exercises had gone.
                    IconButton(
                      icon: const Icon(Icons.inventory_2_outlined, color: Colors.white, size: 24),
                      tooltip: context.l10n.my_records,
                      onPressed: () => const DbtRecordsRoute().push<void>(context),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(left: 4, right: 8),
                      child: BpdHelpButton(onDarkBackground: true, size: 36),
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _daysProgress.length,
                      itemBuilder: (context, index) {
                        final dayProgress = _daysProgress[index];
                        return _buildDayCard(
                          dayProgress: dayProgress,
                          nextDayProgress: index + 1 < _daysProgress.length
                              ? _daysProgress[index + 1]
                              : null,
                          primaryColor: primaryColor,
                          isDarkMode: isDarkMode,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayCard({
    required BpdDayProgress dayProgress,
    required BpdDayProgress? nextDayProgress,
    required Color primaryColor,
    required bool isDarkMode,
  }) {
    final isCompleted = dayProgress.isCompleted;
    final isActive = dayProgress.isActive();
    final isLocked = !dayProgress.isUnlocked();
    // Time left until the *following* day opens — null once it is unlocked, so
    // the banner disappears instead of promising an unlock that already
    // happened. The 1s ticker in [initState] keeps it counting down.
    final nextUnlockIn = nextDayProgress?.getRemainingTime();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _handleDayTap(dayProgress),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: isCompleted
                ? (isDarkMode
                      ? Colors.white.withValues(alpha: 0.07)
                      : primaryColor.withValues(alpha: 0.1))
                : (isActive
                      ? (isDarkMode ? Colors.white.withValues(alpha: 0.12) : Colors.white)
                      : (isDarkMode ? Colors.white.withValues(alpha: 0.05) : Colors.white)),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive
                  ? primaryColor
                  : (isCompleted
                        ? primaryColor.withValues(alpha: 0.3)
                        : (isDarkMode
                              ? Colors.white.withValues(alpha: 0.1)
                              : Colors.grey.shade300)),
              width: isActive ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.dbt_day(dayProgress.dayNumber),
                            style: TextStyle(
                              fontSize: 12,
                              color: isLocked
                                  ? (isDarkMode ? Colors.white38 : Colors.grey.shade400)
                                  : (isDarkMode ? Colors.white70 : Colors.grey.shade600),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getDayTitle(dayProgress.dayNumber),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isLocked
                                  ? (isDarkMode ? Colors.white38 : Colors.grey.shade400)
                                  : (isDarkMode ? Colors.white : primaryColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isCompleted
                            ? primaryColor.withValues(alpha: 0.15)
                            : (isActive
                                  ? primaryColor
                                  : (isDarkMode
                                        ? Colors.white.withValues(alpha: 0.1)
                                        : Colors.grey.shade200)),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isCompleted ? Icons.check : (isActive ? Icons.play_arrow : Icons.lock),
                        color: isCompleted
                            ? (isDarkMode ? Colors.white : primaryColor)
                            : (isActive
                                  ? Colors.white
                                  : (isDarkMode ? Colors.white38 : Colors.grey.shade400)),
                        size: isActive ? 24 : 20,
                      ),
                    ),
                  ],
                ),
              ),
              if (isActive && nextUnlockIn != null && !nextUnlockIn.isNegative)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.05),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.access_time, size: 16, color: primaryColor),
                      const SizedBox(width: 8),
                      Text(
                        context.l10n.dbt_next_lesson_in(_formatCountdown(nextUnlockIn)),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),
                    ],
                  ),
                )
              else if (isLocked)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.white.withValues(alpha: 0.03) : Colors.grey.shade100,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 14,
                        color: isDarkMode ? Colors.white38 : Colors.grey.shade500,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        context.l10n.dbt_week_unlocks_on(
                          formatBpdUnlockDate(context, dayProgress.unlockDate),
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDarkMode ? Colors.white38 : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What a day asks of the reader, shown as a chip in the day list. An enum
/// because the nine categories repeat across all 49 days and are the app's
/// words, not the author's copy.
enum _DayActivity {
  education,
  exercise,
  educationExercise,
  educationTechnique,
  summaryExercise,
  reflection,
  rest,
  intro,
  reminder;

  String label(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      _DayActivity.education => l10n.dbt_activity_education,
      _DayActivity.exercise => l10n.dbt_activity_exercise,
      _DayActivity.educationExercise => l10n.dbt_activity_education_exercise,
      _DayActivity.educationTechnique => l10n.dbt_activity_education_technique,
      _DayActivity.summaryExercise => l10n.dbt_activity_summary_exercise,
      _DayActivity.reflection => l10n.dbt_activity_reflection,
      _DayActivity.rest => l10n.dbt_activity_rest,
      _DayActivity.intro => l10n.dbt_activity_intro,
      _DayActivity.reminder => l10n.dbt_activity_reminder,
    };
  }
}

class _DayContentData {
  const _DayContentData({
    required this.title,
    required this.description,
    required this.estimatedTime,
    required this.activityType,
    this.routeType = _DayRouteType.regular,
  });

  final String title;
  final String description;
  final String estimatedTime;
  final _DayActivity activityType;
  final _DayRouteType routeType;
}
