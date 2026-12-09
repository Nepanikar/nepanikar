import 'dart:io' show Platform;

import 'package:flutter/widgets.dart';
import 'package:health/health.dart';
import 'package:intl/intl.dart';
import 'package:nepanikar/app/l10n/ext.dart';

enum HealthServiceAccess {
  granted,
  denied,
  sdkUnavailableProviderUpdateRequired,
  sdkUnavailable,
  unknown,
}

class HealthService {
  final Health _health = Health();
  bool _isConfigured = false;

  static const List<HealthDataType> types = [
    // HealthDataType.BASAL_ENERGY_BURNED,
    HealthDataType.BLOOD_GLUCOSE,
    HealthDataType.BLOOD_PRESSURE_DIASTOLIC,
    HealthDataType.BLOOD_PRESSURE_SYSTOLIC,
    HealthDataType.BODY_FAT_PERCENTAGE,
    HealthDataType.BODY_TEMPERATURE,
    HealthDataType.HEART_RATE,
    HealthDataType.HEART_RATE_VARIABILITY_RMSSD,
    // HealthDataType.HEART_RATE_VARIABILITY_SDNN,
    HealthDataType.BODY_WATER_MASS,
    HealthDataType.HEIGHT,
    HealthDataType.RESTING_HEART_RATE,
    HealthDataType.RESPIRATORY_RATE,
    HealthDataType.WEIGHT,
    HealthDataType.SLEEP_ASLEEP,
    HealthDataType.SLEEP_AWAKE,
    HealthDataType.SLEEP_AWAKE_IN_BED,
    HealthDataType.SLEEP_DEEP,
    // HealthDataType.SLEEP_IN_BED,
    HealthDataType.SLEEP_LIGHT,
    HealthDataType.SLEEP_OUT_OF_BED,
    HealthDataType.SLEEP_REM,
    HealthDataType.SLEEP_UNKNOWN,
    HealthDataType.SLEEP_SESSION,
    HealthDataType.WATER,
    HealthDataType.LEAN_BODY_MASS,
    HealthDataType.MENSTRUATION_FLOW,
    HealthDataType.NUTRITION,
    HealthDataType.BLOOD_OXYGEN,
    HealthDataType.SKIN_TEMPERATURE,
    HealthDataType.BODY_MASS_INDEX,
    // activity
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.DISTANCE_DELTA,
    HealthDataType.STEPS,
  ];

  static const List<HealthDataType> cumulativeTypes = [
    HealthDataType.STEPS,
    HealthDataType.DISTANCE_DELTA,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    // HealthDataType.BASAL_ENERGY_BURNED,
    HealthDataType.WATER,
  ];

  static const List<HealthDataType> keyTypes = [
    HealthDataType.SLEEP_SESSION,
    HealthDataType.STEPS,
    HealthDataType.RESTING_HEART_RATE,
    HealthDataType.HEART_RATE_VARIABILITY_RMSSD,
  ];

  /// If a key type has no data, try this one instead.
  static const Map<HealthDataType, HealthDataType> keyTypeFallbacks = {
    HealthDataType.RESTING_HEART_RATE: HealthDataType.HEART_RATE,
  };

  Health get health => _health;

  Future<void> _ensureConfigured() async {
    if (_isConfigured) {
      return;
    }

    if (Platform.isAndroid) {
      await _health.configure();
      _isConfigured = true;
    } else {
      throw StateError('HealthService is only supported on Android platforms.');
    }
  }

  Future<HealthDataPoint?> getLatestHealthData(
    HealthDataType type, {
    DateTime? endDate,
    Duration maxLookback = const Duration(days: 30),
  }) async {
    await _ensureConfigured();
    final now = DateTime.now();
    final date = endDate ?? now;
    final startDates = [
      date.subtract(const Duration(days: 1)),
      date.subtract(const Duration(days: 7)),
      date.subtract(const Duration(days: 30)),
      date.subtract(const Duration(days: 90)),
      date.subtract(const Duration(days: 365)),
    ];

    List<HealthDataPoint> data = [];
    do {
      final startDate = startDates.removeAt(0);
      if (date.difference(startDate) > maxLookback) {
        break;
      }
      data = await _health.getHealthDataFromTypes(
        types: [type],
        startTime: startDate,
        endTime: date,
      );
    } while (startDates.isNotEmpty && data.isEmpty);
    return data.lastOrNull;
  }

  Future<HealthDataPoint?> getLatestKeyData(HealthDataType type) async {
    final point = await getHealthDataOfDay(type, DateTime.now());
    final fallback = keyTypeFallbacks[type];
    if (point != null || fallback == null) return point;
    return await getHealthDataOfDay(fallback, DateTime.now());
  }

  Future<HealthDataPoint?> getHealthDataOfDay(HealthDataType type, DateTime day) async {
    await _ensureConfigured();
    final endDate = DateTime(day.year, day.month, day.day + 1);
    final startDate = DateTime(day.year, day.month, day.day);

    if (cumulativeTypes.contains(type)) {
      final List<HealthDataPoint> data = await _health.getHealthIntervalDataFromTypes(
        startDate: startDate,
        endDate: endDate,
        types: [type],
        interval: endDate.difference(startDate).inSeconds,
      );

      return data.firstOrNull;
    } else {
      final List<HealthDataPoint> data = await _health.getHealthDataFromTypes(
        types: [type],
        startTime: startDate,
        endTime: endDate,
      );
      if (data.isEmpty) {
        return await getLatestHealthData(type, endDate: endDate);
      }
      return data.lastOrNull;
    }
  }

  Future<List<HealthDataPoint>> getHealthDataSeriesOfDay(HealthDataType type, DateTime day) async {
    await _ensureConfigured();
    final endDate = DateTime(day.year, day.month, day.day + 1);
    final startDate = DateTime(day.year, day.month, day.day);

    if (cumulativeTypes.contains(type)) {
      return await _health.getHealthIntervalDataFromTypes(
        startDate: startDate,
        endDate: endDate,
        types: [type],
        interval: const Duration(hours: 1).inSeconds,
      );
    } else {
      final data = await _health.getHealthDataFromTypes(
        types: [type],
        startTime: startDate,
        endTime: endDate,
      );
      return _health.removeDuplicates(data);
    }
  }

  Future<HealthServiceAccess?> checkAccess({bool requestIfMissing = false}) async {
    await _ensureConfigured();
    final HealthConnectSdkStatus? healthConnectSdkStatus = await _health
        .getHealthConnectSdkStatus();

    if (healthConnectSdkStatus == null) {
      return HealthServiceAccess.unknown;
    } else if (healthConnectSdkStatus == HealthConnectSdkStatus.sdkUnavailable) {
      return HealthServiceAccess.sdkUnavailable;
    } else if (healthConnectSdkStatus ==
        HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired) {
      return HealthServiceAccess.sdkUnavailableProviderUpdateRequired;
    }

    final permissions = await Future.wait(types.map((type) => _health.hasPermissions([type])));
    bool granted = permissions.any((hasPermission) => hasPermission == true);
    if (!granted && requestIfMissing) {
      granted = await _health.requestAuthorization(types);
    }
    if (!granted) {
      return HealthServiceAccess.denied;
    }

    if (!await _health.isHealthDataHistoryAvailable() ||
        await _health.isHealthDataHistoryAuthorized()) {
      return HealthServiceAccess.granted;
    }
    if (requestIfMissing) {
      await _health.requestHealthDataHistoryAuthorization();
    }
    return HealthServiceAccess.granted;
  }

  static String formatValue(BuildContext context, HealthDataPoint point) => switch (point.value) {
    NumericHealthValue(:final numericValue) =>
      '${numericValue.toStringAsFixed(numericValue % 1 == 0 ? 0 : 1)} ${point.unitString}',
    NutritionHealthValue(:final calories, :final name) =>
      '${name ?? context.l10n.health_meal}: ${calories ?? '?'} kcal',
    MenstruationFlowHealthValue(:final flow) => flow?.name ?? context.l10n.health_unknown,
    SkinTemperatureHealthValue(:final temperatureDelta) => context.l10n.health_vs_baseline(
      '${temperatureDelta >= 0 ? '+' : ''}$temperatureDelta',
    ),
    final other => other.toString(),
  };

  static String formatDate(BuildContext context, DateTime date) {
    final locale = Localizations.localeOf(context).languageCode;
    return DateFormat.yMd(locale).add_Hm().format(date);
  }
}
