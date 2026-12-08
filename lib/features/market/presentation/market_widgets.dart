import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/format/decimal_format.dart';
import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/cp_colors.dart';
import '../../../core/theme/cp_tokens.dart';

/// "● Live" / "● Delayed" (CR-09).
class LiveBadge extends StatelessWidget {
  const LiveBadge({required this.delayed, super.key});

  final bool delayed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final color = delayed ? context.cp.warning : context.cp.positive;
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 4),
          Text(
            delayed ? l.marketDelayed : l.marketLive,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

/// The 24 h change on a filled pill, sign always shown (up green, down red).
class ChangePill extends StatelessWidget {
  const ChangePill({required this.percent, this.width = 84, super.key});

  final String? percent;
  final double width;

  @override
  Widget build(BuildContext context) {
    final direction = directionOf(percent);
    final background = switch (direction) {
      Direction.up => context.cp.positive,
      Direction.down => context.cp.negative,
      Direction.flat => context.cp.raised,
    };
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(CpRadius.tag),
      ),
      alignment: Alignment.center,
      child: Text(
        formatSignedPercent(percent),
        style: TextStyle(
          color: switch (direction) {
            Direction.up => context.cp.onPositive,
            Direction.down => context.cp.onNegative,
            Direction.flat => context.cp.text,
          },
          fontWeight: FontWeight.w600,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// The change as coloured text with an arrow (D-163, list style): ▲ green
/// up, ▼ red down, no arrow when flat; the sign is always written, so the
/// colour is never the only signal.
class ChangeText extends StatelessWidget {
  const ChangeText({required this.percent, this.style, super.key});

  final String? percent;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final text = formatSignedPercent(percent);
    // By the written sign, so "0.00%" from 0.001 gets no arrow either.
    final direction = text.startsWith('+')
        ? Direction.up
        : text.startsWith('−')
        ? Direction.down
        : Direction.flat;
    final color = switch (direction) {
      Direction.up => context.cp.positive,
      Direction.down => context.cp.negative,
      Direction.flat => context.cp.muted,
    };
    final base = style ?? Theme.of(context).textTheme.bodySmall;
    final size = base?.fontSize ?? 12;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (direction != Direction.flat)
          Icon(
            direction == Direction.up
                ? Icons.arrow_drop_up
                : Icons.arrow_drop_down,
            size: size + 6,
            color: color,
          ),
        Text(
          text,
          maxLines: 1,
          style: base?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// Text coloured by the sign of [percent], with the sign written.
class SignedPercentText extends StatelessWidget {
  const SignedPercentText(this.percent, {this.style, super.key});

  final String? percent;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final color = switch (directionOf(percent)) {
      Direction.up => context.cp.positive,
      Direction.down => context.cp.negative,
      Direction.flat => context.cp.muted,
    };
    return Text(
      formatSignedPercent(percent),
      style: (style ?? const TextStyle()).copyWith(color: color),
    );
  }
}

/// hh:mm:ss until [until], ticking every second (funding countdown, BR-11).
class Countdown extends StatefulWidget {
  const Countdown({
    required this.until,
    required this.now,
    this.style,
    super.key,
  });

  final DateTime until;
  final DateTime Function() now;
  final TextStyle? style;

  @override
  State<Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<Countdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var left = widget.until.difference(widget.now());
    if (left.isNegative) left = Duration.zero;
    String two(int n) => n.toString().padLeft(2, '0');
    return Text(
      '${two(left.inHours)}:${two(left.inMinutes % 60)}:${two(left.inSeconds % 60)}',
      style: widget.style,
    );
  }
}

/// Rows of grey bars while a list loads (shape of a market row).
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ListView.builder(
    physics: const NeverScrollableScrollPhysics(),
    itemCount: 8,
    itemBuilder: (_, _) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          _bar(context, 90),
          const Spacer(),
          _bar(context, 70),
          const SizedBox(width: 12),
          _bar(context, 84),
        ],
      ),
    ),
  );

  Widget _bar(BuildContext context, double width) => Container(
    width: width,
    height: 16,
    decoration: BoxDecoration(
      color: context.cp.raised,
      borderRadius: BorderRadius.circular(CpRadius.tag),
    ),
  );
}

/// A coin's logo ([url], `logoUrl` of its pair), or its first two letters
/// while it loads, when there is none or when it fails, as the web's
/// `CoinLogo`. Decorative: the symbol is always written next to it.
class CoinLogo extends StatelessWidget {
  const CoinLogo({required this.symbol, this.url, this.size = 28, super.key});

  final String symbol;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    final letters = Container(
      key: const Key('coin-letters'),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: cp.raised,
        shape: BoxShape.circle,
        border: Border.all(color: cp.border),
      ),
      child: Text(
        symbol.length > 2 ? symbol.substring(0, 2) : symbol,
        style: TextStyle(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          color: cp.muted,
        ),
      ),
    );
    final address = url;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: address == null
            ? letters
            // On the raised tint with a ring, as the web: a dark logo
            // (XRP) stays visible on the dark theme (device check).
            : DecoratedBox(
                key: const Key('coin-frame'),
                decoration: BoxDecoration(
                  color: cp.raised,
                  shape: BoxShape.circle,
                  border: Border.all(color: cp.border),
                ),
                child: ClipOval(
                  child: Image.network(
                    address,
                    key: const Key('coin-image'),
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    cacheWidth: (size * 3).round(),
                    frameBuilder: (_, child, frame, sync) =>
                        sync || frame != null ? child : letters,
                    errorBuilder: (_, _, _) => letters,
                  ),
                ),
              ),
      ),
    );
  }
}
