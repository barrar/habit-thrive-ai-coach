import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../ai/ai_request.dart';
import '../ai/ai_service.dart';
import '../ai/action_interpreter.dart';
import '../ai/ai_response.dart';
import '../ai/gemini_ai_service.dart';
import '../ai/gemini_models.dart';
import '../core/schedule_utils.dart';
import '../data/models/app_state.dart';
import '../data/models/checkin.dart';
import '../data/models/memory_item.dart';
import '../data/models/message.dart';
import '../data/models/reminder.dart';
import '../data/models/user_profile.dart';
import '../data/repositories/app_state_repository.dart';
import '../data/repositories/chat_repository.dart';
import '../data/repositories/checkin_repository.dart';
import '../data/repositories/memory_repository.dart';
import '../data/repositories/notification_service.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/reminder_repository.dart';
import 'package:flutter/material.dart';

final appStateRepositoryProvider = Provider((ref) => AppStateRepository());
final profileRepositoryProvider = Provider((ref) => ProfileRepository());
final chatRepositoryProvider = Provider((ref) => ChatRepository());
final reminderRepositoryProvider = Provider((ref) => ReminderRepository());
final checkInRepositoryProvider = Provider((ref) => CheckInRepository());
final memoryRepositoryProvider = Provider((ref) => MemoryRepository());
final notificationServiceProvider = Provider((ref) => NotificationService());

final aiServiceProvider = Provider<AiService>((ref) {
  const apiKey = String.fromEnvironment('GEMINI_API_KEY');
  final appState = ref.watch(appStateNotifierProvider);
  final modelName = GeminiModels.sanitize(appState.geminiModel);
  return GeminiAiService(apiKey: apiKey, modelName: modelName);
});

class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier(this._repository) : super(_repository.getState());
  final AppStateRepository _repository;

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingComplete: true);
    await _repository.save(state);
  }

  Future<void> updateAutoCreate(bool value) async {
    state = state.copyWith(autoCreateLowRisk: value);
    await _repository.save(state);
  }

  Future<void> updateChatScrollOffset(double offset) async {
    if ((state.chatScrollOffset - offset).abs() < 1) {
      return;
    }
    state = state.copyWith(chatScrollOffset: offset);
    await _repository.save(state);
  }

  Future<void> updateGeminiModel(String model) async {
    state = state.copyWith(geminiModel: model);
    await _repository.save(state);
  }
}

final appStateNotifierProvider =
    StateNotifierProvider<AppStateNotifier, AppState>((ref) {
  return AppStateNotifier(ref.read(appStateRepositoryProvider));
});

class ProfileNotifier extends StateNotifier<UserProfile> {
  ProfileNotifier(this._repository) : super(_repository.getProfile());
  final ProfileRepository _repository;

  Future<void> update(UserProfile profile) async {
    state = profile;
    await _repository.save(profile);
  }
}

final profileNotifierProvider =
    StateNotifierProvider<ProfileNotifier, UserProfile>((ref) {
  return ProfileNotifier(ref.read(profileRepositoryProvider));
});

class ChatState {
  const ChatState({
    this.isSending = false,
    this.quickReplies = const [],
    this.errorMessage,
  });

  final bool isSending;
  final List<String> quickReplies;
  final String? errorMessage;

  ChatState copyWith({
    bool? isSending,
    List<String>? quickReplies,
    String? errorMessage,
  }) {
    return ChatState(
      isSending: isSending ?? this.isSending,
      quickReplies: quickReplies ?? this.quickReplies,
      errorMessage: errorMessage,
    );
  }
}

class ChatController extends StateNotifier<ChatState> {
  ChatController(this._ref) : super(const ChatState());

  final Ref _ref;
  String? _lastModelUsed;

  Future<void> sendMessage(BuildContext context, String content) async {
    if (content.trim().isEmpty || state.isSending) {
      return;
    }

    state = state.copyWith(isSending: true, errorMessage: null);

    final chatRepo = _ref.read(chatRepositoryProvider);
    final profile = _ref.read(profileNotifierProvider);
    final reminderRepo = _ref.read(reminderRepositoryProvider);
    final checkInRepo = _ref.read(checkInRepositoryProvider);
    final memoryRepo = _ref.read(memoryRepositoryProvider);
    final appState = _ref.read(appStateNotifierProvider);
    final currentModel = GeminiModels.sanitize(appState.geminiModel);

    final conversation = chatRepo.getOrCreateDefaultConversation();
    final userMessage = Message(
      id: chatRepo.newMessageId(),
      conversationId: conversation.id,
      role: MessageRole.user,
      content: content.trim(),
      createdAt: DateTime.now(),
    );
    await chatRepo.addMessage(userMessage);

    try {
      final useFullHistory = profile.useHistory &&
          _lastModelUsed != null &&
          _lastModelUsed != currentModel;
      final historyMessages = profile.useHistory
          ? chatRepo.messagesForConversation(conversation.id)
          : const <Message>[];
      final recentMessages = useFullHistory
          ? historyMessages
          : (profile.useHistory
              ? historyMessages.reversed.take(8).toList().reversed.toList()
              : const <Message>[]);

      final request = AiRequest(
        userMessage: content.trim(),
        profile: profile,
        memories: memoryRepo.getAll(),
        reminders: reminderRepo.getAll(),
        checkIns: checkInRepo.getAll(),
        recentMessages: recentMessages,
        timestamp: DateTime.now(),
      );
      final raw = await _ref.read(aiServiceProvider).generateResponse(request);
      final response = ActionInterpreter.parse(raw);

      final assistantMessage = Message(
        id: chatRepo.newMessageId(),
        conversationId: conversation.id,
        role: MessageRole.assistant,
        content: response.assistantMessage,
        createdAt: DateTime.now(),
      );
      await chatRepo.addMessage(assistantMessage);
      _lastModelUsed = currentModel;

      if (response.hasErrors) {
        state = state.copyWith(
          isSending: false,
          errorMessage: 'The AI response needs a quick retry.',
        );
        return;
      }

      for (final suggestion in response.memorySuggestions) {
        final item = MemoryItem(
          id: memoryRepo.newId(),
          content: suggestion,
          approved: false,
          sourceConversationId: conversation.id,
          sourceMessageId: assistantMessage.id,
          createdAt: DateTime.now(),
        );
        await memoryRepo.save(item);
      }

      if (response.safety.isBlocked) {
        state = state.copyWith(
          isSending: false,
          quickReplies: const ['Open safety resources'],
        );
        return;
      }

      if (!context.mounted) {
        return;
      }
      await _handleActions(context, response, assistantMessage.id, conversation.id);

      state = state.copyWith(
        isSending: false,
        quickReplies: response.quickReplies,
      );
    } catch (error, stack) {
      debugPrint('AI send failed: $error');
      debugPrint('$stack');
      state = state.copyWith(
        isSending: false,
        errorMessage: 'Something went wrong. Check the console for details.',
      );
    }
  }

  Future<void> _handleActions(
    BuildContext context,
    AiResponse response,
    String sourceMessageId,
    String conversationId,
  ) async {
    if (!context.mounted) {
      return;
    }
    final reminderRepo = _ref.read(reminderRepositoryProvider);
    final checkInRepo = _ref.read(checkInRepositoryProvider);
    final profile = _ref.read(profileNotifierProvider);
    final appState = _ref.read(appStateNotifierProvider);
    final notifier = _ref.read(notificationServiceProvider);
    final quietHours = QuietHours(
      startMinutes: profile.quietHoursStart,
      endMinutes: profile.quietHoursEnd,
    );

    for (final action in response.actions) {
      if (action.type == AiActionType.noAction) {
        continue;
      }
      if (action.schedule == null) {
        continue;
      }

      final requiresConfirmation = action.requiresUserConfirmation ||
          (!appState.autoCreateLowRisk);

      var approved = !requiresConfirmation;
      if (requiresConfirmation) {
        // ignore: use_build_context_synchronously
        approved = await _confirmAction(context, action);
        if (!context.mounted) {
          return;
        }
      }
      if (!approved) {
        continue;
      }

      if (action.type == AiActionType.createReminder) {
        final schedule = action.schedule!;
        if (schedule.scheduleType == ScheduleType.oneTime &&
            schedule.at != null) {
          final scheduledAt = schedule.at!;
          if (scheduledAt.isBefore(DateTime.now())) {
            continue;
          }
          if (quietHours.contains(scheduledAt)) {
            continue;
          }

          final reminder = Reminder(
              id: reminderRepo.newId(),
              title: action.title,
              description: action.description,
              scheduleType: ScheduleType.oneTime,
              scheduledAt: scheduledAt,
              rrule: null,
              timeZone: profile.timeZone,
              priority: action.priority,
              requiresConfirmation: requiresConfirmation,
              status: ReminderStatus.confirmed,
              sourceConversationId: conversationId,
              sourceMessageId: sourceMessageId,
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
        if (schedule.scheduleType == ScheduleType.recurring &&
            schedule.rrule != null) {
          await reminderRepo.save(
            Reminder(
              id: reminderRepo.newId(),
              title: action.title,
              description: action.description,
              scheduleType: ScheduleType.recurring,
              scheduledAt: null,
              rrule: schedule.rrule,
              timeZone: schedule.timeZone ?? profile.timeZone,
              priority: action.priority,
              requiresConfirmation: requiresConfirmation,
              status: ReminderStatus.confirmed,
              sourceConversationId: conversationId,
              sourceMessageId: sourceMessageId,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );
        }
      }

      if (action.type == AiActionType.createCheckIn) {
        final schedule = action.schedule!;
        if (schedule.rrule == null) {
          continue;
        }
        await checkInRepo.save(
          CheckInSchedule(
            id: checkInRepo.newId(),
            title: action.title,
            prompt: action.description,
            rrule: schedule.rrule!,
            timeZone: schedule.timeZone ?? profile.timeZone,
            sourceConversationId: conversationId,
            sourceMessageId: sourceMessageId,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
      }
    }
  }

  Future<bool> _confirmAction(BuildContext context, AiAction action) async {
    final title = action.isCheckIn ? 'Create a check-in?' : 'Create a reminder?';
    return await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text(title),
              content: Text(
                '${action.title}\n${action.description}\n\n${action.reason}',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Not now'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Confirm'),
                ),
              ],
            );
          },
        ) ??
        false;
  }
}

final chatControllerProvider =
    StateNotifierProvider<ChatController, ChatState>((ref) {
  return ChatController(ref);
});
