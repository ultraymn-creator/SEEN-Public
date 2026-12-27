import 'package:material_ui/material_ui.dart';

import 'async.dart';
import 'components.dart';
import 'glass.dart';
import 'glass_page.dart';
import 'glass_surface.dart';
import 'interactions.dart';
import 'motion.dart';
import 'tokens.dart';
export 'account.dart';
export 'async.dart';
export 'components.dart';
export 'department_icons.dart';
export 'feedback.dart';
export 'glass.dart';
export 'glass_optics.dart';
export 'glass_page.dart';
export 'glass_surface.dart';
export 'glass_theme.dart';
export 'interactions.dart';
export 'layout.dart';
export 'motion.dart';
export 'motorcycle.dart';
export 'navigation.dart';
export 'phone_field.dart';
export 'photo_editor.dart';
export 'portrait.dart';
export 'settings.dart';
export 'theme_reveal.dart';
export 'tokens.dart';
export 'words.dart';

abstract final class Seen {
  static const cloudError = IconData(
    58931,
    fontFamily: 'SeenIcons',
    fontPackage: package,
  );
  static const gold = Color(0xFFF4CF65);
  static const ink = Color(0xFF1D1D1B);
  static const paper = Color(0xFFFFFFFF);
  static const package = 'seen_design';
  static const ar = 'packages/$package/SeenArabic';
  static const en = 'packages/$package/SeenLatin';
  static const radius = SeenRadius.card;
  static const tap = Size.square(SeenSize.tap);
  static const home = IconData(
    57589,
    fontFamily: 'SeenIcons',
    fontPackage: package,
  );
  static const grid = IconData(
    57599,
    fontFamily: 'SeenIcons',
    fontPackage: package,
  );
  static const chat = IconData(
    57622,
    fontFamily: 'SeenIcons',
    fontPackage: package,
  );
  static const cart = IconData(
    57692,
    fontFamily: 'SeenIcons',
    fontPackage: package,
  );
  static const user = IconData(
    57759,
    fontFamily: 'SeenIcons',
    fontPackage: package,
  );
  static const empty = IconData(
    58060,
    fontFamily: 'SeenIcons',
    fontPackage: package,
  );
  static const offline = IconData(
    57775,
    fontFamily: 'SeenIcons',
    fontPackage: package,
  );
  static const shop = IconData(
    58340,
    fontFamily: 'SeenIcons',
    fontPackage: package,
  );
  static const truck = IconData(
    57748,
    fontFamily: 'SeenIcons',
    fontPackage: package,
  );
  static const search = IconData(
    57681,
    fontFamily: 'SeenIcons',
    fontPackage: package,
  );
  static const heart = IconData(
    57586,
    fontFamily: 'SeenIcons',
    fontPackage: package,
  );

  static ThemeData theme(Locale locale, Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final arabic = locale.languageCode == 'ar';
    final bg = dark ? ink : paper;
    final fg = dark ? paper : ink;
    final accent = dark ? gold : ink;
    final scheme = ColorScheme.fromSeed(seedColor: gold, brightness: brightness)
        .copyWith(
          primary: accent,
          onPrimary: dark ? ink : paper,
          secondary: gold,
          onSecondary: ink,
          surface: bg,
          onSurface: fg,
          error: fg,
          onError: bg,
          onSurfaceVariant: fg.withValues(alpha: .76),
          outline: fg.withValues(alpha: .60),
          outlineVariant: fg.withValues(alpha: .16),
          surfaceContainer: Color.alphaBlend(fg.withValues(alpha: .06), bg),
          surfaceContainerHighest: Color.alphaBlend(
            fg.withValues(alpha: .10),
            bg,
          ),
          surfaceTint: Colors.transparent,
        );
    TextStyle type(double size, FontWeight weight) => TextStyle(
      color: fg,
      fontSize: size,
      fontWeight: weight,
      height: arabic ? 1.55 : 1.4,
      fontFamily: arabic ? ar : en,
      fontFamilyFallback: [arabic ? en : ar],
      fontVariations: arabic
          ? null
          : [FontVariation('wght', weight.value.toDouble())],
    );
    const shape = RoundedRectangleBorder(borderRadius: radius);
    const button = Size(SeenSize.tap, SeenSize.control);
    const inside = EdgeInsets.symmetric(horizontal: SeenSpace.l, vertical: 6);
    return ThemeData(
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final e in const PageTransitionsTheme().builders.entries)
            e.key: SeenPageTransition(e.value),
          TargetPlatform.android: const SeenAndroidTransition(),
        },
      ),
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      fontFamily: arabic ? ar : en,
      fontFamilyFallback: [arabic ? en : ar],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      iconTheme: IconThemeData(color: fg, size: SeenSize.icon),
      textTheme: TextTheme(
        headlineMedium: type(SeenType.display, FontWeight.w700),
        headlineSmall: type(SeenType.title, FontWeight.w700),
        titleLarge: type(SeenType.title, FontWeight.w600),
        titleMedium: type(SeenType.section, FontWeight.w600),
        titleSmall: type(SeenType.strong, FontWeight.w600),
        bodyLarge: type(SeenType.body, FontWeight.w400),
        bodyMedium: type(SeenType.copy, FontWeight.w400),
        bodySmall: type(SeenType.small, FontWeight.w400),
        labelLarge: type(SeenType.strong, FontWeight.w600),
        labelMedium: type(SeenType.small, FontWeight.w500),
        labelSmall: type(SeenType.tiny, FontWeight.w500),
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: bg,
        foregroundColor: fg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: SeenSize.toolbar,
        titleTextStyle: type(SeenType.title, FontWeight.w600),
        iconTheme: IconThemeData(color: fg, size: SeenSize.icon),
      ),
      // The visible control is slim. The padded target keeps 48 points.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: ink,
          foregroundBuilder: seenButtonFeedback,
          minimumSize: button,
          padding: inside,
          iconSize: 18,
          shape: shape,
          textStyle: type(SeenType.strong, FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: fg,
          foregroundBuilder: seenButtonFeedback,
          minimumSize: button,
          padding: inside,
          iconSize: 18,
          shape: shape,
          side: BorderSide(color: scheme.outlineVariant),
          textStyle: type(SeenType.strong, FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: fg,
          minimumSize: const Size(SeenSize.tap, 40),
          padding: const EdgeInsets.symmetric(horizontal: SeenSpace.s),
          iconSize: 18,
          shape: shape,
          textStyle: type(SeenType.copy, FontWeight.w600),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: SeenSize.bar,
        backgroundColor: bg,
        indicatorColor: gold,
        labelPadding: const EdgeInsets.only(top: 2),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => type(
            SeenType.tiny,
            s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: SeenSize.icon,
            color: s.contains(WidgetState.selected) ? ink : fg,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: bg,
        indicatorColor: gold,
        selectedIconTheme: const IconThemeData(color: ink, size: SeenSize.icon),
        unselectedIconTheme: IconThemeData(color: fg, size: SeenSize.icon),
        selectedLabelTextStyle: type(SeenType.tiny, FontWeight.w700),
        unselectedLabelTextStyle: type(SeenType.tiny, FontWeight.w500),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: fg,
        minTileHeight: SeenSize.tap,
        minVerticalPadding: 6,
        horizontalTitleGap: SeenSpace.m,
        titleTextStyle: type(SeenType.body, FontWeight.w500),
        subtitleTextStyle: type(
          SeenType.small,
          FontWeight.w400,
        ).copyWith(color: scheme.onSurfaceVariant),
      ),
      chipTheme: ChipThemeData(
        labelStyle: type(SeenType.small, FontWeight.w500),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        shape: const RoundedRectangleBorder(borderRadius: SeenRadius.small),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: bg,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
        ),
        titleTextStyle: type(SeenType.section, FontWeight.w600),
        contentTextStyle: type(SeenType.copy, FontWeight.w400),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: bg,
        shape: const RoundedRectangleBorder(borderRadius: SeenRadius.sheet),
      ),
      snackBarTheme: SnackBarThemeData(
        contentTextStyle: type(
          SeenType.copy,
          FontWeight.w500,
        ).copyWith(color: scheme.onInverseSurface),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: SeenSpace.m,
          vertical: 14,
        ),
        border: const OutlineInputBorder(borderRadius: radius),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: accent, width: 2),
        ),
      ),
    );
  }

  static Widget logo(double size) => ClipRRect(
    borderRadius: BorderRadius.circular(size * .23),
    child: Image.asset(
      'logo.jpg',
      package: package,
      width: size,
      height: size,
      excludeFromSemantics: true,
    ),
  );

  static List<NavigationDestination> destinations(Locale locale) {
    final labels = locale.languageCode == 'ar'
        ? ['الرئيسية', 'الأقسام', 'الرسائل', 'السلة', 'حسابي']
        : ['Home', 'Categories', 'Messages', 'Cart', 'Account'];
    const icons = [home, grid, chat, cart, user];
    return [
      for (var i = 0; i < icons.length; i++)
        NavigationDestination(icon: Icon(icons[i]), label: labels[i]),
    ];
  }
}

enum SeenStatus { loading, empty, unavailable, offline }

/// Says that a refresh failed while the earlier content is still on screen.
class SeenStale extends StatelessWidget {
  const SeenStale(this.error, {super.key, this.retry});
  final Object error;
  final VoidCallback? retry;
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final offline = seenOffline(error);
    return Semantics(
      liveRegion: true,
      child: SeenRow(
        kind: SeenSurface.chosen,
        inside: const EdgeInsetsDirectional.fromSTEB(12, 2, 6, 2),
        child: Row(
        children: [
          Icon(
            offline ? Seen.offline : Seen.cloudError,
            size: SeenSize.iconSmall,
          ),
          const SizedBox(width: SeenSpace.s),
          Expanded(
            child: Text(
              offline
                  ? (ar
                        ? 'لا يوجد اتصال. هذا آخر ما وصل.'
                        : 'Offline. Showing the last content.')
                  : (ar
                        ? 'تعذّر التحديث. هذا آخر ما وصل.'
                        : 'Could not refresh. Showing the last content.'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          if (retry != null)
            TextButton(onPressed: retry, child: Text(ar ? 'تحديث' : 'Refresh')),
        ],
      ),
      ),
    );
  }
}

class SeenNotice extends StatelessWidget {
  const SeenNotice(this.status, {super.key, this.retry, this.emptyLabel});

  /// Offline only when the device has no way out. Never an empty state.
  SeenNotice.failed(Object error, {super.key, this.retry})
    : status = seenOffline(error) ? SeenStatus.offline : SeenStatus.unavailable,
      emptyLabel = null;
  final SeenStatus status;
  final VoidCallback? retry;
  final String? emptyLabel;
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    if (status == SeenStatus.loading) return const SeenLoading();
    final message = switch (status) {
      SeenStatus.loading => ar ? 'جارٍ التحميل' : 'Loading',
      SeenStatus.empty => emptyLabel ?? (ar ? 'لا توجد نتائج' : 'No results'),
      SeenStatus.unavailable =>
        ar ? 'تعذّر تحميل المحتوى' : 'Content unavailable',
      SeenStatus.offline =>
        ar ? 'لا يوجد اتصال بالإنترنت' : 'No internet connection',
    };
    final error =
        status == SeenStatus.unavailable || status == SeenStatus.offline;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.all(SeenSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(SeenStyle.glass(context) ? 20 : 0),
              decoration: SeenStyle.box(
                context,
                SeenSurface.card,
                corners: null,
                classic: const BoxDecoration(),
              ),
              child: Icon(
                status == SeenStatus.empty
                    ? Seen.empty
                    : status == SeenStatus.offline
                    ? Seen.offline
                    : Seen.cloudError,
                size: 28,
              ),
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (error && retry != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: FilledButton(
                  onPressed: retry,
                  child: Text(ar ? 'إعادة المحاولة' : 'Try again'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
