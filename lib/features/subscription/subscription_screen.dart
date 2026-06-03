import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/gradient_scaffold.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Subscription'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shield_outlined),
            onPressed: () => context.go('/safety'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Choose your plan',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          const _PlanCard(
            title: 'Free',
            price: r'$0',
            features: [
              'Limited messages each week',
              'Basic reminders and check-ins',
              'Memory review and approval',
            ],
            primary: false,
          ),
          const SizedBox(height: 16),
          const _PlanCard(
            title: 'Plus',
            price: r'$29 / month',
            features: [
              'Higher message limits',
              'Advanced planning and recaps',
              'More reminders and schedules',
            ],
            primary: true,
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () {},
            child: const Text('Manage subscription'),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.price,
    required this.features,
    required this.primary,
  });

  final String title;
  final String price;
  final List<String> features;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(price, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            ...features.map((feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.check, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(feature)),
                    ],
                  ),
                )),
            const SizedBox(height: 12),
            if (primary)
              FilledButton(
                onPressed: () {},
                child: const Text('Upgrade'),
              )
            else
              OutlinedButton(
                onPressed: () {},
                child: const Text('Stay free'),
              ),
          ],
        ),
      ),
    );
  }
}
