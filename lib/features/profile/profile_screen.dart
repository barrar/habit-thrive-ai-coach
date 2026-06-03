import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/schedule_utils.dart';
import '../../data/models/user_profile.dart';
import '../../state/providers.dart';
import '../../widgets/gradient_scaffold.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileNotifierProvider);

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shield_outlined),
            onPressed: () => context.go('/safety'),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.go('/settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ProfileHeader(profile: profile),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: const Text('Tone preference'),
              subtitle: Text(profile.tonePreference.name),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Check-in cadence'),
              subtitle: Text(profile.checkInCadence.name),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Quiet hours'),
              subtitle: Text(
                '${formatTimeOfDay(timeOfDayFromMinutes(profile.quietHoursStart))} - ${formatTimeOfDay(timeOfDayFromMinutes(profile.quietHoursEnd))}',
              ),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Goals'),
              subtitle: Text(
                profile.goals.isEmpty
                    ? 'No goals yet'
                    : profile.goals.join(', '),
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => _showEditProfile(context, ref, profile),
            child: const Text('Edit profile'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => context.go('/subscription'),
            child: const Text('Subscription & billing'),
          ),
        ],
      ),
    );
  }

  Future<void> _showEditProfile(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) async {
    final nameController = TextEditingController(text: profile.name);
    final goalsController =
        TextEditingController(text: profile.goals.join(', '));
    final valuesController =
        TextEditingController(text: profile.values.join(', '));
    var tone = profile.tonePreference;
    var cadence = profile.checkInCadence;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit profile'),
          content: StatefulBuilder(
            builder: (context, setState) {
              return SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: goalsController,
                      decoration:
                          const InputDecoration(labelText: 'Goals (comma separated)'),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: valuesController,
                      decoration:
                          const InputDecoration(labelText: 'Values (comma separated)'),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      children: TonePreference.values.map((value) {
                        return ChoiceChip(
                          label: Text(value.name),
                          selected: tone == value,
                          onSelected: (_) => setState(() => tone = value),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      children: CheckInCadence.values.map((value) {
                        return ChoiceChip(
                          label: Text(value.name),
                          selected: cadence == value,
                          onSelected: (_) => setState(() => cadence = value),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (result != true) {
      return;
    }

    final updated = profile.copyWith(
      name: nameController.text.trim().isEmpty
          ? profile.name
          : nameController.text.trim(),
      goals: goalsController.text
          .split(',')
          .map((entry) => entry.trim())
          .where((entry) => entry.isNotEmpty)
          .toList(),
      values: valuesController.text
          .split(',')
          .map((entry) => entry.trim())
          .where((entry) => entry.isNotEmpty)
          .toList(),
      tonePreference: tone,
      checkInCadence: cadence,
    );
    await ref.read(profileNotifierProvider.notifier).update(updated);
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                profile.name.isNotEmpty
                    ? profile.name.characters.first.toUpperCase()
                    : 'U',
                style: const TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(profile.timeZone, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
