import 'dart:ui' show ImageFilter;

import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'glass_optics.dart';
import 'glass_page.dart';
import 'glass_surface.dart';
import 'glass_theme.dart';
import 'theme_reveal.dart';

/// Visual preference only. Each application has its own platform store.
class SeenStyle {
  static const _key = 'seen.liquid.v1';
  static final _glass = ValueNotifier(false);
  static final _prefs = SharedPreferencesAsync();
  static bool _saving = false;

  /// Before the first frame. The classic style loads no shader at all.
  static Future<void> restore() async {
    try {
      final on = await _prefs.getBool(_key) ?? false;
      if (on) await SeenOptics.load();
      _glass.value = on;
    } catch (_) {
      // The original style remains available without platform storage.
    }
  }

  static Future<void> select(BuildContext context, bool value) async {
    if (_saving || value == _glass.value || SeenThemeReveal.running(context)) {
      return;
    }
    _saving = true;
    void apply() => _glass.value = value;
    try {
      await _prefs.setBool(_key, value);
      if (value) await SeenOptics.load();
      if (!context.mounted) return apply();
      SeenThemeReveal.switchTheme(context, toDark: value, apply: apply);
      // The end of a visit cancels the reveal. The choice still stands.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        WidgetsBinding.instance
          ..addPostFrameCallback((_) => apply())
          ..ensureVisualUpdate();
      });
    } catch (_) {
      if (context.mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              Localizations.localeOf(context).languageCode == 'ar'
                  ? 'تعذّر حفظ نمط الواجهة. حاول مجددًا.'
                  : 'Could not save interface style. Try again.',
            ),
          ),
        );
    } finally {
      _saving = false;
    }
  }

  static bool glass(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Style>()?.glass ?? false;

  static SeenLook look(BuildContext context, SeenSurface kind) => SeenLook.of(
    kind,
    dark: Theme.of(context).brightness == Brightness.dark,
    solid: MediaQuery.highContrastOf(context),
  );

  /// The decoration of a surface that a screen draws itself: [classic] exactly
  /// as it was, or glass of the given [kind]. Null [corners] mean round ends.
  static Decoration box(
    BuildContext context,
    SeenSurface kind, {
    required Decoration classic,
    BorderRadius? corners = SeenCurve.row,
    BorderSide frame = BorderSide.none,
  }) => !glass(context)
      ? classic
      : corners == null
      ? SeenGlassBox.pill(look: look(context, kind), frame: frame)
      : SeenGlassBox(look: look(context, kind), corners: corners, frame: frame);

  /// The style of a button that differs from its theme, or [classic].
  static ButtonStyle? button(
    BuildContext context,
    SeenSurface kind, {
    ButtonStyle? classic,
  }) => !glass(context)
      ? classic
      : seenGlassButton(
          kind,
          dark: Theme.of(context).brightness == Brightness.dark,
          still: MediaQuery.disableAnimationsOf(context),
          solid: MediaQuery.highContrastOf(context),
        );

  /// What floating glass covers at the end of a list. Zero in the classic
  /// style, where nothing lies over a list.
  static double under(BuildContext context) =>
      glass(context) ? MediaQuery.paddingOf(context).bottom : 0;
}

class _Style extends InheritedWidget {
  const _Style(this.glass, {required super.child});
  final bool glass;
  @override
  bool updateShouldNotify(_Style oldWidget) => glass != oldWidget.glass;
}

class SeenStyleHost extends StatefulWidget {
  const SeenStyleHost({super.key, required this.child, this.preview});
  final Widget child;
  final bool? preview;
  @override
  State<SeenStyleHost> createState() => _SeenStyleHostState();
}

class _SeenStyleHostState extends State<SeenStyleHost> {
  ThemeData? source, made;
  (bool, bool)? calm;

  /// Made once per theme, so a rebuild above does not rebuild every control.
  ThemeData dress(ThemeData t, bool still, bool solid) {
    if (!identical(source, t) || calm != (still, solid)) {
      source = t;
      calm = (still, solid);
      made = seenGlassTheme(t, still: still, solid: solid);
    }
    return made!;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: SeenStyle._glass,
    child: widget.child,
    builder: (context, saved, content) {
      final on = widget.preview ?? saved;
      final t = Theme.of(context);
      return _Style(
        on,
        child: Theme(
          data: on
              ? dress(
                  t,
                  MediaQuery.disableAnimationsOf(context),
                  MediaQuery.highContrastOf(context),
                )
              : t,
          child: CustomPaint(
            painter: on
                ? SeenBackdrop(
                    dark: t.brightness == Brightness.dark,
                    window: MediaQuery.sizeOf(context),
                    rtl: Directionality.of(context) == TextDirection.rtl,
                  )
                : null,
            child: RepaintBoundary(child: content!),
          ),
        ),
      );
    },
  );
}

/// Glass that floats over moving content: the navigation of a page and sheets.
/// Only this one reads what lies behind it, live and in the same frame.
/// Nothing is stored, so no content of another visit can appear in it.
///
/// The library measures the frames and lowers the quality of a slow device.
/// At the lowest level, under another page and with high contrast the surface
/// is painted like every other one.
class SeenGlass extends StatelessWidget {
  const SeenGlass({
    super.key,
    required this.child,
    this.kind = SeenSurface.chrome,
    this.radius = SeenCurve.dock,
    this.below = 0,
  });
  final Widget child;
  final SeenSurface kind;
  final double radius;

  /// How far the plate continues past its content, to hide its lower corners.
  final double below;
  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    fit: StackFit.passthrough,
    children: [
      if (SeenStyle.glass(context))
        Positioned.fill(
          bottom: -below,
          child: IgnorePointer(
            child: RepaintBoundary(
              child: lg.GlassAdaptiveScope(
                initialQuality: lg.GlassQuality.standard,
                maxQuality: lg.GlassQuality.standard,
                // Without Impeller the library assumes that no shader works
                // and gives up the blur. This level needs a plain blur and a
                // plain shader, which that renderer has. It does not measure
                // frames there, so the level is fixed on such a device.
                minQuality: ImageFilter.isShaderFilterSupported
                    ? lg.GlassQuality.minimal
                    : lg.GlassQuality.standard,
                child: _Pane(kind, radius),
              ),
            ),
          ),
        ),
      // Touches between the controls stay on the glass.
      child,
    ],
  );
}

class _Pane extends StatelessWidget {
  const _Pane(this.kind, this.radius);
  final SeenSurface kind;
  final double radius;
  @override
  Widget build(BuildContext context) {
    var look = SeenStyle.look(context, kind);
    // The navigation path owns the outer contour, including the recess.
    final framed = radius == 0 && kind == SeenSurface.chrome;
    if (framed) look = SeenLook(look.top, look.bottom, look.light);
    final corners = BorderRadius.circular(radius);
    final live =
        lg.GlassAdaptiveScopeData.of(context).effectiveQuality !=
            lg.GlassQuality.minimal &&
        !MediaQuery.highContrastOf(context) &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (!live) {
      return DecoratedBox(
        decoration: SeenGlassBox(
          look: look.solid,
          corners: corners,
          lit: !framed,
        ),
      );
    }
    // A dialog has to stay readable without a backdrop. A sheet has one.
    if (kind == SeenSurface.sheet) {
      Color clear(Color c) => c.withValues(alpha: c.a * .86);
      look = SeenLook(clear(look.top), clear(look.bottom), look.light);
    }
    final light = look.light;
    return lg.GlassContainer(
      useOwnLayer: true,
      quality: lg.GlassQuality.standard,
      shape: lg.LiquidRoundedRectangle(borderRadius: radius),
      settings: lg.LiquidGlassSettings(
        blur: 14,
        thickness: 14,
        glassColor: look.flat,
        lightIntensity: light.dark ? 0.4 : .5,
        shadow: look.shadows,
      ),
      child: framed
          ? const SizedBox.expand()
          : DecoratedBox(
              decoration: SeenGlassBox(
                look: look,
                corners: corners,
                body: false,
              ),
              child: const SizedBox.expand(),
            ),
    );
  }
}

/// A surface with ink: [color] and [shape] as they always were, or glass of
/// [kind]. Its light lies over the content, like the edge of a real pane.
class SeenPlate extends StatelessWidget {
  const SeenPlate({
    super.key,
    this.kind = SeenSurface.card,
    this.corners = SeenCurve.card,
    this.frame = BorderSide.none,
    this.color,
    this.shape,
    this.clip = Clip.none,
    this.type = MaterialType.canvas,
    this.onTop = true,
    this.elevation = 0,
    required this.child,
  });
  final SeenSurface kind;
  final BorderRadius? corners;
  final BorderSide frame;
  final Color? color;
  final ShapeBorder? shape;
  final Clip clip;
  final MaterialType type;

  /// False when a photo reaches the edge and must stay as it is.
  final bool onTop;

  /// Depth of the classic style.
  final double elevation;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final glass = SeenStyle.glass(context);
    final look = SeenStyle.look(context, kind);
    return DecoratedBox(
      decoration: glass
          ? SeenGlassBox(look: look, corners: corners, lit: !onTop)
          : const BoxDecoration(),
      child: Material(
        type: glass ? MaterialType.canvas : type,
        color: glass ? Colors.transparent : color,
        elevation: glass ? 0 : elevation,
        shape: !glass
            ? shape
            : onTop
            ? SeenGlassShape(corners: corners, light: look.light, side: frame)
            : RoundedRectangleBorder(
                borderRadius: corners ?? SeenCurve.control,
                side: frame,
              ),
        clipBehavior: glass ? Clip.antiAlias : clip,
        child: child,
      ),
    );
  }
}

/// A round symbol: a person, a step or a kind of thing.
class SeenDisc extends StatelessWidget {
  const SeenDisc({
    super.key,
    this.radius,
    this.color,
    this.ink,
    this.kind = SeenSurface.control,
    this.child,
  });
  final double? radius;

  /// Fill and content of the classic style.
  final Color? color, ink;
  final SeenSurface kind;
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    final glass = SeenStyle.glass(context);
    return DecoratedBox(
      decoration: glass
          ? SeenGlassBox.pill(look: SeenStyle.look(context, kind))
          : const BoxDecoration(),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: glass ? Colors.transparent : color,
        foregroundColor: !glass
            ? ink
            : switch (kind) {
                SeenSurface.primary => const Color(0xFF1D1D1B),
                SeenSurface.strong || SeenSurface.ink => ink,
                _ => Theme.of(context).colorScheme.onSurface,
              },
        child: child,
      ),
    );
  }
}
