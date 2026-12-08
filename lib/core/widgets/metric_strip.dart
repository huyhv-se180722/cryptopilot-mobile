import 'package:flutter/material.dart';

import '../theme/cp_colors.dart';
import '../theme/cp_tokens.dart';

/// One cell of a [MetricStrip].
class Metric {
  const Metric(this.label, this.value, {this.valueColor, this.valueKey});

  final String label;
  final String value;
  final Color? valueColor;
  final Key? valueKey;
}

/// Two or three figures side by side in one hairline group (D-168): Cash /
/// In orders / Coins value, Plans closed / Win rate / Net P/L.
class MetricStrip extends StatelessWidget {
  /// Two or three [metrics]; more would not fit 360 dp.
  const MetricStrip(this.metrics, {super.key});

  final List<Metric> metrics;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: cp.border),
        borderRadius: BorderRadius.circular(CpRadius.group),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, m) in metrics.indexed) ...[
              if (i > 0) VerticalDivider(width: 1, color: cp.border),
              Expanded(
                child: Semantics(
                  container: true,
                  child: Padding(
                    padding: const EdgeInsets.all(CpSpace.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.label,
                          maxLines: 2,
                          style: text.bodySmall?.copyWith(color: cp.faint),
                        ),
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            m.value,
                            key: m.valueKey,
                            maxLines: 1,
                            style: CpText.numbers(
                              text.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: m.valueColor ?? cp.text,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
