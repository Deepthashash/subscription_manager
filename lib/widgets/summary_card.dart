import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SummaryCard extends StatelessWidget {
  final double totalMonthly;
  final double totalYearly;
  final int activeCount;
  final int upcomingCount;
  final double? budgetLimit;
  final double? budgetRemaining;
  final bool isOverBudget;
  final VoidCallback? onSetBudget;

  const SummaryCard({
    super.key,
    required this.totalMonthly,
    required this.totalYearly,
    required this.activeCount,
    required this.upcomingCount,
    this.budgetLimit,
    this.budgetRemaining,
    this.isOverBudget = false,
    this.onSetBudget,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = NumberFormat.simpleCurrency(name: 'USD');

    return Card(
      child: InkWell(
        onTap: onSetBudget,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                isOverBudget
                    ? Colors.red.withOpacity(0.15)
                    : theme.colorScheme.primary.withOpacity(0.15),
                isOverBudget
                    ? Colors.red.withOpacity(0.05)
                    : theme.colorScheme.primary.withOpacity(0.05),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Monthly spend',
                    style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[700],
                        ),
                  ),
                  Icon(
                    Icons.edit,
                    size: 18,
                    color: Colors.grey[600],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                currency.format(totalMonthly),
                style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isOverBudget ? Colors.red[700] : null,
                    ),
              ),
              if (budgetLimit != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (totalMonthly / budgetLimit!).clamp(0.0, 1.0),
                          minHeight: 8,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation(
                            isOverBudget ? Colors.red : theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${(totalMonthly / budgetLimit! * 100).clamp(0, 999).toStringAsFixed(0)}%',
                      style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isOverBudget ? Colors.red[700] : null,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  isOverBudget
                      ? 'Over budget by ${currency.format(totalMonthly - budgetLimit!)}'
                      : '${currency.format(budgetRemaining)} remaining',
                  style: theme.textTheme.bodySmall?.copyWith(
                        color: isOverBudget ? Colors.red[700] : Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  _SummaryItem(
                    label: 'Yearly',
                    value: currency.format(totalYearly),
                  ),
                  _SummaryItem(
                    label: 'Active',
                    value: activeCount.toString(),
                  ),
                  _SummaryItem(
                    label: 'Renewing soon',
                    value: upcomingCount.toString(),
                    valueColor: upcomingCount > 0 ? Colors.orange[700] : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryItem({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: valueColor,
                ),
          ),
        ],
      ),
    );
  }
}
