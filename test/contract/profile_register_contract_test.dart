// T-156: the requests of sign-up, the SCR-07 profile, risk profile and
// questionnaire, and the password change against the backend controllers on
// `origin/develop` `78e1ee01`: AuthController `/api/v1/auth/register`,
// ProfileController and RiskProfileController `/api/v1/me`,
// PasswordChangeController `/api/v1/me/password`.
import 'package:cryptopilot_mobile/core/errors/message_text.dart';
import 'package:cryptopilot_mobile/core/i18n/app_localizations_en.dart';
import 'package:cryptopilot_mobile/core/json/json_read.dart';
import 'package:cryptopilot_mobile/features/account/data/profile_api.dart';
import 'package:cryptopilot_mobile/features/account/domain/profile.dart';
import 'package:cryptopilot_mobile/features/auth/data/auth_api.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/contract.dart';

void main() {
  late Contract c;

  setUp(() => c = Contract());

  group('sign-up', () {
    test('register sends the whole form; 409 keeps MSG04', () async {
      final api = DioAuthApi(c.dio);
      Future<void> register() => api.register(
        email: 'new@example.invalid',
        displayName: 'New Trader',
        password: 'Secret123',
        confirmPassword: 'Secret123',
        acceptsDisclaimer: true,
      );
      expectRequest(
        await c.sent(register, status: 201, body: {'messageCode': 'MSG05'}),
        'POST',
        'auth/register',
        data: {
          'email': 'new@example.invalid',
          'displayName': 'New Trader',
          'password': 'Secret123',
          'confirmPassword': 'Secret123',
          'acceptsDisclaimer': true,
        },
      );
      await c.refused(
        register,
        status: 409,
        code: 'EMAIL_ALREADY_REGISTERED',
        messageCode: 'MSG04',
      );
    });

    test('resend over the BR-65 limit keeps MSG46', () async {
      await c.refused(
        () => DioAuthApi(c.dio).resendVerification('a@example.invalid'),
        status: 429,
        code: 'VERIFICATION_RESEND_LIMITED',
        messageCode: 'MSG46',
      );
    });
  });

  group('password', () {
    test(
      'change sends the three fields; a wrong current one is MSG08',
      () async {
        final api = DioPasswordApi(c.dio);
        Future<void> change() => api.changePassword(
          currentPassword: 'Old12345',
          newPassword: 'New12345',
          confirmPassword: 'New12345',
        );
        expectRequest(
          await c.sent(change, body: {'messageCode': 'MSG14'}),
          'PUT',
          'me/password',
          data: {
            'currentPassword': 'Old12345',
            'newPassword': 'New12345',
            'confirmPassword': 'New12345',
          },
        );
        await c.refused(
          change,
          status: 400,
          code: 'CURRENT_PASSWORD_INCORRECT',
          messageCode: 'MSG08',
        );
      },
    );
  });

  group('profile', () {
    late DioProfileApi api;

    setUp(() => api = DioProfileApi(c.dio));

    test('update sends every field, a cleared one as null', () async {
      expectRequest(
        await c.sent(
          () => api.updateProfile(
            const ProfileUpdate(
              displayName: 'Pro Trader',
              defaultCapital: '2500.5',
            ),
          ),
          body: {'messageCode': 'MSG14'},
        ),
        'PUT',
        'me/profile',
        data: {
          'displayName': 'Pro Trader',
          'defaultCapital': '2500.5',
          'defaultRiskPercent': null,
          'tradingStyle': null,
        },
      );
    });

    test('risk profile: read, choose with the MSG48 confirmation', () async {
      expectRequest(
        await c.rejected(api.riskProfile),
        'GET',
        'me/risk-profile',
      );
      expectRequest(
        await c.sent(
          () => api.chooseRiskProfile(
            RiskProfile.aggressive,
            confirmAggressive: true,
          ),
          body: {'messageCode': 'MSG14'},
        ),
        'PUT',
        'me/risk-profile',
        data: {'riskProfile': 'AGGRESSIVE', 'confirmAggressive': true},
      );
      await c.refused(
        () => api.chooseRiskProfile(
          RiskProfile.aggressive,
          confirmAggressive: false,
        ),
        status: 400,
        code: 'RISK_PROFILE_CONFIRMATION_REQUIRED',
        messageCode: 'MSG48',
      );
    });

    test('questionnaire: read and score the answers', () async {
      expectRequest(
        await c.rejected(api.questionnaire),
        'GET',
        'me/risk-questionnaire',
      );
      expectRequest(
        await c.rejected(() => api.suggest({'Q1': 'A'})),
        'POST',
        'me/risk-questionnaire',
        data: {
          'answers': {'Q1': 'A'},
        },
      );
    });
  });

  group('decoders', () {
    Map<String, Object?> profile({Object? capital = '1000.5'}) => {
      'email': 'trader@example.invalid',
      'displayName': 'Pro Trader',
      'defaultCapital': capital,
      'defaultRiskPercent': null,
      'tradingStyle': null,
      'riskProfile': 'CONSERVATIVE',
      'notifyEmail': true,
      'notifyPush': false,
    };

    test('profile keeps the trading defaults as decimal strings', () {
      final decoded = decodeProfile(profile());
      expect(decoded.defaultCapital, '1000.5');
      expect(decoded.defaultRiskPercent, isNull);
      expect(decodeProfile(profile(capital: null)).defaultCapital, isNull);
      expect(
        () => decodeProfile(profile(capital: 1000.5)),
        throwsA(isA<DecodeException>()),
      );
      expect(
        () => decodeProfile(profile(capital: 'lots')),
        throwsA(isA<DecodeException>()),
      );
    });

    test('risk profile: decimals as strings, leverage a whole number', () {
      final risk = decodeRiskProfile({
        'riskProfile': 'BALANCED',
        'riskPerTradePercent': '1.00',
        'maxFuturesLeverage': 5,
        'maxTotalOpenRiskPercent': '4.00',
      });
      expect(risk.riskProfile, RiskProfile.balanced);
      expect(risk.riskPerTradePercent, '1.00');
      expect(risk.maxFuturesLeverage, 5);
      expect(
        () => decodeRiskProfile({
          'riskProfile': 'BALANCED',
          'riskPerTradePercent': '1.00',
          'maxFuturesLeverage': 5.5,
          'maxTotalOpenRiskPercent': '4.00',
        }),
        throwsA(isA<DecodeException>()),
      );
    });

    test('questionnaire: groups and options; empty lists are refused', () {
      final questions = decodeQuestionnaire({
        'questions': [
          {
            'code': 'Q1',
            'group': 'CAPACITY',
            'text': 'How much?',
            'options': [
              {'code': 'A', 'text': 'Little'},
            ],
          },
        ],
      });
      expect(questions.single.group, QuestionGroup.capacity);
      expect(questions.single.options.single.code, 'A');
      expect(
        () => decodeQuestionnaire({'questions': <Object?>[]}),
        throwsA(isA<DecodeException>()),
      );
      expect(
        () => decodeQuestionnaire({
          'questions': [
            {
              'code': 'Q1',
              'group': 'MOOD',
              'text': 'How much?',
              'options': [
                {'code': 'A', 'text': 'Little'},
              ],
            },
          ],
        }),
        throwsA(isA<DecodeException>()),
      );
    });

    test('suggestion', () {
      final suggestion = decodeSuggestion({
        'capacityScore': 7,
        'attitudeScore': 5,
        'suggestedProfile': 'AGGRESSIVE',
      });
      expect(suggestion.suggestedProfile, RiskProfile.aggressive);
      expect(suggestion.capacityScore, 7);
    });
  });

  group('messages', () {
    final l = AppLocalizationsEn();

    test('MSG04, MSG05 with the address, MSG48', () {
      expect(messageText(l, 'MSG04'), 'This email is already registered.');
      expect(
        messageText(l, 'MSG05', args: ['a@example.invalid']),
        'Account created. Please check a@example.invalid to verify your '
        'account.',
      );
      expect(messageText(l, 'MSG48'), startsWith('The Aggressive profile'));
    });

    test('MSG46 names the wait in words', () {
      String msg46(String seconds) => messageText(l, 'MSG46', args: [seconds]);
      expect(msg46('1'), contains('wait 1 second before'));
      expect(msg46('45'), contains('wait 45 seconds before'));
      expect(msg46('150'), contains('wait 3 minutes before'));
      expect(msg46('3600'), contains('wait 60 minutes before'));
      expect(msg46('7300'), contains('wait 3 hours before'));
    });
  });
}
