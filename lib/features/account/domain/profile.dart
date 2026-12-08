import 'package:flutter/foundation.dart';
import 'package:decimal/decimal.dart';

import '../../../core/json/json_read.dart';
import '../../community/domain/community.dart' show MediaKind, UploadForm;

/// The trading style of the profile; the AI assistant explains things for
/// it (T-074). Null on a profile until the Trader chooses one.
enum TradingStyle {
  scalping('SCALPING'),
  day('DAY'),
  swing('SWING'),
  position('POSITION');

  const TradingStyle(this.wire);

  final String wire;
}

/// The risk profile of the profile (CONSERVATIVE until changed, BR-66).
enum RiskProfile {
  conservative('CONSERVATIVE'),
  balanced('BALANCED'),
  aggressive('AGGRESSIVE');

  const RiskProfile(this.wire);

  final String wire;
}

/// The Profile and Notifications tabs of SCR-07 (`GET /me/profile`). The
/// trading defaults are decimal strings, null until set; they pre-fill new
/// trading plans.
class Profile {
  const Profile({
    required this.email,
    required this.displayName,
    required this.notifyEmail,
    required this.notifyPush,
    required this.riskProfile,
    this.tradingStyle,
    this.defaultCapital,
    this.defaultRiskPercent,
    this.avatarUrl,
    this.avatarPublicId,
    this.bio,
    this.websiteUrl,
    this.bannerPublicId,
    this.bannerUrl,
  });

  final String email;
  final String displayName;
  final bool notifyEmail;
  final bool notifyPush;
  final TradingStyle? tradingStyle;
  final RiskProfile riskProfile;
  final String? defaultCapital;
  final String? defaultRiskPercent;

  /// Where the avatar is stored; null without one (D-99).
  final String? avatarUrl;

  /// The avatar's key, sent back unchanged to keep it.
  final String? avatarPublicId;

  /// The member page's introduction, link and banner key: sent back as they
  /// are when the avatar changes (`PUT /me/community-profile` replaces all).
  final String? bio;
  final String? websiteUrl;
  final String? bannerPublicId;

  /// Where the banner is stored; null for the default one (D-99).
  final String? bannerUrl;

  bool get hasAvatar => avatarPublicId != null || avatarUrl != null;

  Profile copyWith({bool? notifyEmail, bool? notifyPush}) => Profile(
    email: email,
    displayName: displayName,
    notifyEmail: notifyEmail ?? this.notifyEmail,
    notifyPush: notifyPush ?? this.notifyPush,
    tradingStyle: tradingStyle,
    riskProfile: riskProfile,
    defaultCapital: defaultCapital,
    defaultRiskPercent: defaultRiskPercent,
    avatarUrl: avatarUrl,
    avatarPublicId: avatarPublicId,
    bio: bio,
    websiteUrl: websiteUrl,
    bannerPublicId: bannerPublicId,
    bannerUrl: bannerUrl,
  );
}

/// What `PUT /me/community-profile` takes (D-99): a replacement, so the
/// introduction, link and banner the profile holds go back unchanged with a
/// new or removed avatar (as the web's Profile tab, `08d337b`).
@immutable
class CommunityProfileUpdate {
  const CommunityProfileUpdate({
    this.bio,
    this.websiteUrl,
    this.avatarPublicId,
    this.bannerPublicId,
  });

  /// [profile] as it is, with [avatarPublicId] in place of its avatar
  /// (null removes it).
  CommunityProfileUpdate.withAvatar(Profile profile, String? avatarPublicId)
    : this(
        bio: profile.bio,
        websiteUrl: profile.websiteUrl,
        avatarPublicId: avatarPublicId,
        bannerPublicId: profile.bannerPublicId,
      );

  final String? bio;
  final String? websiteUrl;
  final String? avatarPublicId;
  final String? bannerPublicId;

  Map<String, Object?> toJson() => {
    'bio': bio,
    'websiteUrl': websiteUrl,
    'avatarPublicId': avatarPublicId,
    'bannerPublicId': bannerPublicId,
  };
}

/// What `PUT /me/profile` replaces: every field is sent, an empty one as
/// null, which clears it (UC-06).
class ProfileUpdate {
  const ProfileUpdate({
    required this.displayName,
    this.defaultCapital,
    this.defaultRiskPercent,
    this.tradingStyle,
  });

  final String displayName;
  final String? defaultCapital;
  final String? defaultRiskPercent;
  final TradingStyle? tradingStyle;

  Map<String, Object?> toJson() => {
    'displayName': displayName,
    'defaultCapital': defaultCapital,
    'defaultRiskPercent': defaultRiskPercent,
    'tradingStyle': tradingStyle?.wire,
  };
}

/// The risk profile and the limits it sets (BR-66, `GET /me/risk-profile`).
class RiskProfileParams {
  const RiskProfileParams({
    required this.riskProfile,
    required this.riskPerTradePercent,
    required this.maxFuturesLeverage,
    required this.maxTotalOpenRiskPercent,
  });

  final RiskProfile riskProfile;
  final String riskPerTradePercent;
  final int maxFuturesLeverage;
  final String maxTotalOpenRiskPercent;
}

/// The two groups of the risk questionnaire (BR-67).
enum QuestionGroup {
  capacity('CAPACITY'),
  attitude('ATTITUDE');

  const QuestionGroup(this.wire);

  final String wire;
}

class RiskAnswerOption {
  const RiskAnswerOption({required this.code, required this.text});

  final String code;
  final String text;
}

class RiskQuestion {
  const RiskQuestion({
    required this.code,
    required this.group,
    required this.text,
    required this.options,
  });

  final String code;
  final QuestionGroup group;
  final String text;
  final List<RiskAnswerOption> options;
}

/// The profile the questionnaire suggests; nothing is saved (BR-67).
class RiskSuggestion {
  const RiskSuggestion({
    required this.capacityScore,
    required this.attitudeScore,
    required this.suggestedProfile,
  });

  final int capacityScore;
  final int attitudeScore;
  final RiskProfile suggestedProfile;
}

T _enum<T extends Enum>(List<T> values, String wire, String Function(T) of) {
  for (final value in values) {
    if (of(value) == wire) return value;
  }
  throw DecodeException('unknown value $wire');
}

String _decimal(Map<String, Object?> json, String key) {
  final text = readString(json, key);
  if (Decimal.tryParse(text) == null) {
    throw DecodeException('$key is not a decimal');
  }
  return text;
}

String? _optionalDecimal(Map<String, Object?> json, String key) =>
    json[key] == null ? null : _decimal(json, key);

int _int(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is int) return value;
  throw DecodeException('$key is not a whole number');
}

RiskProfile _riskProfile(Map<String, Object?> json, String key) =>
    _enum(RiskProfile.values, readString(json, key), (r) => r.wire);

Profile decodeProfile(Object? body) {
  final json = asJsonObject(body, 'profile');
  final style = readOptionalString(json, 'tradingStyle');
  return Profile(
    email: readString(json, 'email'),
    displayName: readString(json, 'displayName'),
    notifyEmail: readBool(json, 'notifyEmail'),
    notifyPush: readBool(json, 'notifyPush'),
    tradingStyle: style == null
        ? null
        : _enum(TradingStyle.values, style, (s) => s.wire),
    riskProfile: _riskProfile(json, 'riskProfile'),
    defaultCapital: _optionalDecimal(json, 'defaultCapital'),
    defaultRiskPercent: _optionalDecimal(json, 'defaultRiskPercent'),
    avatarUrl: readOptionalString(json, 'avatarUrl'),
    avatarPublicId: readOptionalString(json, 'avatarPublicId'),
    bio: readOptionalString(json, 'bio'),
    websiteUrl: readOptionalString(json, 'websiteUrl'),
    bannerPublicId: readOptionalString(json, 'bannerPublicId'),
    bannerUrl: readOptionalString(json, 'bannerUrl'),
  );
}

/// `POST /me/profile-images/upload-signature` (D-99) in the shape the media
/// upload takes: an image, signed with `overwrite=false` (no field of its
/// own), no duration.
UploadForm decodeProfileImageForm(Object? body) {
  final json = asJsonObject(body, 'profile image form');
  final url = readString(json, 'uploadUrl');
  if (!url.startsWith('https://')) {
    throw const DecodeException('uploadUrl must be https');
  }
  final formats = switch (json['allowedFormats']) {
    final List<Object?> list => [
      for (final f in list)
        switch (f) {
          final String format => format,
          _ => throw const DecodeException('allowedFormats holds a non-string'),
        },
    ],
    _ => throw const DecodeException('allowedFormats is not a list'),
  };
  final maxBytes = _int(json, 'maxBytes');
  if (maxBytes <= 0) throw const DecodeException('maxBytes must be positive');
  return UploadForm(
    uploadUrl: url,
    apiKey: readString(json, 'apiKey'),
    timestamp: _int(json, 'timestamp'),
    signature: readString(json, 'signature'),
    publicId: readString(json, 'publicId'),
    allowedFormats: formats,
    overwrite: false,
    kind: MediaKind.image,
    maxBytes: maxBytes,
  );
}

RiskProfileParams decodeRiskProfile(Object? body) {
  final json = asJsonObject(body, 'risk profile');
  return RiskProfileParams(
    riskProfile: _riskProfile(json, 'riskProfile'),
    riskPerTradePercent: _decimal(json, 'riskPerTradePercent'),
    maxFuturesLeverage: _int(json, 'maxFuturesLeverage'),
    maxTotalOpenRiskPercent: _decimal(json, 'maxTotalOpenRiskPercent'),
  );
}

List<RiskQuestion> decodeQuestionnaire(Object? body) {
  final questions = asJsonObject(body, 'questionnaire')['questions'];
  if (questions is! List || questions.isEmpty) {
    throw const DecodeException('questions is not a non-empty list');
  }
  return [
    for (final raw in questions)
      () {
        final json = asJsonObject(raw, 'question');
        final options = json['options'];
        if (options is! List || options.isEmpty) {
          throw const DecodeException('options is not a non-empty list');
        }
        return RiskQuestion(
          code: readString(json, 'code'),
          group: _enum(
            QuestionGroup.values,
            readString(json, 'group'),
            (g) => g.wire,
          ),
          text: readString(json, 'text'),
          options: [
            for (final option in options)
              () {
                final value = asJsonObject(option, 'option');
                return RiskAnswerOption(
                  code: readString(value, 'code'),
                  text: readString(value, 'text'),
                );
              }(),
          ],
        );
      }(),
  ];
}

RiskSuggestion decodeSuggestion(Object? body) {
  final json = asJsonObject(body, 'suggestion');
  return RiskSuggestion(
    capacityScore: _int(json, 'capacityScore'),
    attitudeScore: _int(json, 'attitudeScore'),
    suggestedProfile: _riskProfile(json, 'suggestedProfile'),
  );
}
