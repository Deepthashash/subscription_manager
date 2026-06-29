import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/sms_transaction.dart';
import '../providers/app_provider.dart';

class SmsScanScreen extends StatefulWidget {
  const SmsScanScreen({super.key});

  @override
  State<SmsScanScreen> createState() => _SmsScanScreenState();
}

class _SmsScanScreenState extends State<SmsScanScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SMS Scan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<AppProvider>().scanSmsForSubscriptions(),
            tooltip: 'Scan SMS',
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Reading SMS messages...'),
                ],
              ),
            );
          }

          if (provider.smsTransactions.isEmpty) {
            return _buildEmptyState(context);
          }

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Text(
                  '${provider.smsTransactions.length} transaction(s) found',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: provider.smsTransactions.length,
                  itemBuilder: (context, index) {
                    final tx = provider.smsTransactions[index];
                    return _SmsTransactionTile(transaction: tx);
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.read<AppProvider>().scanSmsForSubscriptions(),
        icon: const Icon(Icons.sms),
        label: const Text('Scan SMS'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.sms_failed_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No SMS transactions scanned',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Tap scan to read your bank SMS inbox',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => context.read<AppProvider>().scanSmsForSubscriptions(),
            icon: const Icon(Icons.sms),
            label: const Text('Scan SMS'),
          ),
        ],
      ),
    );
  }
}

class _SmsTransactionTile extends StatelessWidget {
  final SmsTransaction transaction;

  const _SmsTransactionTile({required this.transaction});

  @override
  Widget build(BuildContext context) {
    final color = transaction.isProcessed
        ? Colors.green
        : Theme.of(context).colorScheme.primary;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(
            transaction.isProcessed
                ? Icons.check_circle
                : Icons.message_outlined,
            color: color,
          ),
        ),
        title: Text(
          transaction.detectedMerchant ?? transaction.sender,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              transaction.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Text(
              _formatDate(transaction.date),
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          ],
        ),
        trailing: transaction.amount != null
            ? Text(
                '₹${transaction.amount!.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.red[700],
                    ),
              )
            : null,
        isThreeLine: true,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
