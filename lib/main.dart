import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/settings/settings.dart';
import 'core/widgets/account_button.dart';
import 'features/account/application/own_avatar.dart';
import 'features/ai/presentation/ai_conversations_screen.dart';
import 'features/alerts/application/alerts_controller.dart';
import 'features/alerts/presentation/alert_sheet.dart';
import 'features/market/presentation/pair_actions.dart';
import 'features/notifications/application/notifications_controller.dart';
import 'features/notifications/domain/notification.dart';
import 'features/paper/presentation/trade_entry.dart';
import 'features/watchlist/presentation/watchlist_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The language is read before the first frame (D-169).
  final savedLocale = await readSavedLocale(PreferencesSettingsStore());
  // Third-party notices shown by Account › Open-source licenses; the chart
  // library's attribution is a licence condition (ADR-012 item 7).
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'TradingView Lightweight Charts',
    ], await rootBundle.loadString('assets/chart/LICENSE.txt'));
  });
  // The app font (D-168): SIL Open Font License 1.1 asks for its notice.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Inter',
    ], await rootBundle.loadString('assets/fonts/Inter-OFL.txt'));
  });
  runApp(
    // Failed calls are retried by the user ("Try again"), never silently.
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        savedLocaleProvider.overrideWithValue(savedLocale),
        // Composition root: features meet here, not inside each other.
        pairActionsProvider.overrideWithValue(
          (_, pair) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              WatchToggle(pair: pair),
              const SizedBox(width: 4),
              CreateAlertButton(pair: pair),
              const SizedBox(width: 4),
              TradeDemoButton(pair: pair),
            ],
          ),
        ),
        askAiOnPairProvider.overrideWithValue(askAiOnPair),
        openTradeOnPairProvider.overrideWithValue(openTradeOn),
        ownAvatarUrlProvider.overrideWith(
          (ref) => ref.watch(ownAvatarProvider).value,
        ),
        watchRowActionsProvider.overrideWithValue(
          (l) => [
            WatchRowAction(
              id: 'create-alert',
              label: l.alertCreate,
              run: (context, pair) => openAlertSheetFor(context, pair),
            ),
          ],
        ),
        notificationHooksProvider.overrideWithValue([
          (ref, arrived) {
            if (arrived.type == NotificationType.alert) {
              ref.read(alertsControllerProvider.notifier).triggered();
            }
          },
        ]),
      ],
      child: const CryptoPilotApp(),
    ),
  );
}
