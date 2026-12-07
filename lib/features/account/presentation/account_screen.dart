import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/errors/message_text.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/settings/settings.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/widgets/language_switch.dart';
import '../../community/domain/community.dart' show Author;
import '../../community/presentation/community_widgets.dart' show MemberAvatar;
import '../../paper/application/trade_controller.dart';
import '../../subscription/application/billing_controllers.dart';
import '../../subscription/domain/billing.dart';
import '../application/account_controller.dart';
import '../domain/profile.dart';

/// The account screen of A-59 (PENDING): who is signed in, the way into
/// SCR-07 Profile and security (T-156), the e-mail and push switches of the
/// SCR-07 Notifications tab, the plan held and the way to SCR-30 (the
/// SCR-07 Subscription tab, T-160), appearance, the disclaimer and Log out. The profile and its saving are
/// [AccountController]'s.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  Future<void> _save(Profile next) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final failure = await ref
        .read(accountControllerProvider.notifier)
        .saveNotifications(next);
    messenger.showSnackBar(
      SnackBar(
        content: Text(failure == null ? l.msg14 : failureText(l, failure)),
      ),
    );
  }

  Future<void> _signOut() async {
    final l = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.accountSignOutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.accountSignOut),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(accountControllerProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final state = ref.watch(accountControllerProvider);
    final profile = state.profile;
    final themeMode = ref.watch(themeModeProvider);
    final plan = ref.watch(currentSubscriptionProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.accountTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (profile != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: MemberAvatar(
                author: Author(
                  userId: '',
                  displayName: profile.displayName,
                  avatarUrl: profile.avatarUrl,
                ),
                size: 40,
              ),
              title: Text(profile.displayName, style: text.titleMedium),
              subtitle: Text(profile.email),
            )
          else if (state.loadFailure case final failure?)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(failureText(l, failure)),
              trailing: TextButton(
                onPressed: ref.read(accountControllerProvider.notifier).load,
                child: Text(l.commonRetry),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          ListTile(
            key: const Key('open-profile'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.person_outline),
            title: Text(l.accountProfileLink),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await context.push('/profile');
              // The name may have changed there.
              if (mounted) {
                unawaited(ref.read(accountControllerProvider.notifier).load());
              }
            },
          ),
          ListTile(
            key: const Key('open-subscription'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.workspace_premium_outlined),
            title: Text(l.accountSubscriptionLink),
            subtitle: plan == null
                ? null
                : Text(
                    plan.tier == PlanTier.free || plan.endAt == null
                        ? l.accountSubscriptionFree
                        : l.accountSubscriptionUntil(
                            plan.packageName ?? plan.tier.wire,
                            DateFormat(
                              'd MMM yyyy',
                            ).format(plan.endAt!.toLocal()),
                          ),
                    key: const Key('account-plan'),
                  ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/subscription'),
          ),
          const SizedBox(height: 16),
          _Section(title: l.accountNotifications),
          Text(l.accountNotificationsHint, style: text.bodySmall),
          SwitchListTile(
            key: const Key('notify-email'),
            contentPadding: EdgeInsets.zero,
            title: Text(l.accountNotifyEmail),
            value: profile?.notifyEmail ?? false,
            onChanged: profile == null || state.saving
                ? null
                : (value) => _save(profile.copyWith(notifyEmail: value)),
          ),
          SwitchListTile(
            key: const Key('notify-push'),
            contentPadding: EdgeInsets.zero,
            title: Text(l.accountNotifyPush),
            value: profile?.notifyPush ?? false,
            onChanged: profile == null || state.saving
                ? null
                : (value) => _save(profile.copyWith(notifyPush: value)),
          ),
          const SizedBox(height: 16),
          _Section(title: l.accountAppearance),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l.themeSystem),
              ),
              ButtonSegment(value: ThemeMode.light, label: Text(l.themeLight)),
              ButtonSegment(value: ThemeMode.dark, label: Text(l.themeDark)),
            ],
            selected: {themeMode},
            onSelectionChanged: (selection) =>
                ref.read(themeModeProvider.notifier).select(selection.first),
          ),
          const SizedBox(height: 16),
          // Beside the theme, as the web's VI / EN switch (D-169).
          _Section(title: l.accountLanguage),
          const SizedBox(height: 8),
          const LanguageSwitch(),
          const SizedBox(height: 16),
          // Each group under its own heading (T-151, inventory k02).
          _Section(title: l.accountDemoTrading),
          SwitchListTile(
            key: const Key('confirm-orders'),
            contentPadding: EdgeInsets.zero,
            title: Text(l.accountConfirmOrders),
            value: ref.watch(confirmOrdersProvider),
            onChanged: (value) =>
                ref.read(confirmOrdersProvider.notifier).set(value),
          ),
          const SizedBox(height: 8),
          _Section(title: l.accountLearnShare),
          ListTile(
            key: const Key('open-academy'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.school_outlined),
            title: Text(l.accountAcademy),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/academy'),
          ),
          ListTile(
            key: const Key('open-news'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.newspaper_outlined),
            title: Text(l.accountNews),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/news'),
          ),
          ListTile(
            key: const Key('open-community'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.forum_outlined),
            title: Text(l.communityTitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/community'),
          ),
          const SizedBox(height: 16),
          _Section(title: l.accountAbout),
          const SizedBox(height: 8),
          Text(
            l.msg42,
            style: text.bodySmall?.copyWith(color: context.cp.muted),
          ),
          ListTile(
            key: const Key('open-licences'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined),
            title: Text(l.accountLicences),
            trailing: const Icon(Icons.chevron_right),
            // Third-party notices, e.g. TradingView Lightweight Charts
            // (ADR-012 item 7).
            onTap: () => showLicensePage(
              context: context,
              applicationName: l.productName,
            ),
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            key: const Key('sign-out'),
            onPressed: _signOut,
            icon: const Icon(Icons.logout),
            label: Text(l.accountSignOut),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title.toUpperCase(),
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      color: context.cp.muted,
      letterSpacing: 0.8,
    ),
  );
}
