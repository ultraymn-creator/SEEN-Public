import 'package:flutter/widgets.dart';

/// Gaps between and inside elements, on a four-point step.
abstract final class SeenSpace {
  static const double xs = 4, s = 8, m = 12, l = 16, xl = 20, xxl = 28;
}

/// Corner radii. Cards, buttons and fields share one so they read as a family.
abstract final class SeenRadius {
  static const small = BorderRadius.all(Radius.circular(8));
  static const card = BorderRadius.all(Radius.circular(12));
  static const sheet = BorderRadius.vertical(top: Radius.circular(18));
}

/// Component dimensions. Controls look slim, their touch area stays at [tap].
abstract final class SeenSize {
  static const double tap = 48;
  static const double control = 42;
  static const double toolbar = 52;
  static const double bar = 62;
  static const double icon = 22;
  static const double iconSmall = 16;
  static const double thumb = 60;

  /// Widths beyond which a layout stops growing.
  static const double form = 480;
  static const double reading = 680;
  static const double wide = 1060;
  static const double sheet = 640;
}

/// The type scale. The family belongs to the theme and follows the language.
abstract final class SeenType {
  static const double display = 21;
  static const double title = 17;
  static const double section = 15;
  static const double strong = 13.5;
  static const double body = 14;
  static const double copy = 13;
  static const double small = 12;
  static const double tiny = 11;
}

/// Durations and curves used by every SEEN application.
abstract final class SeenMotion {
  static const pressIn = Duration(milliseconds: 85);
  static const pressOut = Duration(milliseconds: 165);
  static const buttonIn = Duration(milliseconds: 75);
  static const image = Duration(milliseconds: 150);
  static const quick = Duration(milliseconds: 155);
  static const tab = Duration(milliseconds: 180);
  static const toggle = Duration(milliseconds: 190);
  static const pageBack = Duration(milliseconds: 220);
  static const step = Duration(milliseconds: 240);
  static const page = Duration(milliseconds: 260);
  static const scrollHome = Duration(milliseconds: 285);

  /// A read faster than this shows no loading state at all.
  static const loadingReveal = Duration(milliseconds: 360);
  static const loadingSlow = Duration(seconds: 4);

  /// Typing pause before a search is sent.
  static const typing = Duration(milliseconds: 380);
  static const enter = Curves.easeOutCubic;
  static const pop = Curves.easeOutBack;
  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// Zero when the person asked the system to reduce motion.
  static Duration of(BuildContext context, Duration value) =>
      reduced(context) ? Duration.zero : value;
}
