import 'dart:async';
import 'dart:convert';

import 'package:cryptopilot_mobile/app.dart';
import 'package:cryptopilot_mobile/core/auth/session.dart';
import 'package:cryptopilot_mobile/core/auth/session_controller.dart';
import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:cryptopilot_mobile/core/json/json_read.dart';
import 'package:cryptopilot_mobile/core/media/media_picker.dart';
import 'package:cryptopilot_mobile/core/router/app_router.dart';
import 'package:cryptopilot_mobile/core/settings/settings.dart';
import 'package:cryptopilot_mobile/features/community/domain/community.dart';
import 'package:cryptopilot_mobile/features/community/presentation/edit_profile_screen.dart';
import 'package:cryptopilot_mobile/features/community/presentation/member_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/community_fakes.dart';
import '../support/fakes.dart';
import '../support/realtime_fakes.dart';

/// My Page and Edit profile of the member page (D-99), as on the web.
void main() {
  late FakeCommunityApi api;
  late FakeWebLinks web;
  late FakeMediaPicker picker;

  Future<void> frames(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(
    WidgetTester tester,
    String location, {
    String? me = 'u-me',
  }) async {
    final transport = FakeTransport();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...baseOverrides(
            store: MemoryTokenStore(storedFor('saved')),
            tokens: FakeAuthTokenApi(),
            transport: transport,
            web: web,
            settings: MemorySettingsStore(),
            clock: () => communityNow,
            community: api,
          ),
          myUserIdProvider.overrideWithValue(me),
          mediaPickerProvider.overrideWithValue(picker),
        ],
        retry: (_, _) => null,
        child: const CryptoPilotApp(),
      ),
    );
    await frames(tester);
    transport.last.onConnected();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CryptoPilotApp)),
    );
    unawaited(container.read(appRouterProvider).push(location));
    await frames(tester);
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  setUp(() {
    api = FakeCommunityApi()
      ..members['u-me'] = memberOf('u-me', name: 'Me', me: true);
    web = FakeWebLinks();
    picker = FakeMediaPicker()
      ..nextImages = const [
        PickedFile(path: '/tmp/avatar.png', name: 'avatar.png', size: 1000),
      ];
  });

  group('the caller id', () {
    String jwt(Map<String, Object?> claims) =>
        'h.${base64Url.encode(utf8.encode(jsonEncode(claims))).replaceAll('=', '')}.s';

    test('is the sub claim of the access token, as on the web', () {
      expect(tokenSubject(jwt({'sub': 'u-42', 'role': 'TRADER'})), 'u-42');
      expect(tokenSubject(jwt({'role': 'TRADER'})), isNull);
      expect(tokenSubject('access-saved'), isNull);
      expect(tokenSubject('a.%%%.c'), isNull);
    });
  });

  group('decoders', () {
    test('the own page profile and the profile image form', () {
      final own = decodeOwnPageProfile({
        'email': 'me@example.com',
        'displayName': 'Me',
        'bio': null,
        'websiteUrl': 'https://x.com/me',
        'avatarUrl': 'https://res.cloudinary.com/a.png',
        'bannerUrl': null,
        'avatarPublicId': 'avatars/u/a',
        'bannerPublicId': null,
      });
      expect(own.bio, isNull);
      expect(own.avatarPublicId, 'avatars/u/a');
      final form = decodeProfileImageForm({
        'uploadUrl': 'https://api.cloudinary.com/v1_1/x/image/upload',
        'apiKey': 'k',
        'timestamp': 1,
        'signature': 's',
        'publicId': 'avatars/u/b',
        'allowedFormats': ['JPG', 'png'],
        'maxBytes': 5242880,
      });
      expect(form.kind, MediaKind.image);
      expect(form.overwrite, isFalse);
      expect(form.allowedFormats, ['jpg', 'png']);
      expect(
        () => decodeProfileImageForm({'uploadUrl': 'http://x'}),
        throwsA(isA<DecodeException>()),
      );
    });

    test('the link follows the server rule; empty clears it', () {
      expect(PageProfileUpdate.linkValid(''), isTrue);
      expect(PageProfileUpdate.linkValid('https://x.com/me'), isTrue);
      expect(PageProfileUpdate.linkValid('http://x.com'), isFalse);
      expect(PageProfileUpdate.linkValid('https://a b'), isFalse);
      expect(PageProfileUpdate.linkValid('https://${'a' * 200}'), isFalse);
      expect(const PageProfileUpdate(bio: 'Hi').toJson(), {
        'bio': 'Hi',
        'websiteUrl': null,
        'avatarPublicId': null,
        'bannerPublicId': null,
      });
    });
  });

  testWidgets('My Page in the community bar opens the caller\'s page, with '
      'Edit profile', (tester) async {
    await open(tester, '/community');
    await tester.tap(find.byKey(const Key('community-my-page')));
    await frames(tester);
    expect(find.byType(MemberScreen), findsOneWidget);
    expect(api.calls, contains('member u-me'));
    expect(find.byKey(const Key('member-edit-profile')), findsOneWidget);
    expect(find.byKey(const Key('member-follow')), findsNothing);
    await unmount(tester);
  });

  testWidgets('no My Page without a readable caller id', (tester) async {
    await open(tester, '/community', me: null);
    expect(find.byKey(const Key('community-my-page')), findsNothing);
    await unmount(tester);
  });

  testWidgets('another member\'s page has no Edit profile', (tester) async {
    api.members['u-x'] = memberOf('u-x');
    await open(tester, '/community/members/u-x');
    expect(find.byKey(const Key('member-edit-profile')), findsNothing);
    await unmount(tester);
  });

  testWidgets('Edit profile: a new avatar, bio and link are saved with the '
      'kept banner key; the page reads again', (tester) async {
    api.ownPage = const OwnPageProfile(
      displayName: 'Me',
      bio: 'Swing trader',
      websiteUrl: 'https://x.com/me',
      avatarPublicId: 'avatars/u-me/a1',
      bannerPublicId: 'banners/u-me/b1',
    );
    // The whole form at once (the list builds lazily).
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester, '/community/members/u-me');
    await tester.tap(find.byKey(const Key('member-edit-profile')));
    await frames(tester);
    expect(find.byType(EditProfileScreen), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('profile-bio')))
          .controller!
          .text,
      'Swing trader',
    );

    await tester.tap(find.byKey(const Key('profile-avatar-upload')));
    await frames(tester);
    expect(api.calls, contains('upload avatars/u-me/p1 /tmp/avatar.png'));

    await tester.enterText(
      find.byKey(const Key('profile-bio')),
      '  Day trader  ',
    );
    await tester.enterText(find.byKey(const Key('profile-link')), 'http://x');
    await tester.pump();
    expect(find.text('Enter one link starting with https://'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.byKey(const Key('profile-save')))
          .onPressed,
      isNull,
    );
    await tester.enterText(find.byKey(const Key('profile-link')), '');
    await tester.pump();

    final readsBefore = api.calls.where((c) => c == 'member u-me').length;
    await tester.tap(find.byKey(const Key('profile-save')));
    await frames(tester);
    final saved = api.pageUpdates.single;
    expect(saved.bio, 'Day trader');
    expect(saved.websiteUrl, isNull);
    expect(saved.avatarPublicId, 'avatars/u-me/p1');
    expect(saved.bannerPublicId, 'banners/u-me/b1');
    expect(find.byType(EditProfileScreen), findsNothing);
    expect(find.text('Profile saved.'), findsOneWidget);
    expect(
      api.calls.where((c) => c == 'member u-me').length,
      greaterThan(readsBefore),
    );
    await unmount(tester);
  });

  testWidgets('a removed banner is saved as none; an image over the limit '
      'shows MSG32 and keeps the current one', (tester) async {
    api
      ..ownPage = const OwnPageProfile(
        bannerPublicId: 'banners/u-me/b1',
        avatarPublicId: 'avatars/u-me/a1',
      )
      ..profileImageMaxBytes = 500;
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester, editProfileLocation);
    await tester.tap(find.byKey(const Key('profile-avatar-upload')));
    await frames(tester);
    expect(
      find.text('File type or size is not supported (maximum 0 MB).'),
      findsNothing,
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('profile-avatar-note'))).data,
      startsWith('File type or size is not supported'),
    );
    expect(api.calls.where((c) => c.startsWith('upload')), isEmpty);

    await tester.tap(find.byKey(const Key('profile-banner-remove')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('profile-save')));
    await frames(tester);
    final saved = api.pageUpdates.single;
    expect(saved.bannerPublicId, isNull);
    expect(saved.avatarPublicId, 'avatars/u-me/a1');
    await unmount(tester);
  });

  testWidgets('a refused save keeps the form with the message', (tester) async {
    api.failNext['save profile'] = problem(400, 'MEDIA_INVALID', 'MSG32');
    await open(tester, editProfileLocation);
    await tester.tap(find.byKey(const Key('profile-save')));
    await frames(tester);
    expect(find.byType(EditProfileScreen), findsOneWidget);
    expect(find.textContaining('File type or size'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Edit profile in Vietnamese, 360 dp', (tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester, editProfileLocation);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CryptoPilotApp)),
    );
    await container.read(appLocaleProvider.notifier).select(const Locale('vi'));
    await frames(tester);
    expect(find.text('Sửa hồ sơ'), findsOneWidget);
    expect(find.text('Ảnh bìa'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await container.read(appLocaleProvider.notifier).select(null);
    await unmount(tester);
  });
}
