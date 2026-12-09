import 'dart:convert';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/session.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/errors/api_failure.dart';
import 'package:cryptopilot_mobile/core/errors/api_problem.dart';
import 'package:cryptopilot_mobile/core/media/media_picker.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/features/account/application/community_profile_controller.dart';
import 'package:cryptopilot_mobile/features/account/data/profile_api.dart';
import 'package:cryptopilot_mobile/features/community/data/community_api.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/community_fakes.dart';
import '../support/fakes.dart';

/// T-171 (PR #3, D-99): "My Page" in the Community bar and Edit profile of
/// one's own member page (the introduction, one https link, the avatar and
/// the banner), as the web's community nav and Edit dialog.
String jwtFor(String sub) {
  String part(Object json) =>
      base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
  return '${part({'alg': 'none'})}.${part({'sub': sub})}.sig';
}

void main() {
  group('tokenSubject', () {
    test('the sub of a JWT', () {
      expect(tokenSubject(jwtFor('u-42')), 'u-42');
    });

    test('nothing from a token that is not a readable JWT', () {
      expect(tokenSubject('access-saved'), isNull);
      expect(tokenSubject('a.%%%.c'), isNull);
      expect(tokenSubject('${jwtFor('x').split('.').first}.e30.s'), isNull);
    });
  });

  group('CommunityProfileController', () {
    late FakeProfileApi profiles;
    late FakeCommunityApi community;
    late FakeMediaPicker picker;
    late ProviderContainer container;

    CommunityProfileController controller() =>
        container.read(communityProfileProvider.notifier);
    CommunityProfileState state() => container.read(communityProfileProvider);

    setUp(() async {
      profiles = FakeProfileApi();
      community = FakeCommunityApi();
      picker = FakeMediaPicker();
      container = ProviderContainer(
        overrides: [
          profileApiProvider.overrideWithValue(profiles),
          communityApiProvider.overrideWithValue(community),
          mediaPickerProvider.overrideWithValue(picker),
        ],
      );
      container.listen(communityProfileProvider, (_, _) {});
      await container.read(communityProfileProvider.notifier).load();
    });

    tearDown(() => container.dispose());

    test('a banner goes up, then the page is saved whole with every '
        'field', () async {
      expect(await controller().pick(ProfileImageSlot.banner), isTrue);
      expect(state().banner.key, 'cryptopilot/profiles/u1/new-1');
      expect(state().banner.localPath, '/tmp/a.png');
      expect(
        community.calls,
        contains('upload cryptopilot/profiles/u1/new-1 /tmp/a.png'),
      );
      expect(
        await controller().save(
          bio: '  Swing trader  ',
          link: 'https://x.com/me',
        ),
        isTrue,
      );
      final sent = profiles.communityUpdates.single;
      expect(sent.bio, 'Swing trader');
      expect(sent.websiteUrl, 'https://x.com/me');
      expect(sent.bannerPublicId, 'cryptopilot/profiles/u1/new-1');
      expect(sent.avatarPublicId, profiles.current.avatarPublicId);
    });

    test('a removed avatar is sent as none; empty text as none', () async {
      controller().remove(ProfileImageSlot.avatar);
      expect(await controller().save(bio: '', link: ''), isTrue);
      final sent = profiles.communityUpdates.single;
      expect(sent.avatarPublicId, isNull);
      expect(sent.bio, isNull);
      expect(sent.websiteUrl, isNull);
    });

    test('a link must be one https address within 200, the bio within '
        '300; nothing is sent otherwise', () async {
      for (final link in ['http://x.com', 'https://a b', 'x.com']) {
        expect(await controller().save(bio: '', link: link), isFalse);
        expect(state().fieldErrors['websiteUrl'], 'MSG01');
      }
      expect(await controller().save(bio: 'a' * 301, link: ''), isFalse);
      expect(state().fieldErrors['bio'], 'MSG01');
      expect(profiles.communityUpdates, isEmpty);
    });

    test('a file over the size the server allows is refused before the '
        'upload (MSG32)', () async {
      profiles.avatarMaxBytes = 500;
      expect(await controller().pick(ProfileImageSlot.avatar), isFalse);
      expect(state().tooLarge[ProfileImageSlot.avatar], 500);
      expect(community.calls, isNot(contains(startsWith('upload'))));
    });

    test("the server's field refusal shows under its field", () async {
      profiles.communityError = const ProblemFailure(
        ApiProblem(
          status: 400,
          code: 'MEDIA_INVALID',
          messageCode: 'MSG32',
          fieldErrors: {'bannerPublicId': 'MSG32'},
        ),
      );
      expect(await controller().save(bio: 'x', link: ''), isFalse);
      expect(state().fieldErrors['bannerPublicId'], 'MSG32');
    });
  });

  group('screens', () {
    late FakeCommunityApi community;
    late FakeProfileApi profiles;

    Future<void> frames(WidgetTester tester) async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> open(
      WidgetTester tester,
      String route, {
      String? sub = 'u-me',
      Brightness brightness = Brightness.light,
      String locale = 'en',
    }) async {
      community = FakeCommunityApi()
        ..members['u-me'] = memberOf('u-me', name: 'Pro Trader', me: true);
      profiles = FakeProfileApi();
      final tokens = FakeAuthTokenApi()
        ..onRefresh = (_) async => Session(
          accessToken: sub == null ? 'access-plain' : jwtFor(sub),
          accessTokenExpiresAt: now.add(const Duration(minutes: 15)),
          refreshToken: 'refresh-next',
          refreshTokenExpiresAt: now.add(const Duration(days: 30)),
          role: UserRole.trader,
        );
      final settings = MemorySettingsStore()
        ..values['theme_mode'] = brightness == Brightness.dark
            ? 'dark'
            : 'light';
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...baseOverrides(
              store: MemoryTokenStore(storedFor('saved')),
              tokens: tokens,
              community: community,
              profile: profiles,
              settings: settings,
              locale: locale,
            ),
            mediaPickerProvider.overrideWithValue(FakeMediaPicker()),
          ],
          retry: (_, _) => null,
          child: const CryptoPilotApp(),
        ),
      );
      await frames(tester);
      ProviderScope.containerOf(
        tester.element(find.byType(CryptoPilotApp)),
      ).read(appRouterProvider).go(route);
      await frames(tester);
    }

    Future<void> unmount(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 31));
    }

    /// Scrolls the form to [key], as a person does, then types [text].
    Future<void> type(WidgetTester tester, String key, String text) async {
      await tester.scrollUntilVisible(
        find.byKey(Key(key)),
        150,
        // The form's list (each text field holds a scrollable of its own).
        scrollable: find
            .descendant(
              of: find.byKey(const Key('edit-profile')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.enterText(find.byKey(Key(key)), text);
    }

    testWidgets('My Page opens the caller\'s member page, the id from the '
        'token', (tester) async {
      await open(tester, '/community');
      await tester.tap(find.byKey(const Key('community-my-page')));
      await frames(tester);
      expect(find.byKey(const Key('member-edit')), findsOneWidget);
      expect(community.calls, contains(startsWith('member u-me')));
      await unmount(tester);
    });

    testWidgets('no My Page when the token says nothing', (tester) async {
      await open(tester, '/community', sub: null);
      expect(find.byKey(const Key('community-my-page')), findsNothing);
      await unmount(tester);
    });

    testWidgets("Edit profile only on one's own page", (tester) async {
      await open(tester, '/community/members/u-7');
      expect(find.byKey(const Key('member-edit')), findsNothing);
      await unmount(tester);
    });

    testWidgets('Edit profile saves the page and goes back to it', (
      tester,
    ) async {
      await open(tester, '/community/members/u-me');
      await tester.tap(find.byKey(const Key('member-edit')));
      await frames(tester);
      expect(find.text('Edit profile'), findsWidgets);
      await type(tester, 'edit-profile-bio', 'I trade the 4h trend.');
      await type(tester, 'edit-profile-link', 'https://x.com/protrader');
      await tester.tap(find.byKey(const Key('edit-profile-save')));
      await frames(tester);
      final sent = profiles.communityUpdates.single;
      expect(sent.bio, 'I trade the 4h trend.');
      expect(sent.websiteUrl, 'https://x.com/protrader');
      expect(find.byKey(const Key('edit-profile')), findsNothing);
      expect(find.byKey(const Key('member-edit')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('a link without https is refused under the field', (
      tester,
    ) async {
      await open(tester, '/profile/community');
      await type(tester, 'edit-profile-link', 'x.com/me');
      await tester.tap(find.byKey(const Key('edit-profile-save')));
      await frames(tester);
      expect(
        find.text('Enter one link starting with https://'),
        findsOneWidget,
      );
      expect(profiles.communityUpdates, isEmpty);
      await unmount(tester);
    });

    for (final locale in ['en', 'vi']) {
      for (final brightness in Brightness.values) {
        testWidgets('Edit profile at 360 dp and 130 % text, $locale, '
            '${brightness.name}: fits, labelled 48 dp targets, readable', (
          tester,
        ) async {
          tester.view
            ..physicalSize = const Size(360 * 3, 760 * 3)
            ..devicePixelRatio = 3;
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
          final handle = tester.ensureSemantics();
          await open(
            tester,
            '/profile/community',
            brightness: brightness,
            locale: locale,
          );
          expect(find.byKey(const Key('edit-profile')), findsOneWidget);
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
          await unmount(tester);
        });
      }
    }
  });
}
