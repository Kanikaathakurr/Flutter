import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

/// Renders a pie chart of expense distribution by category, plus a
/// wrapped legend underneath. Rebuilds automatically whenever [dataMap]
/// changes because the parent screen rebuilds it from Provider state.
class PieChartWidget extends StatelessWidget {
  /// Category name -> total amount spent in that category.
  final Map<String, double> dataMap;

  const PieChartWidget({super.key, required this.dataMap});

  /// Fixed color palette, one color per category, reused consistently
  /// between the chart slices and the legend.
  static const List<Color> _colorPalette = [
    Color(0xFF4CAF50), // green
    Color(0xFF2196F3), // blue
    Color(0xFFFF9800), // orange
    Color(0xFFF44336), // red
    Color(0xFF9C27B0), // purple
    Color(0xFF00BCD4), // cyan
    Color(0xFFFFC107), // amber
    Color(0xFF607D8B), // blue grey
  ];

  @override
  Widget build(BuildContext context) {
    final entries = dataMap.entries.where((e) => e.value > 0).toList();
    final total = entries.fold<double>(0, (sum, e) => sum + e.value);

    if (entries.isEmpty || total == 0) {
      return _emptyState(context);
    }

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 48,
              sections: List.generate(entries.length, (i) {
                final percentage = (entries[i].value / total) * 100;
                return PieChartSectionData(
                  value: entries[i].value,
                  color: _colorPalette[i % _colorPalette.length],
                  title: '${percentage.toStringAsFixed(0)}%',
                  radius: 58,
                  titleStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 14,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: List.generate(entries.length, (i) {
            return _LegendItem(
              color: _colorPalette[i % _colorPalette.length],
              label: entries[i].key,
            );
          }),
        ),
      ],
    );
  }

  Widget _emptyState(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Center(
        child: Text(
          'No expense data yet',
          style: TextStyle(color: Theme.of(context).hintColor),
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
