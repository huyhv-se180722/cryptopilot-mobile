import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../i18n/app_localizations.dart';
import '../theme/cp_colors.dart';

/// Nothing to show: the icon inside a dashed diamond above one sentence,
/// centred (D-163, look of D-168), with at most one [action] under it.
/// [inline] is the smaller form for a section inside a screen.
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.inline = false,
    this.action,
    super.key,
  });

  final String message;
  final IconData icon;
  final bool inline;

  /// One way forward, such as "Browse markets"; a button keeps its own
  /// 48 dp touch target.
  final Widget? action;

  @override
  Widget build(BuildContext context) =>
      _StateBody(message: message, icon: icon, inline: inline, action: action);
}

/// A load that failed: the same diamond with [icon], the [message] (the
/// caller maps the failure to its MSG text) and a "Try again" button
/// (D-168). Replaces the per-screen retry blocks as screens are restyled.
class ErrorState extends StatelessWidget {
  const ErrorState({
    required this.message,
    required this.onRetry,
    this.icon = Icons.cloud_off_outlined,
    this.inline = false,
    this.retryKey,
    super.key,
  });

  final String message;
  final VoidCallback onRetry;
  final IconData icon;
  final bool inline;

  /// A key on the retry button, for a caller's test.
  final Key? retryKey;

  @override
  Widget build(BuildContext context) => _StateBody(
    message: message,
    icon: icon,
    inline: inline,
    liveRegion: true,
    action: OutlinedButton(
      key: retryKey,
      onPressed: onRetry,
      child: Text(AppLocalizations.of(context).commonRetry),
    ),
  );
}

class _StateBody extends StatelessWidget {
  const _StateBody({
    required this.message,
    required this.icon,
    required this.inline,
    this.action,
    this.liveRegion = false,
  });

  final String message;
  final IconData icon;
  final bool inline;
  final Widget? action;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final cp = context.cp;
    final text = Theme.of(context).textTheme;
    final box = inline ? 40.0 : 52.0;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: inline ? 16 : 32, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: box * 1.42,
            child: CustomPaint(
              // Decorative: the message says what the state is.
              painter: _DashedDiamondPainter(color: cp.borderStrong),
              child: Center(
                child: Icon(icon, size: inline ? 20 : 24, color: cp.muted),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Semantics(
            liveRegion: liveRegion,
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: (inline ? text.bodySmall : text.bodyMedium)?.copyWith(
                color: cp.muted,
              ),
            ),
          ),
          if (action != null) ...[SizedBox(height: inline ? 8 : 16), action!],
        ],
      ),
    );
  }
}

class _DashedDiamondPainter extends CustomPainter {
  _DashedDiamondPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 1;
    final corners = [
      Offset(c.dx, c.dy - r),
      Offset(c.dx + r, c.dy),
      Offset(c.dx, c.dy + r),
      Offset(c.dx - r, c.dy),
    ];
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    const dash = 4.0, gap = 3.5;
    for (var i = 0; i < 4; i++) {
      final a = corners[i], b = corners[(i + 1) % 4];
      final length = (b - a).distance;
      final dir = (b - a) / length;
      for (var d = 0.0; d < length; d += dash + gap) {
        canvas.drawLine(
          a + dir * d,
          a + dir * math.min(d + dash, length),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_DashedDiamondPainter old) => old.color != color;
}
