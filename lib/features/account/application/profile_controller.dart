import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/state/load_after_build.dart';
import '../data/profile_api.dart';
import '../domain/profile.dart';

/// The bounds MSG15 names under a trading default (`UpdateProfileRequest`:
/// capital > 0 with 20 + 8 digits; risk % 0.1–10 with 3 decimals, BR-30).
const capitalRange = (min: '0.00000001', max: '99999999999999999999.99999999');
const riskPercentRange = (min: '0.1', max: '10');

@immutable
class ProfileState {
  const ProfileState({
    this.profile,
    this.risk,
    this.loadFailure,
    this.saving = false,
    this.fieldErrors = const {},
    this.saveFailure,
    this.riskSaving = false,
    this.riskFailure,
  });

  /// Both null until the first read.
  final Profile? profile;
  final RiskProfileParams? risk;
  final ApiFailure? loadFailure;

  /// The Profile form is being saved.
  final bool saving;

  /// `displayName` / `defaultCapital` / `defaultRiskPercent` → message code.
  final Map<String, String> fieldErrors;
  final ApiFailure? saveFailure;

  final bool riskSaving;
  final ApiFailure? riskFailure;

  ProfileState copyWith({
    Profile? profile,
    RiskProfileParams? risk,
    ApiFailure? loadFailure,
    bool clearLoadFailure = false,
    bool? saving,
    Map<String, String>? fieldErrors,
    ApiFailure? saveFailure,
    bool clearSaveFailure = false,
    bool? riskSaving,
    ApiFailure? riskFailure,
    bool clearRiskFailure = false,
  }) => ProfileState(
    profile: profile ?? this.profile,
    risk: risk ?? this.risk,
    loadFailure: clearLoadFailure ? null : loadFailure ?? this.loadFailure,
    saving: saving ?? this.saving,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    saveFailure: clearSaveFailure ? null : saveFailure ?? this.saveFailure,
    riskSaving: riskSaving ?? this.riskSaving,
    riskFailure: clearRiskFailure ? null : riskFailure ?? this.riskFailure,
  );
}

final profileControllerProvider =
    NotifierProvider.autoDispose<ProfileController, ProfileState>(
      ProfileController.new,
    );

final _decimal = RegExp(r'^\d+(\.\d+)?$');

int _fraction(String value) {
  final dot = value.indexOf('.');
  return dot < 0 ? 0 : value.length - dot - 1;
}

/// The view model of the SCR-07 Profile tab (UC-06, BR-66, SRS 3.2.5): the
/// profile and its trading defaults, the risk profile and its limits.
class ProfileController extends Notifier<ProfileState> {
  @override
  ProfileState build() {
    ref.loadAfterBuild(load);
    return const ProfileState();
  }

  Future<void> load() async {
    state = state.copyWith(clearLoadFailure: true);
    final api = ref.read(profileApiProvider);
    // Both read at once. `ignore` keeps a failure of the second from being
    // reported while the first is awaited; awaiting it still throws.
    final profileCall = api.profile();
    final riskCall = api.riskProfile()..ignore();
    try {
      final profile = await profileCall;
      final risk = await riskCall;
      if (ref.mounted) state = state.copyWith(profile: profile, risk: risk);
    } on ApiFailure catch (failure) {
      if (ref.mounted) state = state.copyWith(loadFailure: failure);
    }
  }

  /// The client mirror of `UpdateProfileRequest`; the server stays the
  /// authority. MSG15 is drawn with [capitalRange] / [riskPercentRange].
  static Map<String, String> check(ProfileUpdate update) {
    final name = update.displayName;
    final capital = update.defaultCapital;
    final risk = update.defaultRiskPercent;
    bool capitalOk(String v) {
      if (!_decimal.hasMatch(v) || _fraction(v) > 8) return false;
      final whole = v.split('.').first.replaceFirst(RegExp(r'^0+(?=\d)'), '');
      return whole.length <= 20 && Decimal.parse(v) > Decimal.zero;
    }

    bool riskOk(String v) {
      if (!_decimal.hasMatch(v) || _fraction(v) > 3) return false;
      final value = Decimal.parse(v);
      return value >= Decimal.parse('0.1') && value <= Decimal.ten;
    }

    return {
      if (name.length < 2 || name.length > 50) 'displayName': 'MSG01',
      if (capital != null && !capitalOk(capital)) 'defaultCapital': 'MSG15',
      if (risk != null && !riskOk(risk)) 'defaultRiskPercent': 'MSG15',
    };
  }

  /// Saves the Profile form; true when saved (MSG14). An empty default is
  /// sent as null and cleared.
  Future<bool> save({
    required String displayName,
    required String defaultCapital,
    required String defaultRiskPercent,
    required TradingStyle? tradingStyle,
  }) async {
    String? orNull(String value) => value.trim().isEmpty ? null : value.trim();
    final update = ProfileUpdate(
      displayName: displayName.trim(),
      defaultCapital: orNull(defaultCapital),
      defaultRiskPercent: orNull(defaultRiskPercent),
      tradingStyle: tradingStyle,
    );
    final errors = check(update);
    state = state.copyWith(fieldErrors: errors, clearSaveFailure: true);
    if (errors.isNotEmpty) return false;
    state = state.copyWith(saving: true);
    final api = ref.read(profileApiProvider);
    try {
      await api.updateProfile(update);
      final profile = await api.profile();
      if (ref.mounted) state = state.copyWith(profile: profile);
      return true;
    } on ApiFailure catch (failure) {
      if (!ref.mounted) return false;
      final fields = failure is ProblemFailure
          ? failure.problem.fieldErrors
          : const <String, String>{};
      state = fields.isNotEmpty
          ? state.copyWith(fieldErrors: fields)
          : state.copyWith(saveFailure: failure);
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(saving: false);
    }
  }

  /// Chooses [profile]; AGGRESSIVE is sent only after the screen showed
  /// MSG48 and the Trader confirmed (BR-66). True when saved (MSG14).
  Future<bool> chooseRisk(
    RiskProfile profile, {
    bool confirmAggressive = false,
  }) async {
    state = state.copyWith(riskSaving: true, clearRiskFailure: true);
    final api = ref.read(profileApiProvider);
    try {
      await api.chooseRiskProfile(
        profile,
        confirmAggressive: confirmAggressive,
      );
      final risk = await api.riskProfile();
      if (ref.mounted) state = state.copyWith(risk: risk);
      return true;
    } on ApiFailure catch (failure) {
      if (ref.mounted) state = state.copyWith(riskFailure: failure);
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(riskSaving: false);
    }
  }
}
