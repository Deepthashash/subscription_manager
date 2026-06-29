import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/subscription.dart';
import '../providers/app_provider.dart';
import 'add_subscription_screen.dart';

class SubscriptionDetailScreen extends StatelessWidget {
  final Subscription subscription;

  const SubscriptionDetailScreen({super.key, required this.subscription});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<AppProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddSubscriptionScreen(
                  editSubscription: subscription,
                ),
              ),
            ).then((_) => provider.loadData()),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _HeaderCard(subscription: subscription),
          const SizedBox(height: 16),
          _InfoCard(
            title: 'Billing Details',
            rows: [
              _InfoRow('Amount', subscription.formattedAmount),
              _InfoRow('Cycle', subscription.cycleLabel),
              _InfoRow('Started', _formatDate(subscription.startDate)),
              _InfoRow('Next renewal', _formatDate(subscription.nextRenewalDate)),
              _InfoRow('Monthly cost', '₹${subscription.monthlyCost.toStringAsFixed(2)}'),
              _InfoRow('Yearly cost', '₹${subscription.yearlyCost.toStringAsFixed(2)}'),
            ],
          ),
          const SizedBox(height: 16),
          _InfoCard(
            title: 'Payment Details',
            rows: [
              _InfoRow('Payment method', subscription.paymentMethod ?? 'Not set'),
              _InfoRow('Account / card', subscription.accountNumber ?? 'Not set'),
              _InfoRow('Category', subscription.category),
              _InfoRow('Source', subscription.isAutoDetected ? 'Auto-detected from SMS' : 'Manually added'),
              _InfoRow('Status', subscription.isActive ? 'Active' : 'Paused'),
            ],
          ),
          if (subscription.notes != null && subscription.notes!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _InfoCard(
              title: 'Notes',
              rows: [
                _InfoRow('', subscription.notes!),
              ],
            ),
          ],
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => provider.toggleSubscriptionActive(subscription),
              icon: Icon(subscription.isActive ? Icons.pause : Icons.play_arrow),
              label: Text(subscription.isActive ? 'Pause Subscription' : 'Resume Subscription'),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete subscription?'),
        content: Text('"${subscription.name}" will be removed permanently.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              context.read<AppProvider>().deleteSubscription(subscription.id!);
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }
}

class _HeaderCard extends StatelessWidget {
  final Subscription subscription;

  const _HeaderCard({required this.subscription});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = subscription.isActive
        ? theme.colorScheme.primary
        : Colors.grey;

    return Card(
      color: color.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: color.withOpacity(0.15),
                  child: Icon(Icons.subscriptions, color: color, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subscription.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subscription.isActive ? 'Active' : 'Paused',
                        style: theme.textTheme.bodyMedium?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (subscription.isRenewalSoon)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.access_time, color: Colors.orange[800], size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Renewal coming soon',
                      style: TextStyle(color: Colors.orange[800]),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<_InfoRow> rows;

  const _InfoCard({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            ...rows,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label.isNotEmpty)
            Expanded(
              flex: 2,
              child: Text(
                label,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
