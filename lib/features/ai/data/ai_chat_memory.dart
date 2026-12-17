import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/settings.dart';

/// What the last MY_TRADING question of a conversation was asked with.
@immutable
class AiChatChoice {
  const AiChatChoice({this.planId, this.performance = false});

  final String? planId;
  final bool performance;

  @override
  bool operator ==(Object other) =>
      other is AiChatChoice &&
      other.planId == planId &&
      other.performance == performance;

  @override
  int get hashCode => Object.hash(planId, performance);
}

final aiChatMemoryProvider = Provider<AiChatMemory>(
  (ref) => AiChatMemory(ref.watch(settingsStoreProvider)),
);

/// The plan (and the performance tick) each MY_TRADING conversation was last
/// asked with, kept on this device (T-176): the backend stores it in the
/// question's context snapshot but returns it with neither the conversation
/// nor its messages, so a reopened chat starts from it. The newest [keep]
/// conversations are kept, under one settings key.
class AiChatMemory {
  AiChatMemory(this._store);

  static const key = 'ai.chatChoices';
  static const keep = 200;

  final SettingsStore _store;

  Future<AiChatChoice?> read(String conversationId) async =>
      (await _all())[conversationId];

  Future<void> remember(String conversationId, AiChatChoice choice) async {
    final all = await _all()
      ..remove(conversationId);
    all[conversationId] = choice;
    while (all.length > keep) {
      all.remove(all.keys.first);
    }
    await _write(all);
  }

  Future<void> forget(String conversationId) async {
    final all = await _all();
    if (all.remove(conversationId) != null) await _write(all);
  }

  /// Oldest first; what cannot be read is left out.
  Future<Map<String, AiChatChoice>> _all() async {
    final all = <String, AiChatChoice>{};
    final text = await _store.read(key);
    if (text == null || text.isEmpty) return all;
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      return all;
    }
    if (json is! Map<String, Object?>) return all;
    for (final MapEntry(key: id, :value) in json.entries) {
      if (value is! Map<String, Object?>) continue;
      final plan = value['planId'];
      final choice = AiChatChoice(
        planId: plan is String && plan.isNotEmpty ? plan : null,
        performance: value['performance'] == true,
      );
      if (choice.planId != null || choice.performance) all[id] = choice;
    }
    return all;
  }

  Future<void> _write(Map<String, AiChatChoice> all) => _store.write(
    key,
    jsonEncode({
      for (final MapEntry(key: id, value: choice) in all.entries)
        id: {'planId': choice.planId, 'performance': choice.performance},
    }),
  );
}
