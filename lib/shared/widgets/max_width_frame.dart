import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Keeps the app at a phone-like width on large screens (iPad), centred on the
/// scaffold background. The layouts were designed for phones and stretch
/// awkwardly past ~700pt. Phones are untouched.
///
/// MediaQuery is narrowed too, so widgets that size themselves from
/// `MediaQuery.sizeOf` (sheets, dialogs, charts) see the framed width.
class MaxWidthFrame extends StatelessWidget {
  const MaxWidthFrame({super.key, required this.child});

  final Widget child;

  static const double maxWidth = 640;
  static const double _breakpoint = 700;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (mq.size.width <= _breakpoint) return child;

    final width = math.min(maxWidth, mq.size.width);
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(
        child: SizedBox(
          width: width,
          child: MediaQuery(
            data: mq.copyWith(size: Size(width, mq.size.height)),
            child: ClipRect(child: child),
          ),
        ),
      ),
    );
  }
}
