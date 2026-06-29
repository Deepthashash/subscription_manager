import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class CategoryChart extends StatelessWidget {
  final Map<String, double> categorySpend;

  const CategoryChart({super.key, required this.categorySpend});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = categorySpend.entries.toList();
    final total = entries.fold<double>(0, (sum, e) => sum + e.value);

    if (total == 0) {
      return const SizedBox.shrink();
    }

    final colors = [
      theme.colorScheme.primary,
      Colors.purple,
      Colors.orange,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
      Colors.red,
      Colors.green,
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Spending by Category',
              style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: entries.asMap().entries.map((entry) {
                    final index = entry.key;
                    final category = entry.value.key;
                    final value = entry.value.value;
                    final percentage = (value / total) * 100;

                    return PieChartSectionData(
                      color: colors[index % colors.length],
                      value: value,
                      title: '${percentage.toStringAsFixed(0)}%',
                      radius: 50,
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      badgeWidget: _categoryIcon(category),
                      badgePositionPercentageOffset: 1.2,
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: entries.asMap().entries.map((entry) {
                final index = entry.key;
                final category = entry.value.key;
                final value = entry.value.value;

                return _LegendItem(
                  color: colors[index % colors.length],
                  label: category,
                  value: value,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryIcon(String category) {
    IconData icon;
    switch (category) {
      case 'Entertainment':
        icon = Icons.movie;
        break;
      case 'Utilities':
        icon = Icons.bolt;
        break;
      case 'Software':
        icon = Icons.computer;
        break;
      case 'Health & Fitness':
        icon = Icons.fitness_center;
        break;
      case 'Food & Dining':
        icon = Icons.restaurant;
        break;
      case 'Transportation':
        icon = Icons.directions_car;
        break;
      default:
        icon = Icons.subscriptions;
    }
    return Icon(icon, size: 16, color: Colors.grey[700]);
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final double value;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: ₹${value.toStringAsFixed(0)}',
          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
        ),
      ],
    );
  }
}
