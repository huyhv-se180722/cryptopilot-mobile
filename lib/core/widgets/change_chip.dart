import 'package:flutter/material.dart';

import '../format/decimal_format.dart';
import '../theme/cp_colors.dart';
import '../theme/cp_tokens.dart';

/// A change ("+2.84%", "−1.06%") in its direction's colour on a quiet tint
/// (D-168): between the solid pill of D-163 and plain coloured text. The
/// text always carries its sign, so colour is never the only cue.
class ChangeChip extends StatelessWidget {
  const ChangeChip(
    this.text, {
    required this.direction,
    this.minWidth = 66,
    super.key,
  });

  /// A decimal percent from the backend, signed and fixed to [places]; the
  /// direction follows the written sign, so "0.00%" from 0.001 is flat.
  factory ChangeChip.percent(
    String? percent, {
    int places = 2,
    double minWidth = 66,
    Key? key,
  }) {
    final text = formatSignedPercent(percent, places: places);
    return ChangeChip(
      text,
      direction: text.startsWith('+')
          ? Direction.up
          : text.startsWith('−')
          ? Direction.down
          : Direction.flat,
      minWidth: minWidth,
      key: key,
    );
  }

  final String text;
  final Direction direction;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    final (fg, bg) = switch (direction) {
      Direction.up => (cp.positive, cp.positiveTint),
      Direction.down => (cp.negative, cp.negativeTint),
      Direction.flat => (cp.muted, cp.raised),
    };
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(CpRadius.tag + 1),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
          child: Text(
            text,
            textAlign: TextAlign.end,
            maxLines: 1,
            style: CpText.numbers(
              Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
