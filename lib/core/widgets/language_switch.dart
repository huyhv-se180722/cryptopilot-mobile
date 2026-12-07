import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/app_localizations.dart';
import '../settings/settings.dart';

/// Vietnamese or English for the whole app, as the web's VI / EN switch
/// (D-169): applied at once and remembered on the device. Each language is
/// named in itself, so it can be found in either. [compact] is the VI / EN
/// form for the screens before sign-in.
class LanguageSwitch extends ConsumerWidget {
  const LanguageSwitch({this.compact = false, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final current = ref.watch(appLocaleProvider).languageCode;
    return Semantics(
      container: true,
      label: l.accountLanguage,
      child: SegmentedButton<String>(
        key: const Key('language-switch'),
        showSelectedIcon: false,
        // The short form keeps 48 dp targets (no compact density).
        style: compact
            ? SegmentedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
              )
            : null,
        segments: [
          ButtonSegment(
            value: 'vi',
            tooltip: compact ? 'Tiếng Việt' : null,
            label: Text(
              compact ? 'VI' : 'Tiếng Việt',
              key: const Key('language-vi'),
            ),
          ),
          ButtonSegment(
            value: 'en',
            tooltip: compact ? 'English' : null,
            label: Text(
              compact ? 'EN' : 'English',
              key: const Key('language-en'),
            ),
          ),
        ],
        selected: {current},
        onSelectionChanged: (selection) => ref
            .read(appLocaleProvider.notifier)
            .select(Locale(selection.single)),
      ),
    );
  }
}
