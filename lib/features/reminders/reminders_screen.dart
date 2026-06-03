import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../core/schedule_utils.dart';
import '../../data/models/checkin.dart';
import '../../data/models/reminder.dart';
import '../../data/storage/hive_service.dart';
import '../../state/providers.dart';
import '../../widgets/gradient_scaffold.dart';

class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reminderRepo = ref.read(reminderRepositoryProvider);
    final checkInRepo = ref.read(checkInRepositoryProvider);

    return GradientScaffold(
      appBar: AppBar(
        title: const Text('Plans & Check-ins'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shield_outlined),
            onPressed: () => context.go('/safety'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNewReminderSheet(context, ref),
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<Reminder>(HiveBoxes.reminders).listenable(),
        builder: (context, _, __) {
          final reminders = reminderRepo.getAll();
          return ValueListenableBuilder(
            valueListenable:
                Hive.box<CheckInSchedule>(HiveBoxes.checkIns).listenable(),
            builder: (context, _, __) {
              final checkIns = checkInRepo.getAll();
              if (reminders.isEmpty && checkIns.isEmpty) {
                return const Center(
                  child: Text('No reminders or check-ins yet.'),
                );
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (reminders.isNotEmpty) ...[
                    Text('Reminders',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    ...reminders.map((reminder) => _ReminderCard(reminder)),
                    const SizedBox(height: 24),
                  ],
                  if (checkIns.isNotEmpty) ...[
                    Text('Check-ins',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    ...checkIns.map((checkIn) => _CheckInCard(checkIn)),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showNewReminderSheet(BuildContext context, WidgetRef ref) async {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    TimeOfDay time = TimeOfDay.now();
    DateTime date = DateTime.now().add(const Duration(days: 1));

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('New reminder',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(labelText: 'Details'),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Date'),
                    subtitle: Text(DateFormat.yMMMd().format(date)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: date,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        setSheetState(() => date = picked);
                      }
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Time'),
                    subtitle: Text(formatTimeOfDay(time)),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: time,
                      );
                      if (picked != null) {
                        setSheetState(() => time = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Create'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );

    if (result != true) {
      return;
    }

    final reminderRepo = ref.read(reminderRepositoryProvider);
    final profile = ref.read(profileNotifierProvider);
    final notifier = ref.read(notificationServiceProvider);
    final scheduledAt = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    final reminder = Reminder(
        id: reminderRepo.newId(),
        title: titleController.text.trim().isEmpty
            ? 'Reminder'
            : titleController.text.trim(),
        description: descriptionController.text.trim(),
        scheduleType: ScheduleType.oneTime,
        scheduledAt: scheduledAt,
        rrule: null,
        timeZone: profile.timeZone,
        priority: 3,
        requiresConfirmation: false,
        status: ReminderStatus.confirmed,
        sourceConversationId: 'manual',
        sourceMessageId: 'manual',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    await reminderRepo.save(reminder);
    await notifier.scheduleReminder(
      id: reminder.id.hashCode & 0x7fffffff,
      title: reminder.title,
      body: reminder.description,
      scheduledAt: scheduledAt,
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard(this.reminder);

  final Reminder reminder;

  @override
  Widget build(BuildContext context) {
    final schedule = reminder.scheduleType == ScheduleType.oneTime
        ? DateFormat.yMMMd().add_jm().format(reminder.scheduledAt!)
        : reminder.rrule ?? 'Recurring';

    return Card(
      child: ListTile(
        title: Text(reminder.title),
        subtitle: Text('${reminder.description}\n$schedule'),
        isThreeLine: true,
      ),
    );
  }
}

class _CheckInCard extends StatelessWidget {
  const _CheckInCard(this.checkIn);

  final CheckInSchedule checkIn;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(checkIn.title),
        subtitle: Text('${checkIn.prompt}\n${checkIn.rrule}'),
        isThreeLine: true,
      ),
    );
  }
}
