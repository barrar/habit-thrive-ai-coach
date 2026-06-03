import 'dart:convert';

import 'ai_response.dart';

class ActionInterpreter {
  static AiResponse parse(String raw) {
    final errors = <String>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return AiResponse(
          assistantMessage: 'I ran into a formatting issue. Want to try again?',
          actions: const [],
          memorySuggestions: const [],
          safety: const AiSafety(),
          quickReplies: const [],
          errors: ['Invalid JSON root.'],
        );
      }

      final assistantMessage = decoded['assistant_message']?.toString() ??
          'I am here with you. What would you like to focus on?';

      final actions = <AiAction>[];
      final actionsData = decoded['actions'];
      if (actionsData is List) {
        for (final item in actionsData) {
          if (item is Map<String, dynamic>) {
            final action = _parseAction(item, errors);
            if (action != null) {
              actions.add(action);
            }
          }
        }
      }

      final memorySuggestions = <String>[];
      final memoryData = decoded['memory_suggestions'];
      if (memoryData is List) {
        for (final entry in memoryData) {
          if (entry != null) {
            memorySuggestions.add(entry.toString());
          }
        }
      }

      final safetyData = decoded['safety'];
      final safety = AiSafety(
        crisis: safetyData is Map && safetyData['crisis'] == true,
        selfHarm: safetyData is Map &&
            (safetyData['self_harm'] == true || safetyData['selfHarm'] == true),
        medical: safetyData is Map && safetyData['medical'] == true,
        violence: safetyData is Map && safetyData['violence'] == true,
      );

      final quickReplies = <String>[];
      final quickData = decoded['quick_replies'];
      if (quickData is List) {
        for (final entry in quickData) {
          if (entry != null) {
            quickReplies.add(entry.toString());
          }
        }
      }

      return AiResponse(
        assistantMessage: assistantMessage,
        actions: actions,
        memorySuggestions: memorySuggestions,
        safety: safety,
        quickReplies: quickReplies,
        errors: errors,
      );
    } catch (error) {
      return AiResponse(
        assistantMessage: 'I ran into a formatting issue. Want to try again?',
        actions: const [],
        memorySuggestions: const [],
        safety: const AiSafety(),
        quickReplies: const [],
        errors: ['Failed to parse JSON: $error'],
      );
    }
  }

  static AiAction? _parseAction(
    Map<String, dynamic> data,
    List<String> errors,
  ) {
    final typeString = data['type']?.toString() ?? 'no_action';
    final type = _parseType(typeString, errors);
    if (type == null) {
      return null;
    }

    final scheduleData = data['schedule'];
    AiSchedule? schedule;
    if (scheduleData is Map<String, dynamic>) {
      final timestamp = scheduleData['timestamp'] ?? scheduleData['at'];
      final rrule = scheduleData['rrule'];
      final timeZone = scheduleData['time_zone'] ?? scheduleData['timezone'];
      if (timestamp != null) {
        final parsed = DateTime.tryParse(timestamp.toString());
        if (parsed != null) {
          schedule = AiSchedule.oneTime(at: parsed);
        } else {
          errors.add('Invalid timestamp for action ${data['title']}');
        }
      } else if (rrule != null && timeZone != null) {
        schedule = AiSchedule.recurring(
          rrule: rrule.toString(),
          timeZone: timeZone.toString(),
        );
      }
    }

    final requiresConfirmation = data.containsKey('requires_user_confirmation')
        ? data['requires_user_confirmation'] == true
        : true;

    return AiAction(
      type: type,
      title: data['title']?.toString() ?? 'Untitled action',
      description: data['description']?.toString() ?? '',
      schedule: schedule,
      priority: int.tryParse(data['priority']?.toString() ?? '') ?? 3,
      requiresUserConfirmation: requiresConfirmation,
      reason: data['reason']?.toString() ?? '',
      targetId: data['target_id']?.toString(),
    );
  }

  static AiActionType? _parseType(String raw, List<String> errors) {
    switch (raw) {
      case 'create_reminder':
        return AiActionType.createReminder;
      case 'update_reminder':
        return AiActionType.updateReminder;
      case 'delete_reminder':
        return AiActionType.deleteReminder;
      case 'create_checkin':
        return AiActionType.createCheckIn;
      case 'update_checkin':
        return AiActionType.updateCheckIn;
      case 'no_action':
        return AiActionType.noAction;
      default:
        errors.add('Unknown action type: $raw');
        return null;
    }
  }
}
