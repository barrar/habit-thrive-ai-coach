import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import '../../data/models/memory_item.dart';
import '../../data/storage/hive_service.dart';
import '../../state/providers.dart';
import '../../widgets/gradient_scaffold.dart';

class MemoryScreen extends ConsumerWidget {
  const MemoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memoryRepo = ref.read(memoryRepositoryProvider);

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Memory Review'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shield_outlined),
            onPressed: () => context.go('/safety'),
          ),
        ],
      ),
      body: ValueListenableBuilder<Box<MemoryItem>>(
        valueListenable:
            Hive.box<MemoryItem>(HiveBoxes.memoryItems).listenable(),
        builder: (context, box, _) {
          final items = memoryRepo.getAll();
          if (items.isEmpty) {
            return const Center(
              child: Text('No memories yet. Approve suggestions from chat.'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                child: ListTile(
                  title: Text(item.content),
                  subtitle: Text(item.approved ? 'Approved' : 'Pending approval'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!item.approved)
                        IconButton(
                          icon: const Icon(Icons.check_circle_outline),
                          onPressed: () async {
                            await memoryRepo.save(
                              MemoryItem(
                                id: item.id,
                                content: item.content,
                                approved: true,
                                sourceConversationId: item.sourceConversationId,
                                sourceMessageId: item.sourceMessageId,
                                createdAt: item.createdAt,
                              ),
                            );
                          },
                        ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => memoryRepo.delete(item.id),
                      ),
                    ],
                  ),
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemCount: items.length,
          );
        },
      ),
    );
  }
}
