import 'package:go_router/go_router.dart';
import 'package:health/health.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nepanikar/app/l10n/ext.dart';
import 'package:nepanikar/services/health/health_service.dart';
import 'package:nepanikar/utils/registry.dart';
import 'package:nepanikar/widgets/health/health_card.dart';
import 'package:nepanikar/widgets/health/health_section.dart';
import 'package:nepanikar/widgets/nepanikar_button.dart';
import 'package:nepanikar/widgets/nepanikar_screen_wrapper.dart';

part 'health_data_screen.g.dart';

@TypedGoRoute<HealthDataRoute>(path: '/health-data')
class HealthDataRoute extends GoRouteData with $HealthDataRoute {
  const HealthDataRoute();

  @override
  Widget build(BuildContext context, _) => const HealthDataScreen();
}

class HealthDataScreen extends StatefulWidget {
  const HealthDataScreen({super.key});

  @override
  State<HealthDataScreen> createState() => _HealthDataScreenState();
}

List<HealthDataType> _healthDataTypes = [
  HealthDataType.HEIGHT,
  HealthDataType.WEIGHT,
  HealthDataType.BODY_MASS_INDEX,
  HealthDataType.BODY_FAT_PERCENTAGE,
  HealthDataType.LEAN_BODY_MASS,
  HealthDataType.BODY_WATER_MASS,

  // these should be calculated as an average over a week or month, not a single value
  HealthDataType.RESTING_HEART_RATE,
  HealthDataType.HEART_RATE_VARIABILITY_RMSSD,
  HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
  HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
];

class _HealthDataScreenState extends State<HealthDataScreen> {
  HealthService get _healthService => registry.get<HealthService>();

  late final AppLifecycleListener _appLifecycleListener;
  HealthServiceAccess? _accessStatus;
  final Map<HealthDataType, Future<HealthDataPoint?>> _healthData = {};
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
    for (final type in _healthDataTypes) {
      _healthData[type] = _healthService.getLatestHealthData(type);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NepanikarScreenWrapper(
      appBarTitle: 'Health Data',
      children: switch (_accessStatus) {
        null => [Text(context.l10n.health_checking)],
        HealthServiceAccess.granted => [
          HealthCard(
            content: HealthSection(
              title: 'Stable Health Data',
              rows: _healthData.entries.map((e) => (e.key, e.value)),
            ),
          ),
        ],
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
}
