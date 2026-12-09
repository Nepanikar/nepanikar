import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:health/health.dart';
import 'package:nepanikar/app/l10n/ext.dart';
import 'package:nepanikar/app/theme/fonts.dart';
import 'package:nepanikar/screens/main/health_data_screen.dart';
import 'package:nepanikar/services/health/health_service.dart';
import 'package:nepanikar/utils/registry.dart';
import 'package:nepanikar/widgets/health/health_card.dart';

class HealthSummaryPanel extends StatefulWidget {
  const HealthSummaryPanel({super.key});

  @override
  State<HealthSummaryPanel> createState() => _HealthSummaryPanelState();
}

class _HealthSummaryPanelState extends State<HealthSummaryPanel> {
  late final AppLifecycleListener _appLifecycleListener;
  HealthService get _healthService => registry.get<HealthService>();
  HealthServiceAccess? _accessStatus;
  final Map<HealthDataType, Future<HealthDataPoint?>> _keyHealthData = {};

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
    final state = await _healthService.checkAccess();
    if (!mounted) return;
    setState(() {
      _accessStatus = state;
      if (_accessStatus == HealthServiceAccess.granted) {
        for (final type in HealthService.keyTypes) {
          _keyHealthData[type] = _healthService.getLatestKeyData(type);
        }
      }
    });
  }

  Future<void> _openDetail() async {
    await context.push(const HealthDataRoute().location);
    await _load(); // permissions may have been granted on that screen
  }

  // Widget _buildCard(Widget content) {
  //   return DecoratedBox(
  //     decoration: BoxDecoration(
  //       borderRadius: BorderRadius.circular(16),
  //       boxShadow: NepanikarColors.cardShadow(context),
  //     ),
  //     child: Material(
  //       color: longTileColorBasedOnDarkMode(context),
  //       borderRadius: BorderRadius.circular(16),
  //       clipBehavior: Clip.antiAlias,
  //       child: InkWell(
  //         onTap: _openDetail,
  //         child: Padding(
  //           padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
  //           child: content,
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildGrid(BuildContext context) {
    return switch (_accessStatus) {
      null => Text(context.l10n.health_checking),
      HealthServiceAccess.granted => Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildCell(HealthDataType.RESTING_HEART_RATE)),
              const SizedBox(width: 12),
              Expanded(child: _buildCell(HealthDataType.STEPS)),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildCell(HealthDataType.HEART_RATE_VARIABILITY_RMSSD)),
                const SizedBox(width: 12),
                Expanded(child: _buildCell(HealthDataType.SLEEP_SESSION)),
              ],
            ),
          ),
        ],
      ),
      _ => Text(context.l10n.health_connect_data),
    };
  }

  Widget _buildCell(HealthDataType type) {
    return FutureBuilder<HealthDataPoint?>(
      future: _keyHealthData[type],
      builder: (context, snapshot) {
        String description;
        if (snapshot.connectionState != ConnectionState.done) {
          description = '...';
        } else if (snapshot.hasError) {
          description = context.l10n.health_error(snapshot.error.toString());
        } else if (!snapshot.hasData || snapshot.data == null) {
          description = '-';
        } else {
          final dataPoint = snapshot.data!;
          description = HealthService.formatValue(context, dataPoint);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(type.name, style: NepanikarFonts.bodySmallMedium),
            Text(description, style: NepanikarFonts.bodyHeavy),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return HealthCard(content: _buildGrid(context), onTap: _openDetail);
  }
}
