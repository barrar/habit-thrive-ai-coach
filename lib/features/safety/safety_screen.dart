import 'package:flutter/material.dart';
import '../../core/app_constants.dart';
import '../../widgets/gradient_scaffold.dart';

class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      appBar: AppBar(title: const Text('Safety resources')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'You are not alone',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  const Text(AppConstants.crisisResourceLine),
                  const SizedBox(height: 8),
                  Text(
                    'If you are outside the U.S., find local numbers at befrienders.org or your country\'s emergency line.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Card(
            child: ListTile(
              title: Text('Emergency services'),
              subtitle: Text('Call your local emergency number.'),
              trailing: Icon(Icons.phone),
            ),
          ),
          const Card(
            child: ListTile(
              title: Text('988 Lifeline (U.S.)'),
              subtitle: Text('Call or text 988 for immediate support.'),
              trailing: Icon(Icons.chat_bubble_outline),
            ),
          ),
          const Card(
            child: ListTile(
              title: Text('Crisis Text Line'),
              subtitle: Text('Text HOME to 741741 in the U.S.'),
              trailing: Icon(Icons.sms_outlined),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            AppConstants.notTherapyDisclaimer,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
