// T-165: the avatar of the Profile tab (UC-06, SRS 3.2.5, D-99; web
// `08d337b`, `9614a41`) against ProfileController `/api/v1/me` on backend
// `origin/develop` `0631362b`: `POST /me/profile-images/upload-signature`,
// `PUT /me/community-profile`, `GET /me/profile` (avatar fields).
import 'dart:async';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/session.dart';
import 'package:cryptopilot_mobile/core/auth/session_controller.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/errors/api_failure.dart';
import 'package:cryptopilot_mobile/core/i18n/app_localizations.dart';
import 'package:cryptopilot_mobile/core/json/json_read.dart';
import 'package:cryptopilot_mobile/core/media/media_picker.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/core/widgets/account_button.dart';
import 'package:cryptopilot_mobile/features/account/application/own_avatar.dart';
import 'package:cryptopilot_mobile/features/account/application/profile_controller.dart';
import 'package:cryptopilot_mobile/features/account/data/profile_api.dart';
import 'package:cryptopilot_mobile/features/account/domain/profile.dart';
import 'package:cryptopilot_mobile/features/community/domain/community.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/chart_fakes.dart';
import '../support/community_fakes.dart';
import '../support/contract.dart';
import '../support/fakes.dart';

Map<String, Object?> _form({
  String url = 'https://api.cloudinary.com/v1_1/cp/image/upload',
  Object? maxBytes = 2097152,
}) => {
  'uploadUrl': url,
  'apiKey': 'key',
  'timestamp': 1765000000,
  'signature': 'sig',
  'publicId': 'cryptopilot/profiles/u1/abc',
  'allowedFormats': ['jpg', 'png', 'webp'],
  'maxBytes': maxBytes,
};

const _held = Profile(
  email: 'trader@cryptopilot.invalid',
  displayName: 'Pro Trader',
  notifyEmail: true,
  notifyPush: false,
  riskProfile: RiskProfile.balanced,
  bio: 'Swing trader',
  websiteUrl: 'https://example.invalid',
  bannerPublicId: 'cryptopilot/profiles/u1/banner',
  avatarPublicId: 'cryptopilot/profiles/u1/old',
  avatarUrl: 'https://res.cloudinary.com/cp/image/upload/old.png',
);

void main() {
  group('contract', () {
    late Contract c;

    setUp(() => c = Contract());

    test('the avatar form: posted with no body, signed with overwrite '
        'false; an http address or no size is refused', () async {
      late UploadForm form;
      expectRequest(
        await c.sent(
          () async => form = await DioProfileApi(c.dio).avatarForm(),
          body: _form(),
        ),
        'POST',
        'me/profile-images/upload-signature',
      );
      expect(form.publicId, 'cryptopilot/profiles/u1/abc');
      expect(form.allowedFormats, ['jpg', 'png', 'webp']);
      expect(form.overwrite, isFalse);
      expect(form.kind, MediaKind.image);
      expect(form.maxBytes, 2097152);
      await c.rejected(
        DioProfileApi(c.dio).avatarForm,
        body: _form(url: 'http://cloudinary.invalid/upload'),
      );
      await c.rejected(
        DioProfileApi(c.dio).avatarForm,
        body: _form(maxBytes: 0),
      );
      await c.refused(
        DioProfileApi(c.dio).avatarForm,
        status: 503,
        code: 'MEDIA_STORAGE_UNAVAILABLE',
        messageCode: 'MSG43',
      );
    });

    test('the member page save sends every field, the removed avatar as '
        'null; MSG32 is kept', () async {
      expectRequest(
        await c.sent(
          () => DioProfileApi(c.dio).saveCommunityProfile(
            CommunityProfileUpdate.withAvatar(_held, null),
          ),
          body: {'messageCode': 'MSG14'},
        ),
        'PUT',
        'me/community-profile',
        data: {
          'bio': 'Swing trader',
          'websiteUrl': 'https://example.invalid',
          'avatarPublicId': null,
          'bannerPublicId': 'cryptopilot/profiles/u1/banner',
        },
      );
      await c.refused(
        () => DioProfileApi(
          c.dio,
        ).saveCommunityProfile(CommunityProfileUpdate.withAvatar(_held, 'x')),
        status: 400,
        code: 'VALIDATION_FAILED',
        messageCode: 'MSG32',
      );
    });

    test('the profile reads the avatar and the member page fields', () {
      final profile = decodeProfile({
        'email': 'a@example.invalid',
        'displayName': 'An',
        'avatarUrl': 'https://res.cloudinary.com/cp/image/upload/a.png',
        'defaultCapital': null,
        'defaultRiskPercent': null,
        'tradingStyle': null,
        'riskProfile': 'CONSERVATIVE',
        'notifyEmail': true,
        'notifyPush': false,
        'bio': null,
        'websiteUrl': null,
        'bannerUrl': null,
        'avatarPublicId': 'cryptopilot/profiles/u1/a',
        'bannerPublicId': null,
      });
      expect(profile.avatarPublicId, 'cryptopilot/profiles/u1/a');
      expect(profile.hasAvatar, isTrue);
      expect(profile.copyWith(notifyPush: true).avatarUrl, profile.avatarUrl);
      expect(
        () => decodeProfile({
          'email': 'a@example.invalid',
          'displayName': 'An',
          'riskProfile': 'CONSERVATIVE',
          'notifyEmail': true,
          'notifyPush': false,
          'avatarUrl': 42,
        }),
        throwsA(isA<DecodeException>()),
      );
    });
  });

  group('ProfileController', () {
    late FakeProfileApi profile;
    late FakeCommunityApi community;
    late FakeMediaPicker picker;
    late ProviderContainer container;

    Future<void> start(WidgetTester tester) async {
      profile = FakeProfileApi()..current = _held;
      community = FakeCommunityApi();
      picker = FakeMediaPicker()
        ..nextImages = const [
          PickedFile(path: '/tmp/me.png', name: 'me.png', size: 1000),
        ];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...baseOverrides(
              store: MemoryTokenStore(storedFor('saved')),
              tokens: FakeAuthTokenApi(),
              profile: profile,
              community: community,
            ),
            mediaPickerProvider.overrideWithValue(picker),
          ],
          retry: (_, _) => null,
          child: Consumer(
            builder: (context, ref, _) {
              ref.watch(profileControllerProvider);
              return const SizedBox();
            },
          ),
        ),
      );
      container = ProviderScope.containerOf(
        tester.element(find.byType(Consumer)),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump();
      }
    }

    ProfileController ctl() =>
        container.read(profileControllerProvider.notifier);
    ProfileState state() => container.read(profileControllerProvider);

    testWidgets('a picked image is uploaded with its progress and saved at '
        'once; the bio, link and banner go back unchanged', (tester) async {
      await start(tester);
      final progress = <double?>[];
      container.listen(
        profileControllerProvider.select((s) => s.avatarProgress),
        (_, next) => progress.add(next),
      );
      expect(await ctl().uploadAvatar(), isTrue);
      expect(picker.limits, [1]);
      expect(community.calls, [
        'upload cryptopilot/profiles/u1/new-1 /tmp/me.png',
      ]);
      expect(progress, containsAllInOrder([0.0, 0.5, 1.0, null]));
      final sent = profile.communityUpdates.single;
      expect(sent.avatarPublicId, 'cryptopilot/profiles/u1/new-1');
      expect(sent.bio, 'Swing trader');
      expect(sent.websiteUrl, 'https://example.invalid');
      expect(sent.bannerPublicId, 'cryptopilot/profiles/u1/banner');
      expect(state().profile!.avatarPublicId, 'cryptopilot/profiles/u1/new-1');
      expect(state().avatarBusy, isFalse);
    });

    testWidgets('over the size the server gives: MSG32, nothing uploaded or '
        'saved; a cancelled pick does nothing', (tester) async {
      await start(tester);
      profile.avatarMaxBytes = 500;
      expect(await ctl().uploadAvatar(), isFalse);
      expect(state().avatarTooLarge, 500);
      expect(community.calls, isEmpty);
      expect(profile.communityUpdates, isEmpty);

      picker.nextImages = const [];
      expect(await ctl().uploadAvatar(), isFalse);
      expect(profile.avatarForms, 1);
    });

    testWidgets('a file the storage refuses shows MSG32; a refused save keeps '
        'its failure; removing sends no avatar', (tester) async {
      await start(tester);
      community.refusePaths.add('/tmp/me.png');
      expect(await ctl().uploadAvatar(), isFalse);
      expect(state().avatarTooLarge, 2 * 1024 * 1024);
      expect(profile.communityUpdates, isEmpty);

      community.refusePaths.clear();
      profile.communityError = const NetworkFailure(timeout: true);
      expect(await ctl().uploadAvatar(), isFalse);
      expect(state().avatarFailure, isA<NetworkFailure>());
      expect(state().avatarTooLarge, isNull);

      profile.communityError = null;
      expect(await ctl().removeAvatar(), isTrue);
      expect(profile.communityUpdates.last.avatarPublicId, isNull);
      expect(profile.communityUpdates.last.bio, 'Swing trader');
      expect(state().profile!.hasAvatar, isFalse);
      expect(state().avatarFailure, isNull);
    });
  });

  group('own avatar', () {
    test('read for a Trader; none for an administrator or a guest', () async {
      final profile = FakeProfileApi()..current = _held;
      Future<String?> read(SessionState session) async {
        final container = ProviderContainer(
          overrides: [
            ...baseOverrides(
              store: MemoryTokenStore(storedFor('saved')),
              tokens: FakeAuthTokenApi(),
              profile: profile,
            ),
            sessionControllerProvider.overrideWith(
              () => _FixedSession(session),
            ),
          ],
        );
        addTearDown(container.dispose);
        return container.read(ownAvatarProvider.future);
      }

      expect(
        await read(const SignedIn(UserRole.trader)),
        'https://res.cloudinary.com/cp/image/upload/old.png',
      );
      expect(await read(const SignedIn(UserRole.admin)), isNull);
      expect(await read(const SignedOut()), isNull);
      profile.loadError = const NetworkFailure(timeout: true);
      expect(await read(const SignedIn(UserRole.trader)), isNull);
    });

    testWidgets('the account button shows the avatar when there is one, the '
        'icon otherwise', (tester) async {
      Future<void> pumpButton(String? url) => tester.pumpWidget(
        ProviderScope(
          overrides: [ownAvatarUrlProvider.overrideWithValue(url)],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: AccountButton()),
          ),
        ),
      );
      await pumpButton(null);
      expect(find.byKey(const Key('own-avatar')), findsNothing);
      expect(find.byIcon(Icons.account_circle_outlined), findsOneWidget);
      await pumpButton('https://res.cloudinary.com/cp/image/upload/old.png');
      expect(find.byKey(const Key('own-avatar')), findsOneWidget);
      await pumpButton('http://insecure.invalid/a.png');
      expect(find.byKey(const Key('own-avatar')), findsNothing);
    });
  });

  group('SCR-07 Profile tab', () {
    Future<FakeProfileApi> open(
      WidgetTester tester, {
      Brightness brightness = Brightness.light,
      Profile held = _held,
    }) async {
      tester.view.physicalSize = const Size(360, 800) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final profile = FakeProfileApi()..current = held;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            ...baseOverrides(
              store: MemoryTokenStore(storedFor('saved')),
              tokens: FakeAuthTokenApi(),
              profile: profile,
              chart: FakeChartSurface(),
              settings: MemorySettingsStore()
                ..values['theme_mode'] = brightness == Brightness.dark
                    ? 'dark'
                    : 'light',
            ),
            mediaPickerProvider.overrideWithValue(
              FakeMediaPicker()
                ..nextImages = const [
                  PickedFile(path: '/tmp/me.png', name: 'me.png', size: 1000),
                ],
            ),
          ],
          retry: (_, _) => null,
          child: const CryptoPilotApp(),
        ),
      );
      await frames(tester);
      unawaited(
        ProviderScope.containerOf(
          tester.element(find.byType(CryptoPilotApp)),
        ).read(appRouterProvider).push(Routes.profile),
      );
      await frames(tester);
      return profile;
    }

    for (final brightness in Brightness.values) {
      testWidgets('360 dp, ${brightness.name}: the avatar block fits, with '
          'Change and Remove for a held avatar', (tester) async {
        await open(tester, brightness: brightness);
        expect(find.byKey(const Key('profile-avatar')), findsOneWidget);
        expect(find.text('Change'), findsOneWidget);
        expect(find.byKey(const Key('profile-avatar-remove')), findsOneWidget);
        expect(find.text('JPG, PNG or WEBP.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('without an avatar: Upload saves it and says so; Remove '
        'appears', (tester) async {
      const plain = Profile(
        email: 'trader@cryptopilot.invalid',
        displayName: 'Pro Trader',
        notifyEmail: true,
        notifyPush: false,
        riskProfile: RiskProfile.balanced,
      );
      final profile = await open(tester, held: plain);
      expect(find.byKey(const Key('profile-avatar-remove')), findsNothing);
      await tester.tap(find.byKey(const Key('profile-avatar-upload')));
      await frames(tester);
      expect(profile.communityUpdates, hasLength(1));
      expect(find.text('Avatar updated.'), findsOneWidget);
      expect(find.byKey(const Key('profile-avatar-remove')), findsOneWidget);

      // The first snack bar goes before the next one shows.
      await tester.pump(const Duration(seconds: 5));
      await frames(tester);
      await tester.tap(find.byKey(const Key('profile-avatar-remove')));
      await frames(tester);
      expect(profile.communityUpdates.last.avatarPublicId, isNull);
      expect(find.text('Avatar removed.'), findsOneWidget);
    });

    testWidgets('a file too large shows MSG32 with the size under the block', (
      tester,
    ) async {
      final profile = await open(tester);
      profile.avatarMaxBytes = 500;
      await tester.tap(find.byKey(const Key('profile-avatar-upload')));
      await frames(tester);
      expect(find.byKey(const Key('profile-avatar-error')), findsOneWidget);
      expect(
        find.textContaining('File type or size is not supported'),
        findsOneWidget,
      );
      expect(profile.communityUpdates, isEmpty);
    });
  });
}

class _FixedSession extends SessionController {
  _FixedSession(this.session);

  final SessionState session;

  @override
  SessionState build() => session;
}

/// Splash and buttons animate forever, so pumpAndSettle cannot be used.
Future<void> frames(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
