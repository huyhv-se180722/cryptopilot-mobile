// System test (T-174): sign-in, sign-up refusal, language and sign-out
// (SCR-04, SCR-05, account), against a running backend. No e-mail is sent: the
// sign-up uses the address that is already registered.
//
//   flutter test integration_test/auth_flow_test.dart -d emulator-5554 \
//     --dart-define=LOGIN_EMAIL=... --dart-define=LOGIN_PASSWORD=...

import 'package:cryptopilot_mobile/core/auth/token_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'support/system_driver.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign-in, sign-up refusal, language and sign-out', (
    tester,
  ) async {
    final t = SystemDriver(tester);
    final l = t.l;
    await t.launch();

    // SCR-05: a wrong password is refused with MSG08 and keeps no session.
    await t.mustSee(find.byKey(const Key('login-submit')), 'sign-in screen');
    await t.typeInto('login-email', loginEmail);
    await t.typeInto('login-password', 'WrongPassword1');
    await t.tapKey('login-submit');
    final refused = await t.waitFor(find.text(l.msg08));
    t.check('wrong password shows MSG08', refused);
    t.check(
      'no session after a refused sign-in',
      await t.io(SecureTokenStore().read()) == null,
    );

    // SCR-04: an address already registered is refused with MSG04 on the
    // e-mail field; nothing is created and no mail goes out.
    await t.tapKey('open-register');
    await t.typeInto('register-name', 'System Test');
    await t.typeInto('register-email', loginEmail);
    await t.typeInto('register-password', 'SystemTest-2026');
    await t.typeInto('register-confirm', 'SystemTest-2026');
    await t.tapKey('register-consent');
    await t.tapKey('register-submit');
    t.check(
      'registered address shows MSG04',
      await t.waitFor(find.text(l.msg04)),
    );
    t.check(
      'no check-your-email page for a refused sign-up',
      find.byKey(const Key('register-resend')).evaluate().isEmpty,
    );
    await t.back();

    // SCR-05: the right password opens the app and keeps the refresh token.
    await t.signIn();
    t.check(
      'refresh token kept after sign-in',
      await t.io(SecureTokenStore().read()) != null,
    );

    // Account: the language switch turns the whole app to Vietnamese and back.
    await t.tapKey('open-account');
    await t.mustSee(find.text(loginEmail), 'account shows the signed-in email');
    await t.scrollTo(find.byKey(const Key('language-switch')));
    // The heading beside the switch, shown in capitals: Sign out is further
    // down the list.
    await t.tapKey('language-vi');
    t.check(
      'Vietnamese applied at once',
      await t.waitFor(find.text(t.vi.accountLanguage.toUpperCase())),
    );
    await t.tapKey('language-en');
    t.check(
      'English back',
      await t.waitFor(find.text(l.accountLanguage.toUpperCase())),
    );

    // Sign-out asks first, then returns to SCR-05 and forgets the session.
    await t.scrollTo(find.byKey(const Key('sign-out')));
    await t.tapKey('sign-out');
    await t.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(l.accountSignOut),
      ),
      'sign-out confirmation',
    );
    t.check(
      'sign-out returns to the sign-in screen',
      await t.waitFor(find.byKey(const Key('login-submit'))),
    );
    t.check(
      'session forgotten after sign-out',
      await t.io(SecureTokenStore().read()) == null,
    );

    t.finish();
  });
}
