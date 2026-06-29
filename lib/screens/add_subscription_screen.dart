import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/subscription.dart';
import '../providers/app_provider.dart';

class AddSubscriptionScreen extends StatefulWidget {
  final Subscription? editSubscription;

  const AddSubscriptionScreen({super.key, this.editSubscription});

  @override
  State<AddSubscriptionScreen> createState() => _AddSubscriptionScreenState();
}

class _AddSubscriptionScreenState extends State<AddSubscriptionScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  late final TextEditingController _paymentMethodController;
  late final TextEditingController _accountController;

  late BillingCycle _cycle;
  late DateTime _startDate;
  late DateTime _nextRenewalDate;
  late String _category;
  late String _currency;
  bool _isActive = true;

  final List<String> _categories = [
    'Entertainment',
    'Utilities',
    'Software',
    'Health & Fitness',
    'Food & Dining',
    'Transportation',
    'Insurance',
    'Shopping',
    'Other',
  ];

  final List<String> _currencies = ['USD', 'EUR', 'GBP', 'INR', 'LKR', 'AUD'];

  @override
  void initState() {
    super.initState();
    final sub = widget.editSubscription;
    _nameController = TextEditingController(text: sub?.name ?? '');
    _amountController = TextEditingController(
      text: sub?.amount.toString() ?? '',
    );
    _notesController = TextEditingController(text: sub?.notes ?? '');
    _paymentMethodController = TextEditingController(
      text: sub?.paymentMethod ?? '',
    );
    _accountController = TextEditingController(
      text: sub?.accountNumber ?? '',
    );
    _cycle = sub?.cycle ?? BillingCycle.monthly;
    _startDate = sub?.startDate ?? DateTime.now();
    _nextRenewalDate = sub?.nextRenewalDate ?? _calculateNextRenewal();
    _category = sub?.category ?? 'Other';
    _currency = sub?.currency ?? 'USD';
    _isActive = sub?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    _paymentMethodController.dispose();
    _accountController.dispose();
    super.dispose();
  }

  DateTime _calculateNextRenewal() {
    final now = DateTime.now();
    switch (_cycle) {
      case BillingCycle.daily:
        return now.add(const Duration(days: 1));
      case BillingCycle.weekly:
        return now.add(const Duration(days: 7));
      case BillingCycle.monthly:
        return DateTime(now.year, now.month + 1, now.day);
      case BillingCycle.yearly:
        return DateTime(now.year + 1, now.month, now.day);
    }
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2010),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        _nextRenewalDate = _calculateNextRenewal();
      });
    }
  }

  Future<void> _pickRenewalDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _nextRenewalDate,
      firstDate: DateTime(2010),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() => _nextRenewalDate = picked);
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<AppProvider>();
    final amount = double.parse(_amountController.text);

    final subscription = Subscription(
      id: widget.editSubscription?.id,
      name: _nameController.text.trim(),
      amount: amount,
      currency: _currency,
      cycle: _cycle,
      startDate: _startDate,
      nextRenewalDate: _nextRenewalDate,
      category: _category,
      paymentMethod: _paymentMethodController.text.trim(),
      accountNumber: _accountController.text.trim(),
      notes: _notesController.text.trim(),
      isAutoDetected: widget.editSubscription?.isAutoDetected ?? false,
      isActive: _isActive,
    );

    if (widget.editSubscription != null) {
      await provider.updateSubscription(subscription);
    } else {
      await provider.addSubscription(subscription);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.editSubscription != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Subscription' : 'Add Subscription'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Subscription name',
                prefixIcon: Icon(Icons.label_outline),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _amountController,
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}'),
                      ),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Required';
                      if (double.tryParse(value) == null) return 'Invalid';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _currency,
                    decoration: const InputDecoration(
                      labelText: 'Currency',
                    ),
                    items: _currencies
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c),
                            ))
                        .toList(),
                    onChanged: (value) => setState(() => _currency = value!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<BillingCycle>(
              value: _cycle,
              decoration: const InputDecoration(
                labelText: 'Billing cycle',
                prefixIcon: Icon(Icons.calendar_today),
              ),
              items: BillingCycle.values
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(_cycleLabel(c)),
                      ))
                  .toList(),
              onChanged: (value) => setState(() {
                _cycle = value!;
                _nextRenewalDate = _calculateNextRenewal();
              }),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category),
              ),
              items: _categories
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(c),
                      ))
                  .toList(),
              onChanged: (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _DatePickerTile(
                    label: 'Start date',
                    date: _startDate,
                    onTap: _pickStartDate,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _DatePickerTile(
                    label: 'Next renewal',
                    date: _nextRenewalDate,
                    onTap: _pickRenewalDate,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _paymentMethodController,
              decoration: const InputDecoration(
                labelText: 'Payment method (optional)',
                prefixIcon: Icon(Icons.credit_card),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _accountController,
              decoration: const InputDecoration(
                labelText: 'Account / card (optional)',
                prefixIcon: Icon(Icons.account_balance),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                prefixIcon: Icon(Icons.notes),
              ),
              maxLines: 3,
            ),
            if (isEditing) ...[
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Active'),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
            ],
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: Text(isEditing ? 'Update' : 'Save Subscription'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _cycleLabel(BillingCycle cycle) {
    switch (cycle) {
      case BillingCycle.daily:
        return 'Daily';
      case BillingCycle.weekly:
        return 'Weekly';
      case BillingCycle.monthly:
        return 'Monthly';
      case BillingCycle.yearly:
        return 'Yearly';
    }
  }
}

class _DatePickerTile extends StatelessWidget {
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  const _DatePickerTile({
    required this.label,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('MMM d, yyyy').format(date),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
