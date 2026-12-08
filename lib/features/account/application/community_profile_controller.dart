import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/media/media_picker.dart';
import '../../community/data/community_api.dart';
import '../../community/domain/community.dart' show UploadForm;
import '../data/profile_api.dart';
import '../domain/profile.dart';
import 'own_avatar.dart';

/// The two pictures of a member page (D-99).
enum ProfileImageSlot { avatar, banner }

/// One picture of the page: the key saved for it, where it is stored, or
/// the file just uploaded (shown until the page reads its stored copy).
@immutable
class ProfileImage {
  const ProfileImage({this.key, this.url, this.localPath});

  final String? key;
  final String? url;
  final String? localPath;

  bool get present => key != null || url != null || localPath != null;
}

@immutable
class CommunityProfileState {
  const CommunityProfileState({
    this.profile,
    this.loadFailure,
    this.avatar = const ProfileImage(),
    this.banner = const ProfileImage(),
    this.progress = const {},
    this.imageFailure = const {},
    this.tooLarge = const {},
    this.saving = false,
    this.saveFailure,
    this.fieldErrors = const {},
  });

  final Profile? profile;
  final ApiFailure? loadFailure;
  final ProfileImage avatar;
  final ProfileImage banner;

  /// 0 to 1 while a picked image goes to the media storage.
  final Map<ProfileImageSlot, double> progress;

  /// Why an image was not taken: the call's failure, or the largest file
  /// the server allows when the picked one was over it (MSG32).
  final Map<ProfileImageSlot, ApiFailure> imageFailure;
  final Map<ProfileImageSlot, int> tooLarge;
  final bool saving;
  final ApiFailure? saveFailure;

  /// MSG codes by request field (`bio`, `websiteUrl`, `avatarPublicId`,
  /// `bannerPublicId`), from the phone's checks or the server's.
  final Map<String, String> fieldErrors;

  bool get uploading => progress.isNotEmpty;

  ProfileImage of(ProfileImageSlot slot) =>
      slot == ProfileImageSlot.avatar ? avatar : banner;

  CommunityProfileState copyWith({
    Profile? profile,
    ApiFailure? loadFailure,
    bool clearLoadFailure = false,
    ProfileImage? avatar,
    ProfileImage? banner,
    Map<ProfileImageSlot, double>? progress,
    Map<ProfileImageSlot, ApiFailure>? imageFailure,
    Map<ProfileImageSlot, int>? tooLarge,
    bool? saving,
    ApiFailure? saveFailure,
    bool clearSaveFailure = false,
    Map<String, String>? fieldErrors,
  }) => CommunityProfileState(
    profile: profile ?? this.profile,
    loadFailure: clearLoadFailure ? null : loadFailure ?? this.loadFailure,
    avatar: avatar ?? this.avatar,
    banner: banner ?? this.banner,
    progress: progress ?? this.progress,
    imageFailure: imageFailure ?? this.imageFailure,
    tooLarge: tooLarge ?? this.tooLarge,
    saving: saving ?? this.saving,
    saveFailure: clearSaveFailure ? null : saveFailure ?? this.saveFailure,
    fieldErrors: fieldErrors ?? this.fieldErrors,
  );
}

final communityProfileProvider =
    NotifierProvider.autoDispose<
      CommunityProfileController,
      CommunityProfileState
    >(CommunityProfileController.new);

/// Edit profile of the caller's member page (D-99, the web's Edit dialog;
/// from PR #3): the introduction, one https link, the avatar and the
/// banner. Images go straight to the media storage with a signed form; the
/// page is then saved whole (`PUT /me/community-profile` replaces every
/// field). The display name stays on the Profile tab (UC-06).
class CommunityProfileController extends Notifier<CommunityProfileState> {
  static const bioMax = 300;
  static const linkMax = 200;
  static final _https = RegExp(r'^https://\S+$');

  @override
  CommunityProfileState build() {
    Future.microtask(load);
    return const CommunityProfileState();
  }

  ProfileApi get _api => ref.read(profileApiProvider);

  Future<void> load() async {
    state = state.copyWith(clearLoadFailure: true);
    try {
      final profile = await _api.profile();
      if (!ref.mounted) return;
      state = state.copyWith(
        profile: profile,
        avatar: ProfileImage(
          key: profile.avatarPublicId,
          url: profile.avatarUrl,
        ),
        banner: ProfileImage(
          key: profile.bannerPublicId,
          url: profile.bannerUrl,
        ),
      );
    } on ApiFailure catch (failure) {
      if (ref.mounted) state = state.copyWith(loadFailure: failure);
    }
  }

  /// Picks an image for [slot] and uploads it; the page is saved later
  /// with its key. False when cancelled or refused (the reason in the
  /// state).
  Future<bool> pick(ProfileImageSlot slot) async {
    if (state.uploading || state.saving) return false;
    final picked = await ref.read(mediaPickerProvider).images(limit: 1);
    if (picked.isEmpty || !ref.mounted) return false;
    final file = picked.single;
    _clearImageError(slot);
    state = state.copyWith(progress: {...state.progress, slot: 0});
    final UploadForm form;
    try {
      // One signature serves an avatar or a banner (D-99).
      form = await _api.avatarForm();
    } on ApiFailure catch (failure) {
      _refused(slot, failure: failure);
      return false;
    }
    if (file.size > form.maxBytes) {
      _refused(slot, tooLarge: form.maxBytes);
      return false;
    }
    try {
      await ref
          .read(communityApiProvider)
          .upload(
            form,
            file.path,
            onProgress: (share) {
              if (ref.mounted) {
                state = state.copyWith(
                  progress: {...state.progress, slot: share},
                );
              }
            },
          );
    } on MediaRefused {
      _refused(slot, tooLarge: form.maxBytes);
      return false;
    }
    if (!ref.mounted) return false;
    final image = ProfileImage(key: form.publicId, localPath: file.path);
    state = state.copyWith(
      progress: {...state.progress}..remove(slot),
      avatar: slot == ProfileImageSlot.avatar ? image : null,
      banner: slot == ProfileImageSlot.banner ? image : null,
    );
    return true;
  }

  /// Takes [slot]'s picture off the page; saved with the rest.
  void remove(ProfileImageSlot slot) {
    if (state.uploading || state.saving) return;
    _clearImageError(slot);
    state = state.copyWith(
      avatar: slot == ProfileImageSlot.avatar ? const ProfileImage() : null,
      banner: slot == ProfileImageSlot.banner ? const ProfileImage() : null,
    );
  }

  /// The phone's checks, as the backend's (`CommunityProfileRequest`): the
  /// introduction up to 300 characters, one https link up to 200.
  static Map<String, String> check({
    required String bio,
    required String link,
  }) => {
    if (bio.length > bioMax) 'bio': 'MSG01',
    if (link.isNotEmpty && (link.length > linkMax || !_https.hasMatch(link)))
      'websiteUrl': 'MSG01',
  };

  /// Saves the page; true when saved (MSG14).
  Future<bool> save({required String bio, required String link}) async {
    if (state.saving || state.uploading || state.profile == null) return false;
    final text = bio.trim();
    final url = link.trim();
    final errors = check(bio: text, link: url);
    state = state.copyWith(fieldErrors: errors, clearSaveFailure: true);
    if (errors.isNotEmpty) return false;
    state = state.copyWith(saving: true);
    try {
      await _api.saveCommunityProfile(
        CommunityProfileUpdate(
          bio: text.isEmpty ? null : text,
          websiteUrl: url.isEmpty ? null : url,
          avatarPublicId: state.avatar.key,
          bannerPublicId: state.banner.key,
        ),
      );
      if (ref.mounted) ref.invalidate(ownAvatarProvider);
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

  void _clearImageError(ProfileImageSlot slot) {
    final field = slot == ProfileImageSlot.avatar
        ? 'avatarPublicId'
        : 'bannerPublicId';
    state = state.copyWith(
      imageFailure: {...state.imageFailure}..remove(slot),
      tooLarge: {...state.tooLarge}..remove(slot),
      fieldErrors: {...state.fieldErrors}..remove(field),
    );
  }

  void _refused(ProfileImageSlot slot, {ApiFailure? failure, int? tooLarge}) {
    if (!ref.mounted) return;
    state = state.copyWith(
      progress: {...state.progress}..remove(slot),
      imageFailure: failure == null
          ? null
          : {...state.imageFailure, slot: failure},
      tooLarge: tooLarge == null ? null : {...state.tooLarge, slot: tooLarge},
    );
  }
}
