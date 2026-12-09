import 'package:flutter/material.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/theme/cp_tokens.dart';
import '../../../core/widgets/brand_surfaces.dart';
import '../../../core/widgets/brand_logo.dart';
import '../../../core/widgets/language_switch.dart';

/// The frame of SCR-04…06: logo, title, subtitle, form, disclaimer (BR-60).
/// [brand] is the sign-in screen's brand moment (D-168): the dark brand
/// gradient with its diamond facets and the large logo above the form,
/// always on the dark theme so every word reads on the navy.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    required this.title,
    required this.child,
    this.subtitle,
    this.showBack = false,
    this.brand = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final bool showBack;
  final bool brand;

  @override
  Widget build(BuildContext context) {
    if (brand) {
      return Theme(
        data: appTheme(Brightness.dark),
        child: Builder(builder: _build),
      );
    }
    return _build(context);
  }

  Widget _build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final cp = context.cp;
    final body = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!showBack && !brand) ...[
            // The language can change before sign-in, as on the web's
            // public header (D-169).
            const Row(
              children: [
                BrandLogo(height: 36),
                Spacer(),
                LanguageSwitch(compact: true),
              ],
            ),
            const SizedBox(height: CpSpace.xl + 8),
          ],
          Text(title, style: CpText.title.copyWith(color: cp.text)),
          if (subtitle != null) ...[
            const SizedBox(height: CpSpace.sm),
            Text(subtitle!, style: text.bodyMedium?.copyWith(color: cp.muted)),
          ],
          const SizedBox(height: CpSpace.xl),
          child,
          const SizedBox(height: CpSpace.xl + 8),
          Text(l.msg42, style: text.bodySmall?.copyWith(color: cp.muted)),
        ],
      ),
    );
    return Scaffold(
      appBar: showBack ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: brand
                ? const EdgeInsets.only(bottom: CpSpace.xl)
                : const EdgeInsets.fromLTRB(
                    CpSpace.page,
                    CpSpace.xl,
                    CpSpace.page,
                    CpSpace.xl,
                  ),
            child: brand
                ? Column(
                    children: [
                      const _BrandHeader(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          CpSpace.page,
                          CpSpace.xl,
                          CpSpace.page,
                          0,
                        ),
                        child: body,
                      ),
                    ],
                  )
                : body,
          ),
        ),
      ),
    );
  }
}

/// The brand gradient with its facets, the large logo and the language
/// switch: the top of the sign-in screen. Holds no text but the logo, so
/// nothing has to read on the gradient's bright centre.
class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    key: Key('auth-brand'),
    decoration: BoxDecoration(gradient: CpGradients.splash),
    child: CustomPaint(
      painter: FacetPainter(seed: 11, count: 11),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          CpSpace.page,
          CpSpace.sm,
          CpSpace.sm,
          CpSpace.xl + 8,
        ),
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: LanguageSwitch(compact: true),
            ),
            SizedBox(height: CpSpace.lg),
            BrandLogo(height: 64, markOnly: true),
            SizedBox(height: CpSpace.lg),
            // The lettering only: the full logo repeated the mark above
            // (owner 2026-12-08).
            BrandLogo(height: 26, wordmarkOnly: true),
          ],
        ),
      ),
    ),
  );
}

/// An inline message above a form (MSG08, MSG44 …).
class FormBanner extends StatelessWidget {
  const FormBanner({
    required this.message,
    this.positive = false,
    this.action,
    super.key,
  });

  final String message;
  final bool positive;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final color = positive ? context.cp.positive : context.cp.negative;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(CpRadius.input),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(message, style: TextStyle(color: context.cp.text)),
          ),
          ?action,
        ],
      ),
    );
  }
}
