import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/message_text.dart';
import '../../../core/format/decimal_format.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/theme/cp_tokens.dart';
import '../../community/domain/community.dart' show Author;
import '../../community/presentation/community_widgets.dart' show MemberAvatar;
import '../application/profile_controller.dart';
import '../domain/profile.dart';
import 'profile_labels.dart';
import 'risk_questionnaire_sheet.dart';

/// SCR-07 Profile and settings (SRS 3.2.5) as the web's `/profile` (T-156):
/// the Profile tab (identity, trading defaults, risk profile and its
/// questionnaire) and the Security tab, which the router passes in from the
/// auth feature. The notification switches stay on the account screen; the
/// subscription is T-160.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.security, super.key});

  final Widget security;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.profileTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l.profileTabProfile),
              Tab(text: l.profileTabSecurity),
            ],
          ),
        ),
        body: TabBarView(children: [const _ProfileTab(), security]),
      ),
    );
  }
}

class _ProfileTab extends ConsumerWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(profileControllerProvider);
    final profile = state.profile;
    final risk = state.risk;
    if (profile == null || risk == null) {
      if (state.loadFailure case final failure?) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(failureText(l, failure), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: ref.read(profileControllerProvider.notifier).load,
                  child: Text(l.commonRetry),
                ),
              ],
            ),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        CpSpace.page,
        CpSpace.lg,
        CpSpace.page,
        CpSpace.xl + 8,
      ),
      children: [
        _ProfileForm(profile: profile),
        _RiskSection(risk: risk),
      ],
    );
  }
}

/// The title of a group of the form (v4, D-168): a hairline above every
/// group but the first, the title, and its hint in the quiet colour.
class _Heading extends StatelessWidget {
  const _Heading({required this.title, this.hint, this.divided = false});

  final String title;
  final String? hint;
  final bool divided;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cp = context.cp;
    return Container(
      margin: EdgeInsets.only(
        top: divided ? CpSpace.xl : 0,
        bottom: CpSpace.md,
      ),
      padding: EdgeInsets.only(top: divided ? CpSpace.xl : 0),
      decoration: divided
          ? BoxDecoration(
              border: Border(top: BorderSide(color: cp.border)),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          if (hint case final hint?) ...[
            const SizedBox(height: CpSpace.xs),
            Text(hint, style: text.bodySmall?.copyWith(color: cp.muted)),
          ],
        ],
      ),
    );
  }
}

/// A failed save, in the place of the form it belongs to.
/// The avatar of the Profile tab (UC-06, SRS 3.2.5, D-99; web `08d337b`):
/// picked, uploaded and saved at once; removed the same way. The member
/// page's other fields stay as they are.
class _AvatarBlock extends ConsumerWidget {
  const _AvatarBlock({required this.profile, required this.state});

  final Profile profile;
  final ProfileState state;

  static String _megabytes(int bytes) {
    final mb = bytes / (1024 * 1024);
    return '${mb == mb.roundToDouble() ? mb.round() : mb.toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final controller = ref.read(profileControllerProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    final busy = state.avatarBusy;
    final progress = state.avatarProgress;
    final error = switch ((state.avatarTooLarge, state.avatarFailure)) {
      (final int max, _) => l.msg32(_megabytes(max)),
      (_, final failure?) => failureText(l, failure),
      _ => null,
    };
    Future<void> run(Future<bool> Function() action, String done) async {
      if (await action()) {
        messenger.showSnackBar(SnackBar(content: Text(done)));
      }
    }

    return Row(
      key: const Key('profile-avatar'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MemberAvatar(
          author: Author(
            userId: '',
            displayName: profile.displayName,
            avatarUrl: profile.avatarUrl,
          ),
          size: 72,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  OutlinedButton.icon(
                    key: const Key('profile-avatar-upload'),
                    onPressed: busy
                        ? null
                        : () => run(
                            controller.uploadAvatar,
                            l.profileAvatarSaved,
                          ),
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(
                      progress != null
                          ? l.profileAvatarUploading((progress * 100).round())
                          : profile.hasAvatar
                          ? l.profileAvatarChange
                          : l.profileAvatarUpload,
                    ),
                  ),
                  if (profile.hasAvatar)
                    TextButton.icon(
                      key: const Key('profile-avatar-remove'),
                      onPressed: busy
                          ? null
                          : () => run(
                              controller.removeAvatar,
                              l.profileAvatarRemoved,
                            ),
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l.profileAvatarRemove),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l.profileAvatarFormats,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      error,
                      key: const Key('profile-avatar-error'),
                      style: TextStyle(color: context.cp.negative),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Semantics(
      liveRegion: true,
      child: Text(message, style: TextStyle(color: context.cp.negative)),
    ),
  );
}

/// Identity and trading defaults (UC-06): every field is sent on save, an
/// empty default as null.
class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile});

  final Profile profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  late final _name = TextEditingController(text: widget.profile.displayName);
  late final _capital = TextEditingController(
    text: editableDecimal(widget.profile.defaultCapital),
  );
  late final _risk = TextEditingController(
    text: editableDecimal(widget.profile.defaultRiskPercent),
  );
  late TradingStyle? _style = widget.profile.tradingStyle;

  @override
  void dispose() {
    _name.dispose();
    _capital.dispose();
    _risk.dispose();
    super.dispose();
  }

  bool get _dirty {
    final p = widget.profile;
    return _name.text.trim() != p.displayName ||
        _capital.text.trim() != editableDecimal(p.defaultCapital) ||
        _risk.text.trim() != editableDecimal(p.defaultRiskPercent) ||
        _style != p.tradingStyle;
  }

  @override
  void didUpdateWidget(_ProfileForm old) {
    super.didUpdateWidget(old);
    // After a save the server's values are the form's again.
    if (old.profile != widget.profile) {
      _name.text = widget.profile.displayName;
      _capital.text = editableDecimal(widget.profile.defaultCapital);
      _risk.text = editableDecimal(widget.profile.defaultRiskPercent);
      _style = widget.profile.tradingStyle;
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    FocusScope.of(context).unfocus();
    final saved = await ref
        .read(profileControllerProvider.notifier)
        .save(
          displayName: _name.text,
          defaultCapital: _capital.text,
          defaultRiskPercent: _risk.text,
          tradingStyle: _style,
        );
    if (saved) messenger.showSnackBar(SnackBar(content: Text(l.msg14)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final state = ref.watch(profileControllerProvider);
    final profile = widget.profile;

    String? fieldError(
      String field,
      String label, [
      ({String min, String max})? range,
    ]) => switch (state.fieldErrors[field]) {
      null => null,
      'MSG15' when range != null => l.msg15(label, range.min, range.max),
      final code => messageText(l, code, field: label),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(title: l.profileIdentityTitle),
        if (state.saveFailure case final failure?)
          _Failure(message: failureText(l, failure)),
        _AvatarBlock(profile: profile, state: state),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('profile-name'),
                controller: _name,
                maxLength: 50,
                enabled: !state.saving,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l.authDisplayNameLabel,
                  counterText: '',
                  errorText: fieldError('displayName', l.authDisplayNameField),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextFormField(
          key: const Key('profile-email'),
          initialValue: profile.email,
          readOnly: true,
          decoration: InputDecoration(
            labelText: l.authEmailLabel,
            helperText: l.profileEmailHint,
            filled: true,
            fillColor: cp.raised,
          ),
        ),
        _Heading(
          title: l.profileDefaultsTitle,
          hint: l.profileDefaultsHint,
          divided: true,
        ),
        TextField(
          key: const Key('profile-capital'),
          controller: _capital,
          enabled: !state.saving,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l.profileCapitalLabel,
            hintText: '1000',
            errorText: fieldError(
              'defaultCapital',
              l.profileCapitalField,
              capitalRange,
            ),
            errorMaxLines: 3,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          key: const Key('profile-risk'),
          controller: _risk,
          enabled: !state.saving,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l.profileRiskPercentLabel,
            hintText: '1',
            helperText: l.profileRiskPercentHint,
            helperMaxLines: 2,
            errorText: fieldError(
              'defaultRiskPercent',
              l.profileRiskPercentField,
              riskPercentRange,
            ),
            errorMaxLines: 2,
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<TradingStyle?>(
          key: const Key('profile-style'),
          initialValue: _style,
          decoration: InputDecoration(
            labelText: l.profileStyleLabel,
            helperText: l.profileStyleHint,
            helperMaxLines: 2,
          ),
          items: [
            DropdownMenuItem(value: null, child: Text(l.profileStyleNone)),
            for (final style in TradingStyle.values)
              DropdownMenuItem(
                value: style,
                child: Text(tradingStyleLabel(l, style)),
              ),
          ],
          onChanged: state.saving
              ? null
              : (style) => setState(() => _style = style),
        ),
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('profile-save'),
          onPressed: state.saving || !_dirty ? null : _save,
          child: state.saving
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l.profileSave),
        ),
      ],
    );
  }
}

/// The risk profile and its BR-66 limits; AGGRESSIVE asks MSG48 first, and
/// the questionnaire only pre-selects a profile (BR-67).
class _RiskSection extends ConsumerStatefulWidget {
  const _RiskSection({required this.risk});

  final RiskProfileParams risk;

  @override
  ConsumerState<_RiskSection> createState() => _RiskSectionState();
}

class _RiskSectionState extends ConsumerState<_RiskSection> {
  late RiskProfile _selected = widget.risk.riskProfile;

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    var confirm = false;
    if (_selected == RiskProfile.aggressive) {
      confirm =
          await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(l.profileRiskConfirmTitle),
              content: Text(l.msg48),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l.commonCancel),
                ),
                FilledButton(
                  key: const Key('risk-confirm-aggressive'),
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(l.profileRiskConfirmAction),
                ),
              ],
            ),
          ) ??
          false;
      if (!confirm || !mounted) return;
    }
    final saved = await ref
        .read(profileControllerProvider.notifier)
        .chooseRisk(_selected, confirmAggressive: confirm);
    if (saved) messenger.showSnackBar(SnackBar(content: Text(l.msg14)));
  }

  Future<void> _questionnaire() async {
    final suggested = await showRiskQuestionnaire(context);
    if (suggested != null && mounted) setState(() => _selected = suggested);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final state = ref.watch(profileControllerProvider);
    final risk = widget.risk;

    Widget param(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: text.bodySmall?.copyWith(color: cp.muted),
            ),
          ),
          Text(value, style: text.bodyMedium),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(
          title: l.profileRiskTitle,
          hint: l.profileRiskHint,
          divided: true,
        ),
        if (state.riskFailure case final failure?)
          _Failure(message: failureText(l, failure)),
        Container(
          padding: const EdgeInsets.all(CpSpace.md),
          decoration: BoxDecoration(
            border: Border.all(color: cp.border),
            borderRadius: BorderRadius.circular(CpRadius.group),
          ),
          child: Column(
            children: [
              param(
                l.profileRiskCurrent,
                riskProfileLabel(l, risk.riskProfile),
              ),
              param(
                l.profileRiskPerTrade,
                l.profilePercentValue(
                  formatDecimal(risk.riskPerTradePercent, 2),
                ),
              ),
              param(
                l.profileMaxLeverage,
                l.profileLeverageValue(risk.maxFuturesLeverage),
              ),
              param(
                l.profileMaxOpenRisk,
                l.profilePercentValue(
                  formatDecimal(risk.maxTotalOpenRiskPercent, 2),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        RadioGroup<RiskProfile>(
          groupValue: _selected,
          onChanged: (value) {
            if (value != null && !state.riskSaving) {
              setState(() => _selected = value);
            }
          },
          child: Column(
            children: [
              for (final profile in RiskProfile.values)
                RadioListTile<RiskProfile>(
                  key: Key('risk-${profile.wire}'),
                  contentPadding: EdgeInsets.zero,
                  value: profile,
                  title: Text(
                    riskProfileLabel(l, profile),
                    style: profile == RiskProfile.aggressive
                        ? TextStyle(color: cp.warning)
                        : null,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        FilledButton(
          key: const Key('risk-save'),
          onPressed: state.riskSaving || _selected == risk.riskProfile
              ? null
              : _save,
          child: state.riskSaving
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l.profileRiskSave),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('risk-questionnaire'),
          onPressed: _questionnaire,
          icon: const Icon(Icons.checklist),
          label: Text(l.profileQuestionnaireOpen),
        ),
      ],
    );
  }
}
