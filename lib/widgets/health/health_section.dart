import 'package:flutter/material.dart';
import 'package:health/health.dart';
import 'package:nepanikar/app/l10n/ext.dart';
import 'package:nepanikar/app/theme/fonts.dart';
import 'package:nepanikar/services/health/health_service.dart';
import 'package:nepanikar/widgets/health/health_chart.dart';

typedef HealthSectionRowData = (HealthDataType type, Future<HealthDataPoint?> futureValue);
typedef HealthSectionChartData = (
  HealthDataType type,
  Future<List<HealthDataPoint>> dataPoints,
  Color color,
);

class _HealthSectionRow extends StatelessWidget {
  const _HealthSectionRow({required this.data});

  final HealthSectionRowData data;

  @override
  Widget build(BuildContext context) {
    final (type, futureValue) = data;
    return FutureBuilder<HealthDataPoint?>(
      future: futureValue,
      builder: (context, snapshot) {
        String description;
        String? date;
        if (snapshot.connectionState != ConnectionState.done) {
          description = context.l10n.health_loading;
        } else if (snapshot.hasError) {
          description = context.l10n.health_error(snapshot.error.toString());
        } else if (snapshot.data == null) {
          description = context.l10n.health_no_data;
        } else {
          final point = snapshot.data!;
          date = HealthService.formatDate(context, point.dateTo);
          description = HealthService.formatValue(context, point);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(type.name, style: NepanikarFonts.bodySmallMedium)),
                const SizedBox(width: 12),
                Expanded(child: Text(description, style: NepanikarFonts.bodyHeavy)),
              ],
            ),
            if (date != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(date)),
          ],
        );
      },
    );
  }
}

class HealthSection extends StatelessWidget {
  const HealthSection({required this.title, required this.rows, this.chartData});

  final String title;
  final Iterable<HealthSectionRowData> rows;
  final HealthSectionChartData? chartData;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: NepanikarFonts.title3),
        const SizedBox(height: 12),
        for (final (index, row) in rows.indexed) ...[
          if (index > 0) const Divider(height: 24),
          _HealthSectionRow(data: row),
        ],
        if (chartData != null)
          FutureBuilder<List<HealthDataPoint>>(
            future: chartData!.$2,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return Center(child: Text(context.l10n.health_loading));
              } else if (snapshot.hasError) {
                return Center(child: Text(context.l10n.health_error(snapshot.error.toString())));
              } else if (snapshot.data == null || snapshot.data!.isEmpty) {
                return Center(child: Text(context.l10n.health_no_data));
              } else {
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: HealthChart(
                    type: chartData!.$1,
                    dataPoints: snapshot.data!,
                    color: chartData!.$3,
                  ),
                );
              }
            },
          ),
      ],
    );
  }
}
