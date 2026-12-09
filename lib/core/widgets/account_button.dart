import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../i18n/app_localizations.dart';

/// Where the signed-in Trader's own avatar is stored, for the top bar
/// (web `9614a41`); null without one, for a guest or while unknown. Null
/// here: `main.dart` composes it from the account feature, so the screens
/// that show the button need not depend on it.
final ownAvatarUrlProvider = Provider<String?>((ref) => null);

/// The account button of the top bars: the Trader's avatar when there is
/// one, the account icon otherwise; opens Me.
class AccountButton extends ConsumerWidget {
  const AccountButton({super.key});

  static const _size = 28.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final url = ref.watch(ownAvatarUrlProvider);
    const icon = Icon(Icons.account_circle_outlined);
    return IconButton(
      key: const Key('open-account'),
      tooltip: l.navAccount,
      icon: url == null || !url.startsWith('https://')
          ? icon
          : ClipOval(
              key: const Key('own-avatar'),
              child: Image.network(
                url,
                width: _size,
                height: _size,
                fit: BoxFit.cover,
                cacheWidth: (_size * 3).round(),
                errorBuilder: (_, _, _) => icon,
              ),
            ),
      onPressed: () => context.push('/account'),
    );
  }
}
