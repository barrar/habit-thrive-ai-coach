import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/app_constants.dart';
import '../../core/schedule_utils.dart';
import '../../data/models/user_profile.dart';
import '../../state/providers.dart';
import '../../widgets/gradient_scaffold.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  final _nameController = TextEditingController();
  final _goalsController = TextEditingController();
  final _valuesController = TextEditingController();

  TonePreference _tonePreference = TonePreference.gentle;
  CheckInCadence _cadence = CheckInCadence.weekly;
  TimeOfDay _quietStart = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _quietEnd = const TimeOfDay(hour: 7, minute: 0);

  int _pageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _goalsController.dispose();
    _valuesController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final profileNotifier = ref.read(profileNotifierProvider.notifier);
    final current = ref.read(profileNotifierProvider);

    final updated = current.copyWith(
      name: _nameController.text.trim().isEmpty
          ? current.name
          : _nameController.text.trim(),
      tonePreference: _tonePreference,
      checkInCadence: _cadence,
      quietHoursStart: _quietStart.hour * 60 + _quietStart.minute,
      quietHoursEnd: _quietEnd.hour * 60 + _quietEnd.minute,
      goals: _goalsController.text
          .split(',')
          .map((entry) => entry.trim())
          .where((entry) => entry.isNotEmpty)
          .toList(),
      values: _valuesController.text
          .split(',')
          .map((entry) => entry.trim())
          .where((entry) => entry.isNotEmpty)
          .toList(),
    );
    await profileNotifier.update(updated);
    await ref.read(appStateNotifierProvider.notifier).completeOnboarding();
    if (mounted) {
      context.go('/chat');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  Text(
                    AppConstants.appName,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => context.go('/safety'),
                    child: const Text('Safety'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _pageIndex = index),
                children: [
                  _WelcomeStep(
                    onNext: () => _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    ),
                  ),
                  _PersonalizationStep(
                    nameController: _nameController,
                    goalsController: _goalsController,
                    valuesController: _valuesController,
                    tonePreference: _tonePreference,
                    cadence: _cadence,
                    onToneChanged: (value) => setState(() => _tonePreference = value),
                    onCadenceChanged: (value) => setState(() => _cadence = value),
                    onNext: () => _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    ),
                  ),
                  _NotificationStep(
                    quietStart: _quietStart,
                    quietEnd: _quietEnd,
                    onQuietStartChanged: (value) => setState(() => _quietStart = value),
                    onQuietEndChanged: (value) => setState(() => _quietEnd = value),
                    onFinish: _finish,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                children: [
                  Text('Step ${_pageIndex + 1} of 3'),
                  const Spacer(),
                  if (_pageIndex > 0)
                    TextButton(
                      onPressed: () => _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      ),
                      child: const Text('Back'),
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

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 32),
          Text(
            'Welcome to ${AppConstants.appName}',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          Text(
            AppConstants.coachTagline,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 24),
          const _InfoCard(
            title: 'How this works',
            body:
                'Chat with your coach, reflect, set goals, and let the app create reminders and check-ins you approve.',
          ),
          const SizedBox(height: 16),
          const _InfoCard(
            title: 'Important safety note',
            body: AppConstants.notTherapyDisclaimer,
          ),
          const Spacer(),
          FilledButton(
            onPressed: onNext,
            child: const Text('Let\'s personalize'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _PersonalizationStep extends StatelessWidget {
  const _PersonalizationStep({
    required this.nameController,
    required this.goalsController,
    required this.valuesController,
    required this.tonePreference,
    required this.cadence,
    required this.onToneChanged,
    required this.onCadenceChanged,
    required this.onNext,
  });

  final TextEditingController nameController;
  final TextEditingController goalsController;
  final TextEditingController valuesController;
  final TonePreference tonePreference;
  final CheckInCadence cadence;
  final ValueChanged<TonePreference> onToneChanged;
  final ValueChanged<CheckInCadence> onCadenceChanged;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text(
            'Let\'s tailor your coach',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(labelText: 'What should I call you?'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: goalsController,
            decoration: const InputDecoration(
              labelText: 'Top goals (comma separated)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: valuesController,
            decoration: const InputDecoration(
              labelText: 'Values or constraints (comma separated)',
            ),
          ),
          const SizedBox(height: 20),
          Text('Preferred tone', style: Theme.of(context).textTheme.titleSmall),
          Wrap(
            spacing: 8,
            children: TonePreference.values.map((value) {
              return ChoiceChip(
                label: Text(value.name),
                selected: tonePreference == value,
                onSelected: (_) => onToneChanged(value),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text('Check-in cadence', style: Theme.of(context).textTheme.titleSmall),
          Wrap(
            spacing: 8,
            children: CheckInCadence.values.map((value) {
              return ChoiceChip(
                label: Text(value.name),
                selected: cadence == value,
                onSelected: (_) => onCadenceChanged(value),
              );
            }).toList(),
          ),
          const Spacer(),
          FilledButton(
            onPressed: onNext,
            child: const Text('Set quiet hours'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _NotificationStep extends StatelessWidget {
  const _NotificationStep({
    required this.quietStart,
    required this.quietEnd,
    required this.onQuietStartChanged,
    required this.onQuietEndChanged,
    required this.onFinish,
  });

  final TimeOfDay quietStart;
  final TimeOfDay quietEnd;
  final ValueChanged<TimeOfDay> onQuietStartChanged;
  final ValueChanged<TimeOfDay> onQuietEndChanged;
  final VoidCallback onFinish;

  Future<void> _pickTime(
    BuildContext context,
    TimeOfDay current,
    ValueChanged<TimeOfDay> onChanged,
  ) async {
    final result = await showTimePicker(context: context, initialTime: current);
    if (result != null) {
      onChanged(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text(
            'Quiet hours',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          const Text('We will avoid notifications during these hours.'),
          const SizedBox(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Start time'),
            subtitle: Text(formatTimeOfDay(quietStart)),
            trailing: const Icon(Icons.edit),
            onTap: () => _pickTime(context, quietStart, onQuietStartChanged),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('End time'),
            subtitle: Text(formatTimeOfDay(quietEnd)),
            trailing: const Icon(Icons.edit),
            onTap: () => _pickTime(context, quietEnd, onQuietEndChanged),
          ),
          const Spacer(),
          FilledButton(
            onPressed: onFinish,
            child: const Text('Start coaching'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(body),
          ],
        ),
      ),
    );
  }
}
