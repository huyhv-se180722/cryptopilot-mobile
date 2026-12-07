import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/media/media_picker.dart';
import '../../../core/state/load_after_build.dart';
import '../../community/data/community_api.dart'
    show MediaRefused, communityApiProvider;
import '../../community/domain/community.dart' show UploadForm;
import '../data/profile_api.dart';
import '../domain/profile.dart';
import 'own_avatar.dart';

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
    this.avatarProgress,
    this.avatarSaving = false,
    this.avatarFailure,
    this.avatarTooLarge,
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

  /// 0 to 1 while the picked avatar goes to the media storage.
  final double? avatarProgress;

  /// The avatar is being saved on the profile (after the upload or for a
  /// removal).
  final bool avatarSaving;
  final ApiFailure? avatarFailure;

  /// The largest avatar, in bytes, when the picked one was refused (MSG32).
  final int? avatarTooLarge;

  bool get avatarBusy => avatarProgress != null || avatarSaving;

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
    double? avatarProgress,
    bool clearAvatarProgress = false,
    bool? avatarSaving,
    ApiFailure? avatarFailure,
    int? avatarTooLarge,
    bool clearAvatarError = false,
  }) => ProfileState(
    profile: profile ?? this.profile,
    risk: risk ?? this.risk,
    loadFailure: clearLoadFailure ? null : loadFailure ?? this.loadFailure,
    saving: saving ?? this.saving,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    saveFailure: clearSaveFailure ? null : saveFailure ?? this.saveFailure,
    riskSaving: riskSaving ?? this.riskSaving,
    riskFailure: clearRiskFailure ? null : riskFailure ?? this.riskFailure,
    avatarProgress: clearAvatarProgress
        ? null
        : avatarProgress ?? this.avatarProgress,
    avatarSaving: avatarSaving ?? this.avatarSaving,
    avatarFailure: clearAvatarError
        ? null
        : avatarFailure ?? this.avatarFailure,
    avatarTooLarge: clearAvatarError
        ? null
        : avatarTooLarge ?? this.avatarTooLarge,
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

  /// Picks an image, uploads it to the media storage and saves it as the
  /// avatar at once (UC-06, D-99; web `08d337b`). True when saved; false
  /// when cancelled or refused (the reason is in the state: MSG32 over the
  /// size the server allows or a file the storage refused, else the call's
  /// failure).
  Future<bool> uploadAvatar() async {
    final profile = state.profile;
    if (profile == null || state.avatarBusy) return false;
    final picked = await ref.read(mediaPickerProvider).images(limit: 1);
    if (picked.isEmpty || !ref.mounted) return false;
    final file = picked.single;
    state = state.copyWith(avatarProgress: 0, clearAvatarError: true);
    final UploadForm form;
    try {
      form = await ref.read(profileApiProvider).avatarForm();
    } on ApiFailure catch (failure) {
      _avatarRefused(failure: failure);
      return false;
    }
    if (file.size > form.maxBytes) {
      _avatarRefused(tooLarge: form.maxBytes);
      return false;
    }
    try {
      await ref
          .read(communityApiProvider)
          .upload(
            form,
            file.path,
            onProgress: (share) {
              if (ref.mounted) state = state.copyWith(avatarProgress: share);
            },
          );
    } on MediaRefused {
      _avatarRefused(tooLarge: form.maxBytes);
      return false;
    }
    if (!ref.mounted) return false;
    state = state.copyWith(clearAvatarProgress: true);
    return _saveAvatar(profile, form.publicId);
  }

  /// Removes the avatar (the member page keeps its other fields).
  Future<bool> removeAvatar() async {
    final profile = state.profile;
    if (profile == null || state.avatarBusy) return false;
    state = state.copyWith(clearAvatarError: true);
    return _saveAvatar(profile, null);
  }

  Future<bool> _saveAvatar(Profile profile, String? publicId) async {
    state = state.copyWith(avatarSaving: true);
    final api = ref.read(profileApiProvider);
    try {
      await api.saveCommunityProfile(
        CommunityProfileUpdate.withAvatar(profile, publicId),
      );
      final fresh = await api.profile();
      if (ref.mounted) {
        state = state.copyWith(profile: fresh);
        // The top bar reads the avatar again.
        ref.invalidate(ownAvatarProvider);
      }
      return true;
    } on ApiFailure catch (failure) {
      if (ref.mounted) state = state.copyWith(avatarFailure: failure);
      return false;
    } finally {
      if (ref.mounted) state = state.copyWith(avatarSaving: false);
    }
  }

  void _avatarRefused({ApiFailure? failure, int? tooLarge}) {
    if (!ref.mounted) return;
    state = state.copyWith(
      clearAvatarProgress: true,
      avatarFailure: failure,
      avatarTooLarge: tooLarge,
    );
  }
}
