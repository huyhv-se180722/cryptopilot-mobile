import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/state/load_after_build.dart';
import '../data/profile_api.dart';
import '../domain/profile.dart';

@immutable
class RiskQuestionnaireState {
  const RiskQuestionnaireState({
    this.questions,
    this.loadFailure,
    this.answers = const {},
    this.pending = false,
    this.suggestion,
    this.failure,
  });

  /// Null until read.
  final List<RiskQuestion>? questions;
  final ApiFailure? loadFailure;

  /// Question code → option code.
  final Map<String, String> answers;
  final bool pending;

  /// The suggested profile; nothing is saved (BR-67).
  final RiskSuggestion? suggestion;
  final ApiFailure? failure;

  bool get complete =>
      (questions ?? const []).isNotEmpty &&
      questions!.every((q) => answers.containsKey(q.code));

  RiskQuestionnaireState copyWith({
    List<RiskQuestion>? questions,
    ApiFailure? loadFailure,
    bool clearLoadFailure = false,
    Map<String, String>? answers,
    bool? pending,
    RiskSuggestion? suggestion,
    bool clearSuggestion = false,
    ApiFailure? failure,
    bool clearFailure = false,
  }) => RiskQuestionnaireState(
    questions: questions ?? this.questions,
    loadFailure: clearLoadFailure ? null : loadFailure ?? this.loadFailure,
    answers: answers ?? this.answers,
    pending: pending ?? this.pending,
    suggestion: clearSuggestion ? null : suggestion ?? this.suggestion,
    failure: clearFailure ? null : failure ?? this.failure,
  );
}

final riskQuestionnaireControllerProvider =
    NotifierProvider.autoDispose<
      RiskQuestionnaireController,
      RiskQuestionnaireState
    >(RiskQuestionnaireController.new);

/// The risk questionnaire of SCR-07 (BR-67): the server scores the answers
/// and suggests a profile; the Trader still chooses and saves it.
class RiskQuestionnaireController extends Notifier<RiskQuestionnaireState> {
  @override
  RiskQuestionnaireState build() {
    ref.loadAfterBuild(load);
    return const RiskQuestionnaireState();
  }

  Future<void> load() async {
    state = state.copyWith(clearLoadFailure: true);
    try {
      final questions = await ref.read(profileApiProvider).questionnaire();
      if (ref.mounted) state = state.copyWith(questions: questions);
    } on ApiFailure catch (failure) {
      if (ref.mounted) state = state.copyWith(loadFailure: failure);
    }
  }

  void answer(String question, String option) =>
      state = state.copyWith(answers: {...state.answers, question: option});

  Future<void> submit() async {
    if (!state.complete || state.pending) return;
    state = state.copyWith(pending: true, clearFailure: true);
    try {
      final suggestion = await ref
          .read(profileApiProvider)
          .suggest(state.answers);
      if (ref.mounted) state = state.copyWith(suggestion: suggestion);
    } on ApiFailure catch (failure) {
      if (ref.mounted) state = state.copyWith(failure: failure);
    } finally {
      if (ref.mounted) state = state.copyWith(pending: false);
    }
  }

  /// Answer again: the answers and the suggestion are cleared.
  void retake() => state = state.copyWith(
    answers: const {},
    clearSuggestion: true,
    clearFailure: true,
  );
}
