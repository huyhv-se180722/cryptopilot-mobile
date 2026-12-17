import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/cp_tokens.dart';
import '../../../core/errors/api_failure.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../application/ai_chat_controller.dart';
import '../application/ai_context.dart';
import '../application/ai_conversations_controller.dart';
import '../application/ai_quota.dart';
import '../domain/ai.dart';
import 'ai_answer.dart';
import 'ai_context_bar.dart';
import 'ai_conversations_screen.dart';
import 'ai_style_chip.dart';
import '../../../core/widgets/empty_state.dart';

/// `/ai/c/{id}` opened without its conversation (a restored route): found in
/// the list, page by page; MSG41 when the Trader has no such conversation.
class AiChatLookup extends ConsumerWidget {
  const AiChatLookup({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(aiConversationsControllerProvider);
    final found = state.items?.where((c) => c.id == id).firstOrNull;
    if (found != null) return AiChatScreen(args: AiChatArgs.existing(found));
    if (state.items != null && state.hasMore && state.failure == null) {
      unawaited(
        Future.microtask(() {
          // The lookup may be gone by then (its chat opened).
          if (context.mounted) {
            return ref
                .read(aiConversationsControllerProvider.notifier)
                .loadMore();
          }
        }),
      );
    }
    final settled =
        state.items != null && (!state.hasMore || state.failure != null);
    return Scaffold(
      appBar: AppBar(title: Text(l.aiTitle)),
      body: Center(
        child: settled
            ? Text(
                state.failure == null
                    ? l.msg41
                    : failureText(l, state.failure!),
                key: const Key('ai-chat-missing'),
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}

/// A chat of SCR-29 (SRS 3.9.1): the messages, the typing indicator while a
/// question waits, MSG31 with Try again on a failed one, the context
/// selector and the input; on a plan without the assistant the input gives
/// way to the upgrade card (BR-52), and a used-up quota shows MSG30.
class AiChatScreen extends ConsumerStatefulWidget {
  const AiChatScreen({required this.args, super.key});

  final AiChatArgs args;

  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  final _input = TextEditingController();
  final _focus = FocusNode();

  /// The context panel above the input (T-175): open on every entry, so the
  /// choices are seen first; it folds once a question is sent or the
  /// messages are scrolled, and opens again when the input takes focus or
  /// on the context button.
  bool _panelOpen = true;

  /// Folded by Hide (or the handle, or the context button) rather than by a
  /// send or a scroll: a tap in the field then leaves it folded until the
  /// field loses focus.
  bool _hiddenByUser = false;

  @override
  void initState() {
    super.initState();
    _input.addListener(() => setState(() {}));
    _focus.addListener(() {
      if (!mounted) return;
      setState(() {
        if (_focus.hasFocus) {
          _panelOpen = true;
        } else {
          _hiddenByUser = false;
        }
      });
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    _input.dispose();
    super.dispose();
  }

  void _setPanel({required bool open, bool byUser = false}) {
    if (_panelOpen == open) return;
    setState(() {
      _panelOpen = open;
      _hiddenByUser = !open && byUser;
    });
  }

  /// A tap in the field to ask the next question opens the panel again,
  /// unless the Trader hid it while typing (design step 4 and 5).
  void _tapField() {
    if (!_hiddenByUser) _setPanel(open: true);
  }

  NotifierProvider<AiChatController, AiChatState> get _provider =>
      aiChatControllerProvider(widget.args);

  Future<void> _send() async {
    final sent = await ref.read(_provider.notifier).send(_input.text);
    if (!mounted) return;
    if (sent) {
      _input.clear();
      _setPanel(open: false);
      return;
    }
    // MSG29 is a dialog (SRS 5.3); the other refusals stay in line.
    final refused = ref.read(_provider).sendFailure;
    if (refused is ProblemFailure && refused.problem.messageCode == 'MSG29') {
      await _upgradeDialog(refused);
    }
  }

  Future<void> _upgradeDialog(ProblemFailure failure) async {
    final l = AppLocalizations.of(context);
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const Key('ai-msg29'),
        content: Text(failureText(l, failure)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.commonCancel),
          ),
          FilledButton(
            key: const Key('ai-msg29-open'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.upgradeViewPlans),
          ),
        ],
      ),
    );
    if ((open ?? false) && mounted) {
      await context.push<void>('/subscription');
    }
  }

  Future<void> _rename(AiConversation conversation) async {
    final l = AppLocalizations.of(context);
    final title = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(initial: conversation.title ?? ''),
    );
    if (title == null || title.isEmpty || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(_provider.notifier).rename(title);
    } on ApiFailure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(failureText(l, failure))));
    }
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    if (!await confirmDelete(context) || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(_provider.notifier).delete();
      messenger.showSnackBar(SnackBar(content: Text(l.aiDeleted)));
      if (mounted) context.pop();
    } on ApiFailure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(failureText(l, failure))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final state = ref.watch(_provider);
    final controller = ref.read(_provider.notifier);
    final conversation = state.conversation;
    final messages = state.messages;

    Widget body;
    if (messages == null && state.failure != null) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(failureText(l, state.failure!), textAlign: TextAlign.center),
            TextButton(onPressed: controller.load, child: Text(l.commonRetry)),
          ],
        ),
      );
    } else if (messages == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (messages.isEmpty) {
      // Scrolls when the input takes most of a short screen (T-175).
      body = Center(
        key: const Key('ai-chat-empty'),
        child: SingleChildScrollView(
          child: EmptyState(
            message: l.aiEmptyChat,
            icon: Icons.chat_bubble_outline,
          ),
        ),
      );
    } else {
      final newestFirst = messages.reversed.toList();
      final extra = (state.waiting ? 1 : 0);
      body = ListView.builder(
        key: const Key('ai-messages'),
        reverse: true,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        itemCount: newestFirst.length + extra + (state.hasOlder ? 1 : 0),
        itemBuilder: (context, index) {
          if (state.waiting && index == 0) return const _Typing();
          final i = index - extra;
          if (i == newestFirst.length) {
            return Center(
              child: state.loadingOlder
                  ? const Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(),
                    )
                  : TextButton(
                      key: const Key('ai-load-older'),
                      onPressed: controller.loadOlder,
                      child: Text(l.aiLoadOlder),
                    ),
            );
          }
          final message = newestFirst[i];
          return message.role == AiSenderRole.user
              ? _Question(
                  message: message,
                  onRetry: state.waiting || state.sending
                      ? null
                      : () => unawaited(controller.retry(message)),
                )
              : _AnswerBubble(message: message);
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              conversation?.title ?? l.aiUntitled,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              topicLabel(l, state.context.topic),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: cp.muted),
            ),
          ],
        ),
        actions: [
          const AiQuotaChip(),
          if (conversation != null)
            PopupMenuButton<String>(
              key: const Key('ai-chat-menu'),
              onSelected: (action) =>
                  action == 'rename' ? _rename(conversation) : _delete(),
              itemBuilder: (_) => [
                PopupMenuItem(
                  key: const Key('ai-chat-rename'),
                  value: 'rename',
                  child: Text(l.aiRename),
                ),
                PopupMenuItem(
                  key: const Key('ai-chat-delete'),
                  value: 'delete',
                  child: Text(l.aiDelete),
                ),
              ],
            ),
        ],
      ),
      // The input keeps at most 60% of the room under the bar, so a long
      // question with the panel open on a short screen (keyboard up, large
      // text) never pushes past the edge; the panel scrolls (T-175).
      body: LayoutBuilder(
        builder: (context, box) => Column(
          children: [
            Expanded(
              // Reading the messages folds the context panel (T-175).
              child: NotificationListener<UserScrollNotification>(
                onNotification: (notification) {
                  if (notification.direction != ScrollDirection.idle) {
                    _setPanel(open: false);
                  }
                  return false;
                },
                child: body,
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight * 0.6),
              child: _Composer(
                state: state,
                input: _input,
                focus: _focus,
                panelOpen: _panelOpen,
                onPanel: (open) => _setPanel(open: open, byUser: true),
                onFieldTap: _tapField,
                onSend: _send,
                onContext: controller.setContext,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Owns its field, so it outlives the closing animation of the dialog.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _field = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.aiRenameTitle),
      content: TextField(
        key: const Key('ai-rename-field'),
        controller: _field,
        autofocus: true,
        maxLength: aiTitleMaxLength,
        decoration: InputDecoration(labelText: l.aiRenameLabel),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          key: const Key('ai-rename-save'),
          onPressed: () => Navigator.pop(context, _field.text.trim()),
          child: Text(l.aiSave),
        ),
      ],
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({required this.message, required this.onRetry});

  final AiMessage message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final failed = message.status == AiMessageStatus.failed;
    return Align(
      alignment: Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.85,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              key: Key('ai-question-${message.id}'),
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: cp.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(CpRadius.group),
              ),
              child: SelectableText(
                message.content,
                style: TextStyle(color: cp.text),
              ),
            ),
            if (failed)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l.msg31,
                      key: Key('ai-failed-${message.id}'),
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: cp.negative),
                    ),
                    TextButton(
                      key: Key('ai-retry-${message.id}'),
                      onPressed: onRetry,
                      child: Text(l.aiTryAgain),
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

class _AnswerBubble extends StatelessWidget {
  const _AnswerBubble({required this.message});

  final AiMessage message;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.85,
        ),
        child: Container(
          key: Key('ai-answer-${message.id}'),
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 0),
          decoration: BoxDecoration(
            color: cp.surface,
            border: Border.all(color: cp.border),
            borderRadius: BorderRadius.circular(CpRadius.group),
          ),
          child: AiAnswer(message: message),
        ),
      ),
    );
  }
}

class _Typing extends StatelessWidget {
  const _Typing();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    return Align(
      key: const Key('ai-typing'),
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: cp.muted),
            ),
            const SizedBox(width: 8),
            Text(l.aiThinking, style: TextStyle(color: cp.muted)),
          ],
        ),
      ),
    );
  }
}

/// The bottom of the chat: the upgrade card on a plan without the assistant
/// (BR-52), or the context panel, the notice line and the input bar (T-175:
/// one rounded bar with the context button, the field and Send).
class _Composer extends ConsumerWidget {
  const _Composer({
    required this.state,
    required this.input,
    required this.focus,
    required this.panelOpen,
    required this.onPanel,
    required this.onFieldTap,
    required this.onSend,
    required this.onContext,
  });

  final AiChatState state;
  final TextEditingController input;
  final FocusNode focus;
  final bool panelOpen;
  final void Function(bool open) onPanel;
  final VoidCallback onFieldTap;
  final VoidCallback onSend;
  final ValueChanged<AiContext> onContext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final small = Theme.of(context).textTheme.bodySmall;
    final quota = ref.watch(aiQuotaProvider).quota;
    final refused = state.sendFailure;
    final notIncluded =
        (quota?.notIncluded ?? false) ||
        (refused is ProblemFailure &&
            refused.code == 'PLAN_FEATURE_NOT_INCLUDED' &&
            (quota?.canAsk ?? false) == false);

    if (notIncluded) {
      return SafeArea(
        top: false,
        child: Container(
          key: const Key('ai-upgrade'),
          width: double.infinity,
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(CpSpace.lg),
          decoration: BoxDecoration(
            color: cp.raised,
            border: Border.all(color: cp.border),
            borderRadius: BorderRadius.circular(CpRadius.group),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.aiUpgradeTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(l.aiUpgradeBody, style: small?.copyWith(color: cp.muted)),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('ai-upgrade-open'),
                onPressed: () => unawaited(context.push<void>('/subscription')),
                child: Text(l.upgradeViewPlans),
              ),
            ],
          ),
        ),
      );
    }

    final context0 = state.context;
    final exhausted = quota?.exhausted ?? false;
    final text = input.text.trim();
    final tooLong = text.length > aiQuestionMaxLength;
    final canSend =
        text.isNotEmpty &&
        !tooLong &&
        context0.ready &&
        !exhausted &&
        !state.sending &&
        !state.waiting;
    final symbol = contextSymbol(ref, context0);
    // Short enough for one line: the panel and the dot say what is missing.
    final hint = !context0.ready
        ? l.aiNeedsContext
        : switch (context0.topic) {
            ConversationTopic.market =>
              symbol == null
                  ? l.aiPlaceholderNoPair
                  : l.aiPlaceholderPair(symbol),
            ConversationTopic.myTrading => l.aiPlaceholderMine,
            ConversationTopic.general => l.aiPlaceholderGeneral,
          };
    String? notice;
    if (exhausted) {
      notice = l.msg30('${quota?.limit ?? ''}');
    } else if (refused != null) {
      notice = failureText(l, refused);
    } else if (!context0.ready && text.isNotEmpty) {
      // Typed, and Send stays off: say why.
      notice = context0.topic == ConversationTopic.market
          ? l.aiPairNeedsChoice
          : l.aiMineNeedsChoice;
    }

    return LayoutBuilder(
      builder: (context, box) => Material(
        color: cp.surface,
        child: SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: cp.border)),
            ),
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    child: AnimatedSize(
                      duration: const Duration(milliseconds: 180),
                      alignment: Alignment.bottomCenter,
                      child: panelOpen
                          ? _ContextPanel(
                              value: context0,
                              quota: quota,
                              onChanged: onContext,
                              onHide: () => onPanel(false),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                  ),
                ),
                if (notice != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 4, 6, 0),
                    child: Text(
                      notice,
                      key: const Key('ai-notice'),
                      style: small?.copyWith(
                        color: exhausted || refused != null
                            ? cp.negative
                            : cp.muted,
                      ),
                    ),
                  ),
                if (text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 2, 6, 0),
                    child: Text(
                      l.aiCounter(text.length),
                      key: const Key('ai-counter'),
                      textAlign: TextAlign.end,
                      style: small?.copyWith(
                        color: tooLong ? cp.negative : cp.muted,
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                _InputBar(
                  input: input,
                  focus: focus,
                  hint: hint,
                  enabled: !exhausted,
                  panelOpen: panelOpen,
                  missing: !context0.ready,
                  onPanel: () => onPanel(!panelOpen),
                  onFieldTap: onFieldTap,
                  onSend: canSend ? onSend : null,
                  sending: state.sending,
                  maxLines: _InputBar.linesThatFit(
                    context,
                    box.maxHeight,
                    notice: notice != null,
                    counter: text.isNotEmpty,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What the next question reads (T-175): a handle and a title with Hide
/// above the chips of the topic, the style chip first; for MY_TRADING the
/// privacy line under them.
class _ContextPanel extends StatelessWidget {
  const _ContextPanel({
    required this.value,
    required this.quota,
    required this.onChanged,
    required this.onHide,
  });

  final AiContext value;
  final AiQuota? quota;
  final ValueChanged<AiContext> onChanged;
  final VoidCallback onHide;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final small = Theme.of(context).textTheme.bodySmall;
    return Column(
      key: const Key('ai-context-panel'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // A drag down or a tap folds it; Hide is the labelled way.
        GestureDetector(
          key: const Key('ai-context-handle'),
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onTap: onHide,
          onVerticalDragUpdate: (details) {
            if (details.delta.dy > 0) onHide();
          },
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: cp.borderStrong,
                borderRadius: BorderRadius.circular(CpRadius.bar),
              ),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                l.aiContextTitle.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: small?.copyWith(
                  color: cp.muted,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            IconButton(
              key: const Key('ai-context-hide'),
              tooltip: l.aiHideContext,
              onPressed: onHide,
              style: IconButton.styleFrom(
                backgroundColor: cp.raised,
                foregroundColor: cp.muted,
                fixedSize: const Size.square(32),
                minimumSize: const Size.square(32),
                padding: EdgeInsets.zero,
              ),
              icon: const Icon(Icons.expand_more, size: 20),
            ),
          ],
        ),
        AiContextBar(
          value: value,
          onChanged: onChanged,
          quota: quota,
          leading: [if (quota != null) const AiStyleChip()],
        ),
        if (value.topic == ConversationTopic.myTrading)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, size: 14, color: cp.faint),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.aiPrivacy,
                    key: const Key('ai-privacy'),
                    style: small?.copyWith(color: cp.muted),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 4),
      ],
    );
  }
}

/// One rounded bar (T-175): the context button, the field and Send. Both
/// buttons are 40 dp circles in 48 dp targets; one line of text sits on
/// their centre line, more lines grow the bar and keep them at its foot.
class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.input,
    required this.focus,
    required this.hint,
    required this.enabled,
    required this.panelOpen,
    required this.missing,
    required this.onPanel,
    required this.onFieldTap,
    required this.onSend,
    required this.sending,
    required this.maxLines,
  });

  final TextEditingController input;
  final FocusNode focus;
  final String hint;
  final bool enabled;
  final bool panelOpen;

  /// The context is not enough to ask: a dot on the context button.
  final bool missing;
  final VoidCallback onPanel;
  final VoidCallback onFieldTap;
  final VoidCallback? onSend;
  final bool sending;

  /// Up to five, fewer when the room under a short screen (keyboard up,
  /// large text) holds fewer; the field scrolls past them.
  final int maxLines;

  static const double _slotMin = 48;

  static double _lineHeight(BuildContext context, TextStyle? style) =>
      MediaQuery.textScalerOf(context).scale(style?.fontSize ?? 14) *
      (style?.height ?? 1.2);

  /// The lines of the field that fit in [room] with the lines above the bar;
  /// the context panel scrolls, so it needs none of it.
  static int linesThatFit(
    BuildContext context,
    double room, {
    required bool notice,
    required bool counter,
  }) {
    if (!room.isFinite) return 5;
    final theme = Theme.of(context).textTheme;
    final line = _lineHeight(context, theme.bodyMedium);
    final small = _lineHeight(context, theme.bodySmall);
    final padding = math.max(6, (_slotMin - line) / 2);
    final reserved =
        12 + // the composer's padding
        6 + // the gap above the bar
        3 + // the bar's border
        2 * padding +
        MediaQuery.paddingOf(context).bottom +
        (notice ? 2 * small + 4 : 0) +
        (counter ? small + 2 : 0) +
        small; // a margin for what the estimate leaves out
    return ((room - reserved) / line).floor().clamp(1, 5);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    // The composer's size, as the design (T-175): 14, like its other lines.
    final style = Theme.of(context).textTheme.bodyMedium!;
    final lineHeight = _lineHeight(context, style);
    final padding = math.max(6, (_slotMin - lineHeight) / 2).toDouble();
    final slot = math.max(_slotMin, lineHeight + 2 * padding);
    final focused = focus.hasFocus;
    const none = InputBorder.none;

    Widget tune = const Icon(Icons.tune, size: 20);
    if (missing) {
      tune = Badge(
        key: const Key('ai-context-missing'),
        smallSize: 8,
        backgroundColor: cp.warning,
        child: tune,
      );
    }

    return Container(
      key: const Key('ai-input-bar'),
      decoration: BoxDecoration(
        color: cp.bg,
        borderRadius: BorderRadius.circular(slot / 2),
        border: Border.all(
          color: focused ? cp.primary : cp.borderStrong,
          width: focused ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            height: slot,
            child: Center(
              child: IconButton(
                key: const Key('ai-context-toggle'),
                tooltip: l.aiContextTitle,
                isSelected: panelOpen,
                onPressed: onPanel,
                style: IconButton.styleFrom(
                  backgroundColor: panelOpen
                      ? cp.primary.withValues(alpha: 0.16)
                      : cp.raised,
                  foregroundColor: panelOpen ? cp.primary : cp.muted,
                  fixedSize: const Size.square(40),
                  minimumSize: const Size.square(40),
                  padding: EdgeInsets.zero,
                ),
                icon: tune,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              key: const Key('ai-input'),
              controller: input,
              focusNode: focus,
              enabled: enabled,
              onTap: onFieldTap,
              minLines: 1,
              maxLines: maxLines,
              style: style,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                hintText: hint,
                hintMaxLines: 1,
                filled: false,
                isDense: true,
                counterText: '',
                border: none,
                enabledBorder: none,
                focusedBorder: none,
                disabledBorder: none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: padding,
                ),
              ),
            ),
          ),
          SizedBox(
            height: slot,
            child: Center(
              child: IconButton.filled(
                key: const Key('ai-send'),
                tooltip: l.aiSend,
                onPressed: onSend,
                style: IconButton.styleFrom(
                  backgroundColor: cp.primary,
                  foregroundColor: cp.onPrimary,
                  disabledBackgroundColor: cp.raised,
                  disabledForegroundColor: cp.faint,
                  fixedSize: const Size.square(40),
                  minimumSize: const Size.square(40),
                  padding: EdgeInsets.zero,
                ),
                icon: sending
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    // The glyph leans right: one point back to the centre.
                    : Transform.translate(
                        offset: const Offset(1, 0),
                        child: const Icon(Icons.send, size: 20),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
