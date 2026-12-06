import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/widgets/sign_in_prompt.dart';

/// What a guest reads without an account (T-161, the web's `ReaderRoute`):
/// Markets, the community and the Academy, with a strip that offers to sign
/// in. Anything else asks to sign in first. The screens are composed by the
/// router, so the features stay apart.
class GuestShell extends StatefulWidget {
  const GuestShell({
    required this.markets,
    required this.community,
    required this.academy,
    super.key,
  });

  final Widget markets;
  final Widget community;
  final Widget academy;

  @override
  State<GuestShell> createState() => _GuestShellState();
}

class _GuestShellState extends State<GuestShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final tabs = [widget.markets, widget.community, widget.academy];
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          // Only the tab on screen streams prices or animates.
          for (final (i, tab) in tabs.indexed)
            TickerMode(enabled: i == _index, child: tab),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            key: const Key('guest-banner'),
            // On the surface tone the primary link keeps WCAG AA (4.5:1).
            color: cp.surface,
            shape: Border(top: BorderSide(color: cp.border)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 8, 2),
              child: Row(
                children: [
                  Icon(Icons.visibility_outlined, size: 16, color: cp.muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l.guestBanner,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: cp.muted),
                    ),
                  ),
                  TextButton(
                    key: const Key('guest-sign-in'),
                    onPressed: () => context.go(signInPath),
                    child: Text(l.guestSignIn),
                  ),
                ],
              ),
            ),
          ),
          NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (index) => setState(() => _index = index),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.candlestick_chart_outlined),
                selectedIcon: const Icon(Icons.candlestick_chart),
                label: l.navMarkets,
              ),
              NavigationDestination(
                icon: const Icon(Icons.forum_outlined),
                selectedIcon: const Icon(Icons.forum),
                label: l.communityTitle,
              ),
              NavigationDestination(
                icon: const Icon(Icons.school_outlined),
                selectedIcon: const Icon(Icons.school),
                label: l.guestAcademy,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
