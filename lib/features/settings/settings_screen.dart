import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../ai/gemini_models.dart';
import '../../state/providers.dart';
import '../../widgets/gradient_scaffold.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileNotifierProvider);
    final appState = ref.watch(appStateNotifierProvider);
    final selectedModel = GeminiModels.sanitize(appState.geminiModel);

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Settings & Privacy'),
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
          SwitchListTile(
            title: const Text('Use conversation history'),
            subtitle: const Text('Allow recent chat context to personalize replies.'),
            value: profile.useHistory,
            onChanged: (value) {
              ref
                  .read(profileNotifierProvider.notifier)
                  .update(profile.copyWith(useHistory: value));
            },
          ),
          SwitchListTile(
            title: const Text('Use explicit memory only'),
            subtitle: const Text('Only approved memories are persisted.'),
            value: profile.useExplicitMemoryOnly,
            onChanged: (value) {
              ref
                  .read(profileNotifierProvider.notifier)
                  .update(profile.copyWith(useExplicitMemoryOnly: value));
            },
          ),
          SwitchListTile(
            title: const Text('Auto-create low risk reminders'),
            subtitle: const Text('Skip confirmations for low-risk nudges.'),
            value: appState.autoCreateLowRisk,
            onChanged: (value) {
              ref.read(appStateNotifierProvider.notifier).updateAutoCreate(value);
            },
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI model',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    selectedModel == GeminiModels.pro
                        ? 'Gemini 3 Pro Preview'
                        : 'Gemini 3 Flash Preview',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: GeminiModels.flash,
                        label: Text('Flash'),
                      ),
                      ButtonSegment(
                        value: GeminiModels.pro,
                        label: Text('Pro'),
                      ),
                    ],
                    selected: {selectedModel},
                    onSelectionChanged: (selection) {
                      if (selection.isEmpty) return;
                      ref
                          .read(appStateNotifierProvider.notifier)
                          .updateGeminiModel(selection.first);
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    selectedModel == GeminiModels.pro
                        ? 'More capable, slightly slower.'
                        : 'Faster, lighter responses.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              title: const Text('Export data'),
              subtitle: const Text('Download your conversations and reminders.'),
              trailing: const Icon(Icons.download_outlined),
              onTap: () => _showComingSoon(context),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Delete account'),
              subtitle: const Text('Permanently delete all local data.'),
              trailing: const Icon(Icons.delete_outline),
              onTap: () => _showComingSoon(context),
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Coming soon'),
        content: const Text('This control is planned for a later release.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
