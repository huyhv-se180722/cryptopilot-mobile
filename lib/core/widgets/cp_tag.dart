import 'package:flutter/material.dart';

import '../theme/cp_colors.dart';
import '../theme/cp_tokens.dart';

/// A short status or market word on a tinted ground, coloured text, sentence
/// case: one look for plan, position, alert and journal states (D-163). The
/// word carries the meaning, never the colour alone.
class CpTag extends StatelessWidget {
  const CpTag(this.text, {this.color, this.textKey, super.key});

  final String text;

  /// A key on the word itself, for a caller that reads it back.
  final Key? textKey;

  /// The tint and text colour; muted when null.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? context.cp.muted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        // Light: 10 % keeps the brand blue word at 4.5:1 or more on its
        // tint (14 % gave 4.2:1); dark keeps 14 % (T-167).
        color: tint.withValues(
          alpha: Theme.of(context).brightness == Brightness.light ? 0.10 : 0.14,
        ),
        borderRadius: BorderRadius.circular(CpRadius.tag),
      ),
      child: Text(
        text,
        key: textKey,
        maxLines: 1,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: tint,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
