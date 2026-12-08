import 'package:flutter/material.dart';

/// The owner-supplied logo (the web's `assets/brand`); the dark variant reads on
/// dark surfaces. [markOnly]: the mark alone; [wordmarkOnly]: the lettering
/// alone, cut from the logo (under a large mark, owner 2026-12-08).
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    this.height = 32,
    this.markOnly = false,
    this.wordmarkOnly = false,
    super.key,
  }) : assert(!(markOnly && wordmarkOnly));

  final double height;
  final bool markOnly;
  final bool wordmarkOnly;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final name = markOnly
        ? 'mark'
        : wordmarkOnly
        ? 'wordmark'
        : 'logo';
    return Image.asset(
      'assets/brand/$name-${dark ? 'dark' : 'light'}.png',
      height: height,
      semanticLabel: 'CryptoPilot',
    );
  }
}
