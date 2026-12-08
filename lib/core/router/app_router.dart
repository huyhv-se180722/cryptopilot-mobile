import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/community/application/member_controllers.dart';
import '../../features/community/presentation/community_screen.dart';
import '../../features/community/presentation/composer_screen.dart';
import '../../features/community/presentation/member_screen.dart';
import '../../features/community/presentation/post_screen.dart';
import '../../features/community/presentation/reading_screens.dart';
import '../../features/ai/application/ai_chat_controller.dart';
import '../../features/ai/application/ai_context.dart';
import '../../features/ai/domain/ai.dart';
import '../../features/ai/presentation/ai_chat_screen.dart';
import '../../features/ai/presentation/ai_conversations_screen.dart';
import '../../features/journal/presentation/journal_entry_screen.dart';
import '../../features/journal/presentation/journal_view.dart';
import '../../features/journal/presentation/manual_trade_screen.dart';
import '../../features/journal/presentation/performance_screen.dart';
import '../../features/journal/presentation/plan_journal_link.dart';
import '../../features/plans/presentation/plan_detail_screen.dart';
import '../../features/plans/presentation/plan_form_screen.dart';
import '../../features/plans/presentation/plans_screen.dart';
import '../../features/academy/presentation/academy_screen.dart';
import '../../features/academy/presentation/glossary_screen.dart';
import '../../features/academy/presentation/lesson_screen.dart';
import '../../features/account/presentation/account_screen.dart';
import '../../features/account/presentation/community_profile_screen.dart';
import '../../features/account/presentation/profile_screen.dart';
import '../../features/alerts/presentation/alerts_screen.dart';
import '../../features/analysis/presentation/analysis_screen.dart';
import '../../features/chart/presentation/chart_screen.dart';
import '../../features/auth/presentation/admin_notice_screen.dart';
import '../../features/auth/presentation/change_password_form.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/reset_password_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/market/domain/candle.dart';
import '../../features/market/domain/market.dart';
import '../../features/market/presentation/markets_screen.dart';
import '../../features/news/presentation/news_article_screen.dart';
import '../../features/news/presentation/news_screen.dart';
import '../../features/notifications/presentation/notification_bell.dart';
import '../../features/paper/presentation/assets_screen.dart';
import '../../features/paper/presentation/history_screen.dart';
import '../../features/paper/presentation/pnl_screen.dart';
import '../../features/paper/presentation/trade_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/shell/presentation/guest_shell.dart';
import '../../features/shell/presentation/home_shell.dart';
import '../../features/subscription/domain/billing.dart';
import '../../features/subscription/presentation/billing_routes.dart';
import '../../features/subscription/presentation/payment_history_screen.dart';
import '../../features/subscription/presentation/payment_result_screen.dart';
import '../../features/subscription/presentation/payment_screen.dart';
import '../../features/subscription/presentation/subscription_screen.dart';
import '../../features/watchlist/presentation/watchlist_view.dart';
import '../auth/session.dart';
import '../auth/session_controller.dart';
import 'splash_screen.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';

  /// SCR-02 (T-156), pushed from SCR-04.
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const adminNotice = '/admin-notice';

  /// The pages a guest reads without an account (T-161): Markets, the
  /// community and the Academy, opened from SCR-04.
  static const guest = '/guest';
  static const home = '/home';
  static const markets = '/markets';
  static const alerts = '/alerts';
  static const trade = '/trade';
  static const plans = '/plans';
  static const assets = '/assets';
  static const assetsHistory = '/assets/history';
  static const account = '/account';

  /// SCR-07 Profile and security (T-156), pushed from the account screen
  /// and the AI style chip.
  static const profile = '/profile';
  static const notifications = '/notifications';

  /// The Academy (D-155), pushed from Home and the account screen.
  static const academy = '/academy';
  static const academyGlossary = '/academy/glossary';
  static const academyLesson = '/academy/lesson/:slug';

  /// SCR-29 (T-126), pushed from Home and from Ask AI on SCR-10/11.
  static const ai = '/ai';
  static const aiNew = '/ai/new';
  static const aiChat = '/ai/c/:id';

  /// SCR-24 and SCR-25 (A-64, T-133), pushed over the tabs.
  static const community = '/community';
  static const communityNew = '/community/new';
  static const communityEdit = '/community/:postId/edit';
  static const communityPost = '/community/:postId';

  /// SCR-28 (T-159, D-129), pushed over the tabs; `?coin=` a coin's news.
  static const news = '/news';
  static const newsArticle = '/news/:id';

  /// SCR-18 and SCR-21 (T-091), pushed over the tabs.
  /// SCR-17 (T-157): a new plan, `?symbol=` and `?market=futures` when
  /// opened from a pair, and the edit of a DRAFT. Before [plan] so `new`
  /// is no plan id.
  static const planNew = '/plan/new';
  static const planEdit = '/plan/:id/edit';
  static const plan = '/plan/:id';

  /// SCR-22 (T-158): a manual trade recorded or edited; before
  /// [journalEntry] so `new` is no trade id.
  static const journalNew = '/journal/new';
  static const journalEdit = '/journal/:id/edit';
  static const journalEntry = '/journal/:id';

  /// SCR-23 (T-158), pushed from Home and the journal.
  static const performance = '/performance';

  /// SCR-10 (spot) and SCR-11 (futures).
  static const analysis = '/analysis/:market/:symbol';

  /// The Chart screen with the drawing tools (T-153); `?tf=` the timeframe.
  static const chart = '/chart/:market/:symbol';
}

const _publicRoutes = {
  Routes.login,
  Routes.register,
  Routes.forgotPassword,
  Routes.resetPassword,
};

/// What a guest reads (T-161, the web's `ReaderRoute`): the community and
/// the Academy, which the backend serves without a session, and the guest
/// pages (Markets among them). Writing, the Saved / My posts / Following
/// tabs, news, analysis, alerts, plans and the paper exchange stay a
/// Trader's.
final _readerRoutes = [
  RegExp(r'^/guest$'),
  RegExp(r'^/community$'),
  RegExp(r'^/community/(topics|articles|rules)$'),
  RegExp(r'^/community/members/[^/]+(/(followers|following))?$'),
  // A post; `new` and `blocks` are a Trader's pages, not posts.
  RegExp(r'^/community/(?!new$|blocks$|members$)[^/]+$'),
  RegExp(r'^/academy$'),
  RegExp(r'^/academy/glossary$'),
  RegExp(r'^/academy/lesson/[^/]+$'),
];

bool _readable(String location) =>
    _readerRoutes.any((route) => route.hasMatch(location));

/// Where the session state sends [location], or `null` to stay.
@visibleForTesting
String? redirectFor(SessionState session, String location) {
  switch (session) {
    case SessionRestoring() || SessionUnavailable():
      return location == Routes.splash ? null : Routes.splash;
    case SignedOut():
      return _publicRoutes.contains(location) || _readable(location)
          ? null
          : Routes.login;
    case SignedIn(role: UserRole.admin):
      return location == Routes.adminNotice ? null : Routes.adminNotice;
    case SignedIn(role: UserRole.trader):
      if (location == Routes.resetPassword) return null;
      final outside =
          location == Routes.splash ||
          location == Routes.adminNotice ||
          location == Routes.guest ||
          _publicRoutes.contains(location);
      return outside ? Routes.home : null;
  }
}

Market? _marketOf(GoRouterState state) => Market.values
    .where((market) => market.path == state.pathParameters['market'])
    .firstOrNull;

final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ValueNotifier<SessionState>(
    ref.read(sessionControllerProvider),
  );
  ref
    ..listen(sessionControllerProvider, (_, next) => session.value = next)
    ..onDispose(session.dispose);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: session,
    redirect: (_, state) => redirectFor(session.value, state.matchedLocation),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: Routes.forgotPassword,
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: Routes.resetPassword,
        builder: (_, state) =>
            ResetPasswordScreen(token: state.uri.queryParameters['token']),
      ),
      GoRoute(
        path: Routes.adminNotice,
        builder: (_, _) => const AdminNoticeScreen(),
      ),
      // The guest pages (T-161); features meet here.
      GoRoute(
        path: Routes.guest,
        builder: (_, _) => const GuestShell(
          markets: MarketsScreen(guest: true),
          community: CommunityScreen(),
          academy: AcademyScreen(),
        ),
      ),
      GoRoute(path: Routes.account, builder: (_, _) => const AccountScreen()),
      // Features meet here: the Security tab is the auth feature's.
      GoRoute(
        path: Routes.profile,
        builder: (_, _) => const ProfileScreen(security: ChangePasswordForm()),
      ),
      // Edit profile of the member page (D-99), opened from that page.
      GoRoute(
        path: communityProfileLocation,
        builder: (_, _) => const CommunityProfileScreen(),
      ),
      // SCR-13 is pushed from Markets and Home, not a tab (D-142).
      GoRoute(path: Routes.alerts, builder: (_, _) => const AlertsScreen()),
      GoRoute(
        path: Routes.notifications,
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(
        path: Routes.assetsHistory,
        builder: (_, _) => const HistoryScreen(),
      ),
      // The demo PnL page (T-161, the web's /trade/pnl), signed in only.
      GoRoute(path: '/assets/pnl', builder: (_, _) => const PnlScreen()),
      GoRoute(path: Routes.academy, builder: (_, _) => const AcademyScreen()),
      GoRoute(
        path: Routes.academyGlossary,
        builder: (_, _) => const GlossaryScreen(),
      ),
      GoRoute(
        path: Routes.academyLesson,
        builder: (_, state) =>
            LessonScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(
        path: Routes.planNew,
        builder: (_, state) => PlanFormScreen(
          target: (
            planId: null,
            symbol: state.uri.queryParameters['symbol']?.toUpperCase(),
            market: state.uri.queryParameters['market'] == 'futures'
                ? Market.futures
                : null,
          ),
        ),
      ),
      GoRoute(
        path: Routes.planEdit,
        builder: (_, state) => PlanFormScreen(
          target: (
            planId: state.pathParameters['id']!,
            symbol: null,
            market: null,
          ),
        ),
      ),
      GoRoute(
        path: Routes.plan,
        builder: (_, state) => PlanDetailScreen(
          id: state.pathParameters['id']!,
          // Features meet here: Ask AI (SCR-29) and the journal entry
          // (SCR-21) of the plan.
          extraActions: (plan) => [AskAiOnPlanButton(plan: plan.summary)],
          journalLink: (plan) => PlanJournalLink(
            journalKey: (
              planId: plan.id,
              pairId: plan.pairId,
              market: plan.market,
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.journalNew,
        builder: (_, _) => const ManualTradeScreen(),
      ),
      GoRoute(
        path: Routes.journalEdit,
        builder: (_, state) =>
            ManualTradeScreen(id: state.pathParameters['id']),
      ),
      GoRoute(
        path: Routes.journalEntry,
        builder: (_, state) =>
            JournalEntryScreen(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.performance,
        builder: (_, _) => const PerformanceScreen(),
      ),
      GoRoute(
        path: Routes.community,
        builder: (_, state) =>
            CommunityScreen(coin: state.uri.queryParameters['coin']),
      ),
      // Topics, Articles and the rules (D-99, T-161), before the post's path.
      GoRoute(
        path: CommunityPages.topics,
        builder: (_, _) => const TopicsScreen(),
      ),
      GoRoute(
        path: CommunityPages.articles,
        builder: (_, _) => const ArticlesScreen(),
      ),
      GoRoute(
        path: CommunityPages.rules,
        builder: (_, _) => const RulesScreen(),
      ),
      // Member pages and people (A-66, T-136), before the post's path.
      GoRoute(
        path: '/community/blocks',
        builder: (_, _) =>
            const PeopleScreen(memberId: '', list: MemberList.blocked),
      ),
      GoRoute(
        path: '/community/members/:memberId',
        builder: (_, state) =>
            MemberScreen(id: state.pathParameters['memberId']!),
      ),
      GoRoute(
        path: '/community/members/:memberId/followers',
        builder: (_, state) => PeopleScreen(
          memberId: state.pathParameters['memberId']!,
          list: MemberList.followers,
        ),
      ),
      GoRoute(
        path: '/community/members/:memberId/following',
        builder: (_, state) => PeopleScreen(
          memberId: state.pathParameters['memberId']!,
          list: MemberList.following,
        ),
      ),
      // SCR-26 (A-66, T-135), before the post's own path.
      GoRoute(
        path: Routes.communityNew,
        builder: (_, _) => const ComposerScreen(),
      ),
      GoRoute(
        path: Routes.communityEdit,
        builder: (_, state) =>
            ComposerScreen(postId: state.pathParameters['postId']),
      ),
      GoRoute(
        path: Routes.communityPost,
        builder: (_, state) => PostScreen(id: state.pathParameters['postId']!),
      ),
      GoRoute(
        path: Routes.news,
        builder: (_, state) =>
            NewsScreen(coin: state.uri.queryParameters['coin']),
      ),
      GoRoute(
        path: Routes.newsArticle,
        builder: (_, state) =>
            NewsArticleScreen(id: state.pathParameters['id']!),
      ),
      // SCR-30…32 (T-160), pushed over the tabs.
      GoRoute(
        path: BillingRoutes.plans,
        builder: (_, _) => const SubscriptionScreen(),
      ),
      GoRoute(
        path: BillingRoutes.history,
        builder: (_, _) => const PaymentHistoryScreen(),
      ),
      GoRoute(
        path: BillingRoutes.payment,
        // The created order travels as `extra`; a page rebuilt without it
        // has nothing to pay and shows the plans instead.
        builder: (_, state) => switch (state.extra) {
          final CreatedOrder created => PaymentScreen(created: created),
          _ => const SubscriptionScreen(),
        },
      ),
      GoRoute(
        path: BillingRoutes.result,
        builder: (_, state) => PaymentResultScreen(
          back: paymentReturnFrom(state.uri.queryParameters),
        ),
      ),
      GoRoute(
        path: Routes.ai,
        builder: (_, _) => const AiConversationsScreen(),
      ),
      GoRoute(
        path: Routes.aiNew,
        builder: (_, state) => AiChatScreen(
          args: AiChatArgs.fresh(switch (state.extra) {
            // Ask AI on SCR-18 carries the plan itself.
            final AiContext seed => seed,
            _ => AiContext.fromQuery(state.uri.queryParameters),
          }),
        ),
      ),
      GoRoute(
        path: Routes.aiChat,
        builder: (_, state) => switch (state.extra) {
          final AiConversation conversation => AiChatScreen(
            args: AiChatArgs.existing(conversation),
          ),
          _ => AiChatLookup(id: state.pathParameters['id']!),
        },
      ),
      // Pushed over the tabs from a row of Markets, Watchlist or Home.
      GoRoute(
        path: Routes.analysis,
        redirect: (_, state) =>
            _marketOf(state) == null ? Routes.markets : null,
        builder: (_, state) => AnalysisScreen(
          market: _marketOf(state)!,
          symbol: state.pathParameters['symbol']!,
        ),
      ),
      GoRoute(
        path: Routes.chart,
        redirect: (_, state) =>
            _marketOf(state) == null ? Routes.markets : null,
        builder: (_, state) => ChartScreen(
          market: _marketOf(state)!,
          symbol: state.pathParameters['symbol']!,
          timeframe:
              ChartTimeframe.fromWire(state.uri.queryParameters['tf']) ??
              ChartTimeframe.h1,
        ),
      ),
      StatefulShellRoute.indexedStack(
        // A notification pushed while a tab is shown appears as a banner.
        builder: (_, _, shell) =>
            NotificationBanner(child: HomeShell(navigationShell: shell)),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.markets,
                builder: (_, _) => const MarketsScreen(
                  watchlist: WatchlistView(),
                  actions: [NotificationBell()],
                ),
              ),
            ],
          ),
          // The paper exchange (D-154).
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.trade,
                // `?market=futures` (a FUTURES notification) or `spot`
                // picks the side once; a new request builds it again.
                builder: (_, state) {
                  final market = state.uri.queryParameters['market'];
                  return TradeScreen(
                    key: ValueKey(market),
                    requestFutures: switch (market) {
                      'futures' => true,
                      'spot' => false,
                      _ => null,
                    },
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.plans,
                // The journal (SCR-20) is the Plans tab's fourth part
                // (D-154), composed here so the features stay apart.
                builder: (_, state) {
                  final tab = state.uri.queryParameters['tab'];
                  return PlansScreen(
                    // A new tab request builds the tabs again on it.
                    key: ValueKey(tab),
                    initialTab: tab,
                    journal: const JournalView(),
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.assets,
                builder: (_, _) => const AssetsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
