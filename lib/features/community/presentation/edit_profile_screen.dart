import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/api_failure.dart';
import '../../../core/errors/message_text.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/media/media_picker.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/web/web_links.dart';
import '../data/community_api.dart';
import '../domain/community.dart';

/// `/community/profile/edit`: Edit profile of the caller's member page
/// (D-99, as the web's Edit dialog). Pops with true once saved.
const editProfileLocation = '/community/profile/edit';

/// An avatar or banner: the key to save and what shows for it.
class _Picture {
  const _Picture({this.key, this.url, this.localPath});

  final String? key;
  final String? url;

  /// The file just uploaded, shown until the page reads its stored copy.
  final String? localPath;

  bool get present => key != null || url != null || localPath != null;
}

/// Bio, link, avatar and banner; images go straight to the media storage
/// with a signed form, then the page is saved with their keys. The display
/// name stays on the web's Profile settings.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _bio = TextEditingController();
  final _link = TextEditingController();
  OwnPageProfile? _loaded;
  ApiFailure? _loadFailure;
  var _avatar = const _Picture();
  var _banner = const _Picture();

  /// Upload percent of each image while it goes; absent otherwise.
  final Map<bool, int> _progress = {};

  /// The refusal of each image (MSG32 or a server answer).
  final Map<bool, String> _imageError = {};
  var _saving = false;

  CommunityApi get _api => ref.read(communityApiProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    _link.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _bio.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadFailure = null);
    try {
      final profile = await _api.ownPageProfile();
      if (!mounted) return;
      setState(() {
        _loaded = profile;
        _bio.text = profile.bio ?? '';
        _link.text = profile.websiteUrl ?? '';
        _avatar = _Picture(key: profile.avatarPublicId, url: profile.avatarUrl);
        _banner = _Picture(key: profile.bannerPublicId, url: profile.bannerUrl);
      });
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _loadFailure = failure);
    }
  }

  static String _megabytes(int bytes) {
    final mb = bytes / (1024 * 1024);
    return '${mb == mb.roundToDouble() ? mb.round() : mb.toStringAsFixed(1)} MB';
  }

  /// Picks one image and uploads it for the avatar ([avatar]) or banner.
  Future<void> _choose(bool avatar) async {
    final l = AppLocalizations.of(context);
    final picked = await ref.read(mediaPickerProvider).images(limit: 1);
    if (picked.isEmpty || !mounted) return;
    final file = picked.first;
    setState(() {
      _imageError.remove(avatar);
      _progress[avatar] = 0;
    });
    UploadForm? form;
    try {
      form = await _api.profileImageForm();
      if (file.size > form.maxBytes) {
        throw _TooLarge(form.maxBytes);
      }
      await _api.upload(
        form,
        file.path,
        onProgress: (share) {
          if (mounted) {
            setState(() => _progress[avatar] = (share * 100).round());
          }
        },
      );
      if (!mounted) return;
      final picture = _Picture(key: form.publicId, localPath: file.path);
      setState(() {
        if (avatar) {
          _avatar = picture;
        } else {
          _banner = picture;
        }
      });
    } on _TooLarge catch (error) {
      if (mounted) {
        setState(() => _imageError[avatar] = l.msg32(_megabytes(error.max)));
      }
    } on MediaRefused {
      final max = form?.maxBytes ?? 0;
      if (mounted) {
        setState(() => _imageError[avatar] = l.msg32(_megabytes(max)));
      }
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() => _imageError[avatar] = failureText(l, failure));
      }
    } finally {
      if (mounted) setState(() => _progress.remove(avatar));
    }
  }

  void _remove(bool avatar) => setState(() {
    _imageError.remove(avatar);
    if (avatar) {
      _avatar = const _Picture();
    } else {
      _banner = const _Picture();
    }
  });

  bool get _linkInvalid => !PageProfileUpdate.linkValid(_link.text);

  Future<void> _save() async {
    if (_linkInvalid || _progress.isNotEmpty || _saving) return;
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final bio = _bio.text.trim();
    final link = _link.text.trim();
    setState(() => _saving = true);
    try {
      await _api.savePageProfile(
        PageProfileUpdate(
          bio: bio.isEmpty ? null : bio,
          websiteUrl: link.isEmpty ? null : link,
          avatarPublicId: _avatar.key,
          bannerPublicId: _banner.key,
        ),
      );
      messenger.showSnackBar(SnackBar(content: Text(l.profileSaved)));
      if (mounted) navigator.pop(true);
    } on ApiFailure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(failureText(l, failure))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final loaded = _loaded;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.memberEditProfile),
        actions: [
          if (loaded != null)
            TextButton(
              key: const Key('profile-save'),
              onPressed: _linkInvalid || _progress.isNotEmpty || _saving
                  ? null
                  : _save,
              child: Text(l.profileSave),
            ),
        ],
      ),
      body: switch ((loaded, _loadFailure)) {
        (null, final failure?) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  failureText(l, failure),
                  textAlign: TextAlign.center,
                ),
              ),
              TextButton(onPressed: _load, child: Text(l.commonRetry)),
            ],
          ),
        ),
        (null, _) => const Center(child: CircularProgressIndicator()),
        (_?, _) => ListView(
          key: const Key('profile-form'),
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              l.profileEditHint,
              style: text.bodySmall?.copyWith(color: cp.muted),
            ),
            const SizedBox(height: 16),
            _imageField(
              l,
              avatar: false,
              label: l.profileBanner,
              preview: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 3,
                  child: _image(_banner, ColoredBox(color: cp.raised)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _imageField(
              l,
              avatar: true,
              label: l.profileAvatar,
              preview: ClipOval(
                child: SizedBox.square(
                  dimension: 72,
                  child: _image(
                    _avatar,
                    ColoredBox(
                      color: cp.raised,
                      child: Icon(Icons.person_outline, color: cp.muted),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('profile-bio'),
              controller: _bio,
              maxLength: PageProfileUpdate.bioMax,
              minLines: 3,
              maxLines: 6,
              decoration: InputDecoration(
                labelText: l.profileBio,
                hintText: l.profileBioHint,
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('profile-link'),
              controller: _link,
              keyboardType: TextInputType.url,
              maxLength: PageProfileUpdate.linkMax,
              decoration: InputDecoration(
                labelText: l.profileLink,
                hintText: 'https://x.com/yourname',
                errorText: _linkInvalid ? l.profileLinkInvalid : null,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.profileNameOnWeb,
              style: text.bodySmall?.copyWith(color: cp.muted),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                key: const Key('profile-name-web'),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () =>
                    unawaited(ref.read(webLinksProvider).open('/profile')),
                child: Text(l.accountProfileLink),
              ),
            ),
          ],
        ),
      },
    );
  }

  Widget _image(_Picture picture, Widget empty) {
    if (picture.localPath case final path?) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => empty,
      );
    }
    if (picture.url case final url? when url.startsWith('https://')) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => empty,
      );
    }
    return empty;
  }

  Widget _imageField(
    AppLocalizations l, {
    required bool avatar,
    required String label,
    required Widget preview,
  }) {
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final picture = avatar ? _avatar : _banner;
    final progress = _progress[avatar];
    final error = _imageError[avatar];
    final name = avatar ? 'avatar' : 'banner';
    final buttons = Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton.icon(
          key: Key('profile-$name-upload'),
          onPressed: progress != null || _saving
              ? null
              : () => unawaited(_choose(avatar)),
          icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
          label: Text(
            progress != null
                ? l.profileUploading(progress)
                : picture.present
                ? l.profileChange
                : l.profileUpload,
          ),
        ),
        if (picture.present && progress == null)
          TextButton.icon(
            key: Key('profile-$name-remove'),
            onPressed: _saving ? null : () => _remove(avatar),
            icon: const Icon(Icons.delete_outline, size: 18),
            label: Text(l.profileRemove),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.labelLarge),
        const SizedBox(height: 8),
        if (avatar)
          Row(
            children: [
              preview,
              const SizedBox(width: 12),
              Expanded(child: buttons),
            ],
          )
        else ...[
          preview,
          const SizedBox(height: 8),
          buttons,
        ],
        Text(
          error ?? l.profileImageFormats,
          key: Key('profile-$name-note'),
          style: text.bodySmall?.copyWith(
            color: error == null
                ? cp.muted
                : Theme.of(context).colorScheme.error,
          ),
        ),
      ],
    );
  }
}

class _TooLarge implements Exception {
  const _TooLarge(this.max);

  final int max;
}
