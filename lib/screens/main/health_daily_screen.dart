import 'package:go_router/go_router.dart';
import 'package:health/health.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepanikar/app/l10n/app_localizations.dart';
import 'package:nepanikar/app/l10n/ext.dart';
import 'package:nepanikar/services/health/health_service.dart';
import 'package:nepanikar/utils/registry.dart';
import 'package:nepanikar/widgets/health/health_card.dart';
import 'package:nepanikar/widgets/health/health_section.dart';
import 'package:nepanikar/widgets/nepanikar_button.dart';
import 'package:nepanikar/widgets/nepanikar_date_picker.dart';
import 'package:nepanikar/widgets/nepanikar_screen_wrapper.dart';

part 'health_daily_screen.g.dart';

@TypedGoRoute<HealthDailyRoute>(path: '/health-daily')
class HealthDailyRoute extends GoRouteData with $HealthDailyRoute {
  const HealthDailyRoute();

  @override
  Widget build(BuildContext context, _) => const HealthDailyScreen();
}

typedef _HealthGroup = ({
  String Function(AppLocalizations l10n) title,
  List<HealthDataType> types,
  HealthDataType? chartType,
  Color? chartColor,
});

final List<_HealthGroup> _healthGroups = [
  (
    title: (l10n) => l10n.health_group_sleep,
    types: [
      HealthDataType.SLEEP_SESSION,
      HealthDataType.SLEEP_ASLEEP,
      HealthDataType.SLEEP_DEEP,
      HealthDataType.SLEEP_LIGHT,
      HealthDataType.SLEEP_REM,
      HealthDataType.SLEEP_AWAKE,
      HealthDataType.SLEEP_AWAKE_IN_BED,
      HealthDataType.SLEEP_OUT_OF_BED,
      HealthDataType.SLEEP_UNKNOWN,
    ],
    chartType: null,
    chartColor: null,
  ),
  (
    title: (l10n) => l10n.health_group_activity,
    types: [
      HealthDataType.STEPS,
      HealthDataType.DISTANCE_DELTA,
      HealthDataType.ACTIVE_ENERGY_BURNED,
    ],
    chartType: HealthDataType.STEPS,
    chartColor: Colors.blue,
  ),
  (
    title: (l10n) => l10n.health_group_heart,
    types: [
      HealthDataType.RESTING_HEART_RATE,
      HealthDataType.HEART_RATE,
      HealthDataType.HEART_RATE_VARIABILITY_RMSSD,
      HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
      HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
      HealthDataType.BLOOD_OXYGEN,
      HealthDataType.RESPIRATORY_RATE,
    ],
    chartType: HealthDataType.HEART_RATE,
    chartColor: Colors.red,
  ),
  (
    title: (l10n) => l10n.health_group_body,
    types: [
      HealthDataType.WEIGHT,
      HealthDataType.HEIGHT,
      HealthDataType.BODY_MASS_INDEX,
      HealthDataType.BODY_FAT_PERCENTAGE,
      HealthDataType.LEAN_BODY_MASS,
      HealthDataType.BODY_WATER_MASS,
      HealthDataType.BODY_TEMPERATURE,
      HealthDataType.SKIN_TEMPERATURE,
    ],
    chartType: null,
    chartColor: null,
  ),
];

class HealthDailyScreen extends StatefulWidget {
  const HealthDailyScreen({super.key});

  @override
  State<HealthDailyScreen> createState() => _HealthDailyScreenState();
}

class _HealthDailyScreenState extends State<HealthDailyScreen> {
  HealthService get _healthService => registry.get<HealthService>();

  late final AppLifecycleListener _appLifecycleListener;
  HealthServiceAccess? _accessStatus;
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  final Map<HealthDataType, Future<HealthDataPoint?>> _healthData = {};
  final Map<HealthDataType, Future<List<HealthDataPoint>>> _healthChartData = {};
  bool _permissionsRequested = false;

  @override
  void initState() {
    super.initState();
    _appLifecycleListener = AppLifecycleListener(
      onResume: () {
        _load();
      },
    );
    _load();
  }

  @override
  void dispose() {
    _appLifecycleListener.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final requestPermissions = !_permissionsRequested;
    _permissionsRequested = true;

    final state = await _healthService.checkAccess(requestIfMissing: requestPermissions);
    if (!mounted) return;

    setState(() {
      _accessStatus = state;
      if (_accessStatus == HealthServiceAccess.granted) {
        _loadData();
      }
    });
  }

  Future<void> _loadData() async {
    for (final type in HealthService.types) {
      _healthData[type] = _healthService.getHealthDataOfDay(type, _selectedDate);
    }
    for (final group in _healthGroups) {
      if (group.chartType != null) {
        _healthChartData[group.chartType!] = _healthService.getHealthDataSeriesOfDay(
          group.chartType!,
          _selectedDate,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return NepanikarScreenWrapper(
      appBarTitle: context.l10n.health_daily_title,
      // Each row is its own child, so the wrapper spaces them like the My Records list.
      children: switch (_accessStatus) {
        null => [Text(context.l10n.health_checking)],
        HealthServiceAccess.granted => _buildGroupedRows(),
        HealthServiceAccess.denied => [Text(context.l10n.health_permissions_denied)],
        HealthServiceAccess.sdkUnavailableProviderUpdateRequired => [
          NepanikarButton.async(
            onTapAsync: () async {
              await _healthService.health.installHealthConnect();
              return await _load();
            },
            text: context.l10n.health_install_health_connect,
          ),
        ],
        HealthServiceAccess.sdkUnavailable => [Text(context.l10n.health_connect_unavailable)],
        HealthServiceAccess.unknown => [Text(context.l10n.health_connect_status_unknown)],
      },
    );
  }

  List<Widget> _buildGroupedRows() {
    // Only types that are actually loaded; anything not in a group goes to "Other".
    final grouped = _healthGroups.expand((group) => group.types).toSet();
    final groups = <_HealthGroup>[
      for (final group in _healthGroups)
        (
          title: group.title,
          types: group.types.where(HealthService.types.contains).toList(),
          chartType: group.chartType,
          chartColor: group.chartColor,
        ),
      (
        title: (l10n) => l10n.health_group_other,
        types: HealthService.types.where((type) => !grouped.contains(type)).toList(),
        chartType: null,
        chartColor: null,
      ),
    ];

    return [
      _buildDatePicker(),
      for (final group in groups)
        if (group.types.isNotEmpty) ...[
          // _GroupHeader(title: group.title(context.l10n)),
          // for (final type in group.types) _buildDataRow(type),
          HealthCard(
            content: HealthSection(
              title: group.title(context.l10n),
              rows: group.types.map((type) => (type, _healthData[type]!)),
              chartData: group.chartType != null
                  ? (group.chartType!, _healthChartData[group.chartType!]!, group.chartColor!)
                  : null,
            ),
          ),
        ],
    ];
  }

  Widget _buildDatePicker() {
    final today = DateUtils.dateOnly(DateTime.now());
    return NepanikarDatePicker(
      initialDate: _selectedDate,
      firstDate: DateTime(today.year - 1, today.month, today.day),
      lastDate: today,
      onPick: (newDate) {
        if (newDate != _selectedDate && mounted) {
          setState(() {
            _selectedDate = newDate;
            _loadData();
          });
        }
      },
    );
  }

  // Widget _buildDataRow(HealthDataType type) {
  //   return FutureBuilder<HealthDataPoint?>(
  //     future: _healthData[type],
  //     builder: (context, snapshot) {
  //       String description;
  //       if (snapshot.connectionState != ConnectionState.done) {
  //         description = context.l10n.health_loading;
  //       } else if (snapshot.hasError) {
  //         description = context.l10n.health_error(snapshot.error.toString());
  //       } else if (snapshot.data == null) {
  //         description = context.l10n.health_no_data;
  //       } else {
  //         final point = snapshot.data!;
  //         final date = HealthService.formatDate(context, point.dateTo);
  //         description = context.l10n.health_value_at(
  //           date,
  //           point.sourceName,
  //           HealthService.formatValue(context, point),
  //         );
  //         if (!DateUtils.isSameDay(point.dateTo, _selectedDate)) {
  //           description = context.l10n.health_value_from(date, description);
  //         }
  //       }
  //       return LongTile(
  //         text: type.name,
  //         description: description,
  //         image: null,
  //         onTap: null,
  //         trailing: const SizedBox.shrink(), // hides the default arrow: these rows aren't tappable
  //       );
  //     },
  //   );
  // }
}

// class _GroupHeader extends StatelessWidget {
//   const _GroupHeader({required this.title});

//   final String title;

//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//     // Same colouring as the home screen's section title.
//     final color = isDarkMode ? Colors.white : NepanikarColors.primary(context);

//     return Semantics(
//       header: true,
//       child: Padding(
//         padding: const EdgeInsets.only(top: 16),
//         child: Row(
//           children: [Text(title, style: NepanikarFonts.title3.copyWith(color: color))],
//         ),
//       ),
//     );
//   }
// }
