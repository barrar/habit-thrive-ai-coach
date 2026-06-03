import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import '../../core/app_constants.dart';
import '../../data/models/message.dart';
import '../../data/storage/hive_service.dart';
import '../../state/providers.dart';
import '../../widgets/gradient_scaffold.dart';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _didRestoreScroll = false;
  int _lastMessageCount = 0;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatRepo = ref.read(chatRepositoryProvider);
    final conversation = chatRepo.getOrCreateDefaultConversation();
    final chatState = ref.watch(chatControllerProvider);
    final appState = ref.watch(appStateNotifierProvider);

    return GradientScaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.shield_outlined),
            onPressed: () => context.go('/safety'),
            tooltip: 'Safety resources',
          ),
          IconButton(
            icon: const Icon(Icons.alarm),
            onPressed: () => context.go('/reminders'),
          ),
          IconButton(
            icon: const Icon(Icons.lightbulb_outline),
            onPressed: () => context.go('/memory'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                AppConstants.notTherapyDisclaimer,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.black54),
              ),
            ),
            Expanded(
              child: ValueListenableBuilder<Box<Message>>(
                valueListenable:
                    Hive.box<Message>(HiveBoxes.messages).listenable(),
                builder: (context, box, _) {
                  final messages =
                      chatRepo.messagesForConversation(conversation.id);
                  if (messages.isEmpty) {
                    return _EmptyState(
                      onQuickStart: (text) {
                        _controller.text = text;
                      },
                    );
                  }

                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (!_scrollController.hasClients) {
                      return;
                    }

                    if (!_didRestoreScroll) {
                      _didRestoreScroll = true;
                      final maxScroll =
                          _scrollController.position.maxScrollExtent;
                      final target = appState.chatScrollOffset
                          .clamp(0, maxScroll)
                          .toDouble();
                      _scrollController.jumpTo(target);
                      _lastMessageCount = messages.length;
                      return;
                    }

                    if (messages.length > _lastMessageCount) {
                      _lastMessageCount = messages.length;
                      _scrollController.animateTo(
                        _scrollController.position.maxScrollExtent,
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOut,
                      );
                    }
                  });

                  return NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification is ScrollUpdateNotification ||
                          notification is ScrollEndNotification) {
                        ref
                            .read(appStateNotifierProvider.notifier)
                            .updateChatScrollOffset(_scrollController.offset);
                      }
                      return false;
                    },
                    child: ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemBuilder: (context, index) {
                        final message = messages[index];
                        return _MessageBubble(
                          message: message,
                          onReact: (reaction) async {
                            final updated = Message(
                              id: message.id,
                              conversationId: message.conversationId,
                              role: message.role,
                              content: message.content,
                              createdAt: message.createdAt,
                              reaction: reaction,
                            );
                            await box.put(message.id, updated);
                          },
                        );
                      },
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemCount: messages.length,
                    ),
                  );
                },
              ),
            ),
            if (chatState.quickReplies.isNotEmpty)
              SizedBox(
                height: 44,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    final chip = chatState.quickReplies[index];
                    return ActionChip(
                      label: Text(chip),
                      onPressed: () {
                        _controller.text = chip;
                      },
                    );
                  },
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemCount: chatState.quickReplies.length,
                ),
              ),
            if (chatState.errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  chatState.errorMessage!,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.redAccent),
                ),
              ),
            _Composer(
              controller: _controller,
              isSending: chatState.isSending,
              onSend: (text) async {
                final message = text.trim();
                _controller.clear();
                await ref
                    .read(chatControllerProvider.notifier)
                    .sendMessage(context, message);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.isSending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isSending;
  final ValueChanged<String> onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  hintText: 'What would you like to work on?',
                ),
                minLines: 1,
                maxLines: 5,
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: isSending
                  ? null
                  : () {
                      onSend(controller.text);
                    },
              child: isSending
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.onReact});

  final Message message;
  final ValueChanged<MessageReaction> onReact;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == MessageRole.user;
    final alignment = isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bubbleColor = isUser
        ? Theme.of(context).colorScheme.primary
        : Theme.of(context).colorScheme.surface;
    final textColor = isUser ? Colors.white : Colors.black87;

    return Column(
      crossAxisAlignment: alignment,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            message.content,
            style: TextStyle(color: textColor, height: 1.4),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.copy, size: 18),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: message.content));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied to clipboard')), 
                );
              },
            ),
            if (!isUser)
              IconButton(
                icon: Icon(
                  Icons.thumb_up_alt_outlined,
                  size: 18,
                  color: message.reaction == MessageReaction.helpful
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                onPressed: () => onReact(MessageReaction.helpful),
              ),
            if (!isUser)
              IconButton(
                icon: Icon(
                  Icons.thumb_down_alt_outlined,
                  size: 18,
                  color: message.reaction == MessageReaction.notHelpful
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                onPressed: () => onReact(MessageReaction.notHelpful),
              ),
          ],
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onQuickStart});

  final ValueChanged<String> onQuickStart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Start with a small win',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Try a reflection, ask for a plan, or set a gentle reminder.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'Plan my week in 3 priorities',
              'Help me build a 10-minute evening routine',
              'I need a decision framework for a job offer',
            ].map((chip) {
              return ActionChip(
                label: Text(chip),
                onPressed: () => onQuickStart(chip),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
