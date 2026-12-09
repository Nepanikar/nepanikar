import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:health/health.dart';
import 'package:nepanikar/services/health/health_service.dart';

class HealthChart extends StatelessWidget {
  const HealthChart({super.key, required this.type, required this.dataPoints, required this.color});
  final HealthDataType type;
  final List<HealthDataPoint> dataPoints;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final sorted = [...dataPoints]..sort((a, b) => a.dateFrom.compareTo(b.dateFrom));
    final List<({DateTime date, double? value})> unwrapped = sorted.map((point) {
      final value = point.value;
      return (
        date: point.dateFrom,
        value: (value is NumericHealthValue) ? value.numericValue.toDouble() : null,
      );
    }).toList();
    if (unwrapped.isEmpty || unwrapped.every((point) => point.value == null)) {
      return const Center(child: Text('No data available.'));
    }

    Widget chart;
    if (HealthService.cumulativeTypes.contains(type)) {
      // fill missing hours with 0 for cumulative types
      final List<double> perHour = List<double>.filled(24, 0.0);
      for (final point in unwrapped) {
        final hour = point.date.hour;
        perHour[hour] = point.value ?? 0.0;
      }
      chart = _buildBarChart(context, perHour, color);
    } else {
      // add null points in case the watches weren't worn for a while
      final List<({DateTime date, double? value})> padded = [unwrapped.first];
      for (int i = 1; i < unwrapped.length; i++) {
        final prev = padded.last;
        final current = unwrapped[i];
        final diff = current.date.difference(prev.date);
        if (diff > const Duration(hours: 1)) {
          padded.add((date: prev.date.add(const Duration(hours: 1)), value: null));
        }
        padded.add(current);
      }
      chart = _buildLineChart(context, padded, color);
    }
    return AspectRatio(aspectRatio: 1.7, child: chart);
  }

  Widget _buildLineChart(
    BuildContext context,
    List<({DateTime date, double? value})> dataPoints,
    Color lineColor,
  ) {
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: 24,
        lineBarsData: [
          LineChartBarData(
            spots: dataPoints.map((point) {
              final x = point.date.hour + point.date.minute / 60.0;
              final y = point.value;
              return y != null ? FlSpot(x, y) : FlSpot.nullSpot;
            }).toList(),
            color: lineColor,
            isCurved: true,
            dotData: const FlDotData(show: false),
            preventCurveOverShooting: true,
          ),
        ],
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 6,
              reservedSize: 24,
              getTitlesWidget: (value, meta) {
                final hour = value.toInt();
                if (hour < 0 || hour > 24) return const SizedBox.shrink();
                return SideTitleWidget(meta: meta, child: Text('$hour:00'));
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBarChart(BuildContext context, List<double> dataPoints, Color barColor) {
    return BarChart(
      BarChartData(
        barGroups: [
          for (final (i, p) in dataPoints.indexed)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: p,
                  width: 6,
                  color: barColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                ),
              ],
            ),
        ],
        gridData: const FlGridData(drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 6,
              reservedSize: 24,
              getTitlesWidget: (value, meta) {
                final hour = value.toInt();
                if (hour < 0 || hour % 6 != 0 || hour > 24) return const SizedBox.shrink();
                return SideTitleWidget(meta: meta, child: Text('$hour:00'));
              },
            ),
          ),
        ),
      ),
    );
  }
}
