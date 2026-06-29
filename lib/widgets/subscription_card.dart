import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import '../models/subscription.dart';

class SubscriptionCard extends StatelessWidget {
  final Subscription subscription;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  const SubscriptionCard({
    super.key,
    required this.subscription,
    required this.onTap,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final renewalColor = subscription.isOverdue
        ? Colors.red
        : subscription.isRenewalSoon
            ? Colors.orange
            : Colors.grey[600];

    return Slidable(
      key: ValueKey(subscription.id),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onToggle(),
            backgroundColor: subscription.isActive
                ? Colors.orange
                : Colors.green,
            foregroundColor: Colors.white,
            icon: subscription.isActive ? Icons.pause : Icons.play_arrow,
            label: subscription.isActive ? 'Pause' : 'Resume',
          ),
        ],
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: _categoryColor(subscription.category).withOpacity(0.15),
                  child: Icon(
                    _categoryIcon(subscription.category),
                    color: _categoryColor(subscription.category),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subscription.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              decoration: subscription.isActive
                                  ? null
                                  : TextDecoration.lineThrough,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${subscription.cycleLabel} • ${subscription.formattedAmount}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: renewalColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _renewalText(subscription),
                            style: theme.textTheme.bodySmall?.copyWith(
                                  color: renewalColor,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${subscription.monthlyCost.toStringAsFixed(0)}/mo',
                      style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    if (subscription.isAutoDetected)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Auto',
                          style: TextStyle(
                            fontSize: 10,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _renewalText(Subscription subscription) {
    final now = DateTime.now();
    final diff = subscription.nextRenewalDate.difference(now).inDays;

    if (subscription.isOverdue) {
      return 'Overdue';
    } else if (diff == 0) {
      return 'Renews today';
    } else if (diff == 1) {
      return 'Renews tomorrow';
    } else if (diff <= 7) {
      return 'Renews in $diff days';
    }
    return 'Renews ${DateFormat('MMM d').format(subscription.nextRenewalDate)}';
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'Entertainment':
        return Colors.purple;
      case 'Utilities':
        return Colors.blue;
      case 'Software':
        return Colors.indigo;
      case 'Health & Fitness':
        return Colors.green;
      case 'Food & Dining':
        return Colors.orange;
      case 'Transportation':
        return Colors.red;
      case 'Insurance':
        return Colors.teal;
      case 'Shopping':
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Entertainment':
        return Icons.movie;
      case 'Utilities':
        return Icons.bolt;
      case 'Software':
        return Icons.computer;
      case 'Health & Fitness':
        return Icons.fitness_center;
      case 'Food & Dining':
        return Icons.restaurant;
      case 'Transportation':
        return Icons.directions_car;
      case 'Insurance':
        return Icons.shield;
      case 'Shopping':
        return Icons.shopping_bag;
      default:
        return Icons.subscriptions;
    }
  }
}
