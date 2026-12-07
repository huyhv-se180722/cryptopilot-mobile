import 'package:flutter/material.dart';

import '../theme/cp_colors.dart';
import '../theme/cp_tokens.dart';

/// The label above a group of a v4 screen (D-168): upper-case, small, quiet,
/// with an optional action on the right ("See all", "Edit").
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.label, {
    this.action,
    this.padding = const EdgeInsets.fromLTRB(
      CpSpace.page,
      CpSpace.page,
      CpSpace.page,
      CpSpace.xs,
    ),
    super.key,
  });

  final String label;

  /// A [TextButton] or similar; it keeps its own 48 dp touch target.
  final Widget? action;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                label.toUpperCase(),
                style: CpText.label.copyWith(color: cp.faint),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// The 8 dp band that separates the parts of a v4 screen (D-168), with a
/// hairline above and below.
class SectionBand extends StatelessWidget {
  const SectionBand({super.key});

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    return Container(
      height: CpSpace.band,
      decoration: BoxDecoration(
        color: cp.alt,
        border: Border.symmetric(horizontal: BorderSide(color: cp.border)),
      ),
    );
  }
}
