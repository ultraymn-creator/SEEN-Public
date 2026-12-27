import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// Decisions that depend on the space the window really has, not on the
/// device type. Split screen and landscape therefore follow the same rules.
class SeenWindow {
  const SeenWindow(this.size);
  factory SeenWindow.of(BuildContext context) =>
      SeenWindow(MediaQuery.sizeOf(context));
  final Size size;

  /// Side navigation from tablets up, and on phones held sideways where a
  /// bottom bar would take too much of the height.
  bool get rail =>
      size.width >= 760 || (size.width >= 600 && size.height < 480);
  bool get tight => size.width < 360;

  /// Side margin of a page.
  double get margin => switch (size.width) {
    < 360 => 12,
    < 600 => 14,
    < 840 => 20,
    _ => 24,
  };

  /// Columns that fit [width] without going under [minimum]. Large text needs
  /// wider cells, so the minimum follows the text scale.
  static int columns(
    BuildContext context,
    double width, {
    required double minimum,
    double gap = SeenSpace.m,
    int maximum = 6,
  }) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final cell = minimum * (scale > 1.25 ? math.min(scale * 1.25, 2) : 1);
    return ((width + gap) / (cell + gap)).floor().clamp(1, maximum);
  }

  static bool largeText(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(14) > 17;
}

/// Keeps content at a readable width and centred on wide windows.
class SeenBody extends StatelessWidget {
  const SeenBody({
    super.key,
    this.width = SeenSize.reading,
    this.shrink = false,
    required this.child,
  });
  final double width;

  /// Takes only the height of its child, for bars under a page.
  final bool shrink;
  final Widget child;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: shrink ? 1 : null,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );
}
