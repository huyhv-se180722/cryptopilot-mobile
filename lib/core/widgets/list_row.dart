import 'package:flutter/material.dart';

import '../theme/cp_colors.dart';
import '../theme/cp_tokens.dart';

/// One row of a v4 list (D-168): leading mark, a title over a subtitle, a
/// trailing value, a hairline under it; at least 60 dp tall and one touch
/// target when [onTap] is set.
class ListRow extends StatelessWidget {
  const ListRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.divider = true,
    this.padding = const EdgeInsets.symmetric(horizontal: CpSpace.page),
    super.key,
  });

  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// The hairline under the row; off for the last row of a group.
  final bool divider;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final row = Padding(
      padding: padding,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: divider ? Border(bottom: BorderSide(color: cp.border)) : null,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: CpSpace.sm + 2),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: CpSpace.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DefaultTextStyle.merge(
                        style: text.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: cp.text,
                        ),
                        child: title,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        DefaultTextStyle.merge(
                          style: text.bodySmall?.copyWith(color: cp.muted),
                          child: subtitle!,
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: CpSpace.md),
                  DefaultTextStyle.merge(
                    style: CpText.numbers(
                      text.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                    ),
                    textAlign: TextAlign.end,
                    child: trailing!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}
