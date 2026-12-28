import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'glass.dart';
import 'tokens.dart';

/// The parent owns routing. Only the moving notch has local state.
class SeenNotchBar extends StatefulWidget {
  const SeenNotchBar({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
    this.vertical = false,
  }) : assert(items.length >= 2 && selected >= 0 && selected < items.length);

  final List<NavigationDestination> items;
  final int selected;
  final ValueChanged<int>? onSelect;
  final bool vertical;

  @override
  State<SeenNotchBar> createState() => _SeenNotchBarState();
}

typedef _Pose = ({double position, int symbol, double opacity});

class _SeenNotchBarState extends State<SeenNotchBar>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
    value: 1,
  );
  late _Pose _start = _rest(widget.selected);
  int? _pressed;
  bool _reduced = false;

  static _Pose _rest(int i) =>
      (position: i.toDouble(), symbol: i, opacity: 1.0);

  // Capture both the moving centre and the dominant glyph on interruption.
  (double, double) _fade(double t, int target) {
    final incoming = ((t - .45) / .35).clamp(0.0, 1.0);
    if (_start.symbol == target)
      return (0.0, math.max(_start.opacity, incoming));
    return (_start.opacity * (1 - ((t - .2) / .3).clamp(0.0, 1.0)), incoming);
  }

  _Pose _at(int target) {
    final t = _clock.value;
    final (a, b) = _fade(t, target);
    return (
      position:
          _start.position +
          (target - _start.position) * Curves.easeInOutCubic.transform(t),
      symbol: b >= a ? target : _start.symbol,
      opacity: math.max(a, b),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = SeenMotion.reduced(context);
    if (_reduced) _clock.value = 1;
  }

  @override
  void didUpdateWidget(SeenNotchBar old) {
    super.didUpdateWidget(old);
    if (old.items.length != widget.items.length ||
        old.vertical != widget.vertical ||
        _reduced) {
      _start = _rest(widget.selected);
      _clock.value = 1;
      _pressed = null;
    } else if (old.selected != widget.selected) {
      _start = _at(old.selected);
      _clock.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rail = widget.vertical;
    final style = Theme.of(context).textTheme.labelSmall!.copyWith(
      fontSize: 11,
      height: 1.15,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    );
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    double line = 0, longest = 0;
    for (final item in widget.items) {
      painter.text = TextSpan(text: item.label, style: style);
      painter.layout();
      line = math.max(line, painter.height.ceilToDouble());
      longest = math.max(longest, painter.width);
    }
    painter.dispose();
    final body = rail
        ? (longest + 24).clamp(72.0, 92.0)
        : math.max(58.0, 44 + line);
    final cross = body + 24;
    return SizedBox(
      width: rail ? cross : null,
      height: rail ? null : cross,
      child: LayoutBuilder(
        builder: (context, box) {
          final count = widget.items.length;
          final length = rail ? box.maxHeight : box.maxWidth;
          final layout = _BarLayout(length, count, rail, line);
          final extent = layout.extent;
          final step = layout.step;
          double axis(double i) => layout.center(i);
          Offset point(double along, double depth) => rail
              ? Offset(rtl ? depth : cross - depth, along)
              : Offset(rtl ? extent - along : along, depth);
          Widget frame(BuildContext context, Widget? child) {
            final colors = Theme.of(context).colorScheme;
            final active = colors.primary;
            final dark = colors.brightness == Brightness.dark;
            final glass = SeenStyle.glass(context);
            final target = widget.selected;
            final pos = _at(target).position;
            final moving = axis(pos);
            final center = point(moving, 21);
            final from = _start.symbol;
            final (a, b) = _fade(_clock.value, target);
            final path = _Notch.path(
              extent,
              body,
              rail || !rtl ? moving : extent - moving,
            );
            final plate = CustomPaint(
              foregroundPainter: glass ? _Plate(path, colors, true) : null,
              painter: glass ? null : _Plate(path, colors, false),
              child: glass
                  ? ClipPath(
                      clipper: _Clip(path),
                      // Keep all rectangular lens edges outside the visible path.
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: const [
                          Positioned(
                            left: -16,
                            right: -16,
                            top: 8,
                            bottom: -16,
                            child: SeenGlass(
                              radius: 0,
                              child: SizedBox.expand(),
                            ),
                          ),
                        ],
                      ),
                    )
                  : const SizedBox.expand(),
            );
            Widget place(
              Offset at,
              double width,
              double height,
              Widget child,
            ) => Positioned.fromRect(
              rect: Rect.fromCenter(center: at, width: width, height: height),
              child: child,
            );
            Widget icon(
              int i,
              Offset at,
              Color color,
              double opacity, {
              bool raised = false,
            }) {
              final item = widget.items[i];
              return place(
                at,
                40,
                40,
                Center(
                  child: Opacity(
                    opacity: opacity,
                    child: Transform.scale(
                      scale: _pressed == i ? 0.9 : 1,
                      child: IconTheme(
                        data: IconThemeData(size: 24, color: color),
                        child: raised
                            ? item.selectedIcon ?? item.icon
                            : item.icon,
                      ),
                    ),
                  ),
                ),
              );
            }

            final labelWidth = rail ? body - 12 : step - 4;
            List<Widget> slot(int i) {
              final v = (1 - (pos - i).abs() / .55).clamp(0.0, 1.0);
              final emphasis =
                  v * v * (3 - 2 * v) * (i == target || i == from ? 1 : .4);
              final color = Color.lerp(
                colors.onSurfaceVariant,
                active,
                emphasis,
              )!;
              final opacity = i == target
                  ? 1 - b
                  : i == from
                  ? 1 - a
                  : 1.0;
              final x = axis(i.toDouble());
              return [
                if (opacity > .01)
                  icon(
                    i,
                    point(
                      x,
                      rail ? 24 + body / 2 : 44 - (i == from ? 6 * a : 0),
                    ),
                    color,
                    opacity,
                  ),
                place(
                  point(
                    rail ? x + 15 + line / 2 : x,
                    rail ? 24 + body / 2 : 59 + line / 2,
                  ),
                  labelWidth,
                  rail ? math.min(step - 29, line * 2) : line,
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.items[i].label,
                      maxLines: 1,
                      style: style.copyWith(color: color),
                    ),
                  ),
                ),
              ];
            }

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: RotatedBox(
                    quarterTurns: rail ? (rtl ? 3 : 1) : 0,
                    child: rail && rtl
                        ? Transform.flip(flipX: true, child: plate)
                        : plate,
                  ),
                ),
                for (var i = 0; i < count; i++) ...slot(i),
                place(
                  center,
                  2 * _Notch.button,
                  2 * _Notch.button,
                  CustomPaint(
                    key: const ValueKey('seen-floating-button'),
                    painter: _Button(active, colors.surface, dark),
                  ),
                ),
                if (a > .01) icon(from, center, active, a, raised: true),
                if (b > .01) icon(target, center, active, b, raised: true),
              ],
            );
          }

          Widget hitArea(int i) {
            final span = rail ? step : cross;
            final breadth = rail ? cross : step;
            final item = widget.items[i];
            final enabled = widget.onSelect != null && item.enabled;
            return Positioned.fromRect(
              rect: Rect.fromCenter(
                center: point(axis(i.toDouble()), cross / 2),
                width: breadth,
                height: span,
              ),
              child: Semantics(
                key: ValueKey('seen-tab-$i'),
                container: true,
                button: true,
                selected: i == widget.selected,
                enabled: enabled,
                label: item.label,
                child: Tooltip(
                  message: item.tooltip ?? item.label,
                  excludeFromSemantics: true,
                  child: InkWell(
                    onHighlightChanged: (down) {
                      if (mounted) setState(() => _pressed = down ? i : null);
                    },
                    onTap: enabled ? () => widget.onSelect!(i) : null,
                    splashFactory: NoSplash.splashFactory,
                    highlightColor: Colors.transparent,
                  ),
                ),
              ),
            );
          }

          final inner = SizedBox(
            width: rail ? cross : extent,
            height: rail ? extent : cross,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: IgnorePointer(
                      child: RepaintBoundary(
                        child: AnimatedBuilder(
                          animation: _clock,
                          builder: frame,
                        ),
                      ),
                    ),
                  ),
                ),
                for (var i = 0; i < count; i++) hitArea(i),
              ],
            ),
          );
          if (extent == length) return inner;
          return SingleChildScrollView(
            scrollDirection: rail ? Axis.vertical : Axis.horizontal,
            child: inner,
          );
        },
      ),
    );
  }
}

/// One grid drives paint, text, touch and semantics. Scroll only when the
/// minimum usable cells cannot fit, including tall labels on the rail.
class _BarLayout {
  _BarLayout(double length, int count, bool rail, double line)
    : extent = math.max(
        length,
        count * (rail ? math.max(68.0, 32 + line * 2) : 56.0),
      ),
      _count = count;

  final double extent;
  final int _count;
  double get step => extent / _count;
  double center(double index) => (index + .5) * step;
}

abstract final class _Notch {
  static const button = 24.0 * .8;
  static const radius = button + 4;
  static const angle = 35 * math.pi / 180;
  static final ex = radius * math.cos(angle);
  static final ey = radius * math.sin(angle) - 3;
  static final qx = ex + ey * math.tan(angle);
  static final half = qx + 10;

  // The quadratic shoulders meet the circular arc at its tangent.
  static Path path(double w, double height, double x) {
    const top = 24.0;
    const corner = 24.0;
    const r = Radius.circular(corner);
    final bottom = top + height;
    // Merge the shoulder into the end cap near the first and last cell.
    // The controls at ±qx keep both joins tangent to the circular recess.
    // Shorten each cap continuously as the recess approaches it. The two
    // quadratic segments share a horizontal tangent at the top.
    final left = math.min(corner, (x - qx) * .72);
    final right = math.min(corner, (w - x - qx) * .72);
    final p = Path()
      ..moveTo(0, top + corner)
      ..quadraticBezierTo(0, top, left, top)
      ..lineTo(math.max(left, x - half), top)
      ..quadraticBezierTo(x - qx, top, x - ex, top + ey)
      ..arcToPoint(
        Offset(x + ex, top + ey),
        radius: const Radius.circular(radius),
        clockwise: false,
      )
      ..quadraticBezierTo(x + qx, top, math.min(w - right, x + half), top)
      ..lineTo(w - right, top)
      ..quadraticBezierTo(w, top, w, top + corner);
    return p
      ..lineTo(w, bottom - corner)
      ..arcToPoint(Offset(w - corner, bottom), radius: r)
      ..lineTo(corner, bottom)
      ..arcToPoint(Offset(0, bottom - corner), radius: r)
      ..close();
  }
}

class _Clip extends CustomClipper<Path> {
  const _Clip(this.path);
  final Path path;
  @override
  Path getClip(Size size) => path;
  @override
  bool shouldReclip(_Clip old) => old.path != path;
}

class _Plate extends CustomPainter {
  const _Plate(this.path, this.colors, this.glass);
  final Path path;
  final ColorScheme colors;
  final bool glass;
  @override
  void paint(Canvas canvas, Size size) {
    if (!glass) {
      canvas.drawPath(path, Paint()..color = colors.surface);
    }
    canvas.save();
    canvas.clipPath(path);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = colors.outlineVariant,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Plate old) =>
      old.path != path || colors != old.colors || glass != old.glass;
}

class _Button extends CustomPainter {
  const _Button(this.accent, this.base, this.dark);
  final Color accent, base;
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Color.alphaBlend(
          accent.withValues(alpha: dark ? 0.30 : .16),
          base,
        ),
    );
    canvas.drawCircle(
      center,
      radius - .6,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = accent.withValues(alpha: .5),
    );
  }

  @override
  bool shouldRepaint(_Button old) =>
      old.accent != accent || old.base != base || old.dark != dark;
}
