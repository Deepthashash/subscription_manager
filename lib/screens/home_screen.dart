import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/subscription.dart';
import '../providers/app_provider.dart';
import 'add_subscription_screen.dart';
import 'sms_scan_screen.dart';
import 'subscription_detail_screen.dart';
import '../widgets/summary_card.dart';
import '../widgets/subscription_card.dart';
import '../widgets/category_chart.dart';
import '../widgets/budget_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppProvider>().loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscriptions'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.sms),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SmsScanScreen()),
            ),
            tooltip: 'Scan SMS',
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadData(),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SummaryCard(
                      totalMonthly: provider.totalMonthlySpend,
                      totalYearly: provider.totalYearlySpend,
                      activeCount: provider.activeSubscriptions.length,
                      upcomingCount: provider.upcomingRenewals.length,
                      budgetLimit: provider.budget?.monthlyLimit,
                      budgetRemaining: provider.budgetRemaining,
                      isOverBudget: provider.isOverBudget,
                      onSetBudget: () => _showBudgetDialog(context),
                    ),
                  ),
                ),
                if (provider.categorySpend.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: CategoryChart(
                        categorySpend: provider.categorySpend,
                      ),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Your Subscriptions',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          '${provider.activeSubscriptions.length} active',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                if (provider.subscriptions.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyState(),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final sub = provider.subscriptions[index];
                        return SubscriptionCard(
                          subscription: sub,
                          onTap: () => _openDetail(context, sub),
                          onToggle: () => provider.toggleSubscriptionActive(sub),
                        );
                      },
                      childCount: provider.subscriptions.length,
                    ),
                  ),
                const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddSubscriptionScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }

  void _openDetail(BuildContext context, Subscription subscription) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SubscriptionDetailScreen(subscription: subscription),
      ),
    );
  }

  Future<void> _showBudgetDialog(BuildContext context) async {
    final provider = context.read<AppProvider>();
    final budget = await showDialog<double>(
      context: context,
      builder: (context) => BudgetDialog(
        currentBudget: provider.budget?.monthlyLimit,
      ),
    );

    if (budget != null && budget > 0) {
      await provider.setBudget(budget);
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.subscriptions_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No subscriptions yet',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Add manually or scan your bank SMS',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SmsScanScreen()),
            ),
            icon: const Icon(Icons.sms),
            label: const Text('Scan SMS'),
          ),
        ],
      ),
    );
  }
}
