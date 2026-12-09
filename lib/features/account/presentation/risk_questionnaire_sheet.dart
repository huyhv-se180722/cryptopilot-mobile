import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/cp_tokens.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../application/risk_questionnaire_controller.dart';
import '../domain/profile.dart';
import 'profile_labels.dart';

/// The risk questionnaire of SCR-07 (BR-67) in a sheet; returns the
/// suggested profile the Trader selected, which the screen pre-selects
/// without saving it.
Future<RiskProfile?> showRiskQuestionnaire(BuildContext context) =>
    showModalBottomSheet<RiskProfile>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _QuestionnaireSheet(),
    );

class _QuestionnaireSheet extends ConsumerWidget {
  const _QuestionnaireSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(riskQuestionnaireControllerProvider);
    final controller = ref.read(riskQuestionnaireControllerProvider.notifier);
    final questions = state.questions;

    final Widget body;
    final List<Widget> actions;
    if (questions == null) {
      body = state.loadFailure == null
          ? const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Text(failureText(l, state.loadFailure!)),
            );
      actions = [
        if (state.loadFailure != null)
          OutlinedButton(
            onPressed: controller.load,
            child: Text(l.commonRetry),
          ),
      ];
    } else if (state.suggestion case final suggestion?) {
      body = Container(
        key: const Key('risk-suggestion'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cp.primary.withValues(alpha: 0.08),
          border: Border.all(color: cp.primary.withValues(alpha: 0.4)),
          borderRadius: BorderRadius.circular(CpRadius.chip),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.profileSuggestionTitle,
              style: text.bodySmall?.copyWith(color: cp.muted),
            ),
            const SizedBox(height: 4),
            Text(
              riskProfileLabel(l, suggestion.suggestedProfile),
              style: text.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              l.profileSuggestionScores(
                suggestion.capacityScore,
                suggestion.attitudeScore,
              ),
              style: text.bodySmall,
            ),
            const SizedBox(height: 12),
            Text(l.profileSuggestionNote, style: text.bodySmall),
          ],
        ),
      );
      actions = [
        OutlinedButton(
          onPressed: controller.retake,
          child: Text(l.profileQuestionnaireRetake),
        ),
        FilledButton(
          key: const Key('risk-suggestion-use'),
          onPressed: () => Navigator.pop(context, suggestion.suggestedProfile),
          child: Text(l.profileSuggestionUse),
        ),
      ];
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.failure case final failure?)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                failureText(l, failure),
                style: TextStyle(color: cp.negative),
              ),
            ),
          for (final group in QuestionGroup.values) ...[
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Text(
                group == QuestionGroup.capacity
                    ? l.profileGroupCapacity
                    : l.profileGroupAttitude,
                style: text.labelLarge?.copyWith(color: cp.muted),
              ),
            ),
            for (final question in questions.where((q) => q.group == group))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(question.text, style: text.bodyMedium),
                    RadioGroup<String>(
                      groupValue: state.answers[question.code],
                      onChanged: (option) {
                        if (option != null && !state.pending) {
                          controller.answer(question.code, option);
                        }
                      },
                      child: Column(
                        children: [
                          for (final option in question.options)
                            RadioListTile<String>(
                              key: Key(
                                'risk-answer-${question.code}-${option.code}',
                              ),
                              contentPadding: EdgeInsets.zero,
                              value: option.code,
                              title: Text(option.text, style: text.bodySmall),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (!state.complete)
            Text(
              l.profileQuestionnaireAnswerAll,
              style: text.bodySmall?.copyWith(color: cp.muted),
            ),
        ],
      );
      actions = [
        FilledButton(
          key: const Key('risk-questionnaire-submit'),
          onPressed: state.complete && !state.pending
              ? controller.submit
              : null,
          child: state.pending
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l.profileQuestionnaireSubmit),
        ),
      ];
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(
          CpSpace.page,
          0,
          CpSpace.page,
          CpSpace.xl,
        ),
        children: [
          Text(l.profileQuestionnaireTitle, style: text.titleLarge),
          const SizedBox(height: 4),
          Text(
            l.profileQuestionnaireIntro,
            style: text.bodySmall?.copyWith(color: cp.muted),
          ),
          const SizedBox(height: 16),
          body,
          const SizedBox(height: 16),
          for (final action in actions) ...[action, const SizedBox(height: 8)],
        ],
      ),
    );
  }
}
