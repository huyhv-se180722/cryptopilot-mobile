import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/message_text.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../community/domain/community.dart' show Author;
import '../../community/presentation/community_widgets.dart' show MemberAvatar;
import '../application/community_profile_controller.dart';

/// `/profile/community`: Edit profile of the caller's member page (D-99, the
/// web's Edit dialog; from PR #3). Pops with true once saved. The display
/// name stays on the Profile tab (UC-06), linked at the end.
const communityProfileLocation = '/profile/community';

class CommunityProfileScreen extends ConsumerStatefulWidget {
  const CommunityProfileScreen({super.key});

  @override
  ConsumerState<CommunityProfileScreen> createState() =>
      _CommunityProfileScreenState();
}

class _CommunityProfileScreenState
    extends ConsumerState<CommunityProfileScreen> {
  final _bio = TextEditingController();
  final _link = TextEditingController();
  bool _filled = false;

  @override
  void dispose() {
    _bio.dispose();
    _link.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = await ref
        .read(communityProfileProvider.notifier)
        .save(bio: _bio.text, link: _link.text);
    if (!saved || !mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(l.msg14)));
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final cp = context.cp;
    final state = ref.watch(communityProfileProvider);
    final controller = ref.read(communityProfileProvider.notifier);
    final profile = state.profile;
    if (profile != null && !_filled) {
      _filled = true;
      _bio.text = profile.bio ?? '';
      _link.text = profile.websiteUrl ?? '';
    }

    final Widget body;
    if (profile == null) {
      body = switch (state.loadFailure) {
        final failure? => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(failureText(l, failure), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                OutlinedButton(
                  key: const Key('edit-profile-retry'),
                  onPressed: controller.load,
                  child: Text(l.commonRetry),
                ),
              ],
            ),
          ),
        ),
        null => const Center(child: CircularProgressIndicator()),
      };
    } else {
      String? fieldError(String field, String label) =>
          switch (state.fieldErrors[field]) {
            null => null,
            'MSG01' when field == 'websiteUrl' => l.editProfileLinkInvalid,
            final code => messageText(l, code, field: label),
          };
      body = ListView(
        key: const Key('edit-profile'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            l.editProfileDescription,
            style: text.bodyMedium?.copyWith(color: cp.muted),
          ),
          const SizedBox(height: 16),
          _ImageField(
            slot: ProfileImageSlot.banner,
            label: l.editProfileBanner,
            state: state,
            preview: _Banner(image: state.banner),
          ),
          const SizedBox(height: 16),
          _ImageField(
            slot: ProfileImageSlot.avatar,
            label: l.editProfileAvatar,
            state: state,
            preview: _Avatar(image: state.avatar, name: profile.displayName),
          ),
          const SizedBox(height: 24),
          TextField(
            key: const Key('edit-profile-bio'),
            controller: _bio,
            minLines: 3,
            maxLines: 6,
            maxLength: CommunityProfileController.bioMax,
            decoration: InputDecoration(
              labelText: l.editProfileBio,
              hintText: l.editProfileBioHint,
              alignLabelWithHint: true,
              errorText: fieldError('bio', l.editProfileBio),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('edit-profile-link'),
            controller: _link,
            keyboardType: TextInputType.url,
            autocorrect: false,
            maxLength: CommunityProfileController.linkMax,
            decoration: InputDecoration(
              labelText: l.editProfileLink,
              hintText: l.editProfileLinkHint,
              counterText: '',
              errorText: fieldError('websiteUrl', l.editProfileLink),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l.editProfileNameElsewhere,
                style: text.bodySmall?.copyWith(color: cp.muted),
              ),
              TextButton(
                key: const Key('edit-profile-settings'),
                onPressed: () => unawaited(context.push('/profile')),
                child: Text(l.editProfileSettings),
              ),
            ],
          ),
          if (state.saveFailure case final failure?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  failureText(l, failure),
                  key: const Key('edit-profile-failure'),
                  style: TextStyle(color: cp.negative),
                ),
              ),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.editProfileTitle)),
      body: body,
      bottomNavigationBar: profile == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: FilledButton(
                  key: const Key('edit-profile-save'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: state.saving || state.uploading ? null : _save,
                  child: state.saving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l.profileSave),
                ),
              ),
            ),
    );
  }
}

/// A picture of the page with Upload / Change and Remove, its progress
/// while it goes up and the reason it was refused.
class _ImageField extends ConsumerWidget {
  const _ImageField({
    required this.slot,
    required this.label,
    required this.state,
    required this.preview,
  });

  final ProfileImageSlot slot;
  final String label;
  final CommunityProfileState state;
  final Widget preview;

  static String _megabytes(int bytes) {
    final mb = bytes / (1024 * 1024);
    return '${mb == mb.roundToDouble() ? mb.round() : mb.toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final cp = context.cp;
    final controller = ref.read(communityProfileProvider.notifier);
    final image = state.of(slot);
    final progress = state.progress[slot];
    final busy = state.uploading || state.saving;
    final field = slot == ProfileImageSlot.avatar
        ? 'avatarPublicId'
        : 'bannerPublicId';
    final error = switch ((
      state.tooLarge[slot],
      state.imageFailure[slot],
      state.fieldErrors[field],
    )) {
      (final int max, _, _) => l.msg32(_megabytes(max)),
      (_, final failure?, _) => failureText(l, failure),
      (_, _, final code?) => messageText(l, code, field: label),
      _ => null,
    };
    return Column(
      key: Key('edit-profile-${slot.name}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.titleSmall),
        const SizedBox(height: 8),
        preview,
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            OutlinedButton.icon(
              key: Key('edit-profile-${slot.name}-upload'),
              onPressed: busy ? null : () => unawaited(controller.pick(slot)),
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(
                progress != null
                    ? l.profileAvatarUploading((progress * 100).round())
                    : image.present
                    ? l.profileAvatarChange
                    : l.profileAvatarUpload,
              ),
            ),
            if (image.present)
              TextButton.icon(
                key: Key('edit-profile-${slot.name}-remove'),
                onPressed: busy ? null : () => controller.remove(slot),
                icon: const Icon(Icons.delete_outline),
                label: Text(l.profileAvatarRemove),
              ),
          ],
        ),
        Text(
          l.profileAvatarFormats,
          style: text.bodySmall?.copyWith(color: cp.muted),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Semantics(
              liveRegion: true,
              child: Text(
                error,
                key: Key('edit-profile-${slot.name}-error'),
                style: TextStyle(color: cp.negative),
              ),
            ),
          ),
      ],
    );
  }
}

/// The banner as the page will show it: the file just picked, the stored
/// one, or the plain ground when none is set.
class _Banner extends StatelessWidget {
  const _Banner({required this.image});

  final ProfileImage image;

  @override
  Widget build(BuildContext context) {
    // The default banner: the page's own tint, as the member page shows it.
    final none = ColoredBox(color: context.cp.raised);
    final Widget content = switch (image) {
      ProfileImage(localPath: final path?) => Image.file(
        File(path),
        fit: BoxFit.cover,
      ),
      ProfileImage(url: final url?) => Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => none,
      ),
      _ => none,
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(aspectRatio: 3, child: content),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.image, required this.name});

  final ProfileImage image;
  final String name;

  @override
  Widget build(BuildContext context) => switch (image) {
    ProfileImage(localPath: final path?) => CircleAvatar(
      radius: 36,
      backgroundImage: FileImage(File(path)),
    ),
    _ => MemberAvatar(
      author: Author(userId: '', displayName: name, avatarUrl: image.url),
      size: 72,
    ),
  };
}
