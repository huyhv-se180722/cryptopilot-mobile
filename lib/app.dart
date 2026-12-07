import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'core/i18n/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/settings/settings.dart';
import 'core/theme/app_theme.dart';

/// Root widget: v4 theme, Vietnamese or English copy as the Trader chose
/// (D-169, Vietnamese by default), routing by session state.
class CryptoPilotApp extends ConsumerWidget {
  const CryptoPilotApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).productName,
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeMode: ref.watch(themeModeProvider),
      locale: ref.watch(appLocaleProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(appRouterProvider),
      // Dates and times read in the app language, never the device's
      // (D-169, A-43); numbers keep one format in both (decimal_format).
      builder: (context, child) {
        Intl.defaultLocale = Localizations.localeOf(context).languageCode;
        return child ?? const SizedBox.shrink();
      },
    );
  }
}
