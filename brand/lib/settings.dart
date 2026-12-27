import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'display.dart';
import 'seen_design.dart';

bool _arabic(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar';

/// Asks every animation to rest while the person wants less motion.
class SeenCalm extends StatelessWidget {
  const SeenCalm({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: SeenDisplay.still,
    builder: (context, still, _) {
      final device = MediaQuery.of(context);
      return MediaQuery(
        data: device.copyWith(
          disableAnimations: still || device.disableAnimations,
        ),
        child: child,
      );
    },
  );
}

/// The gear that opens the settings, on the account page of every application.
class SeenSettingsButton extends StatelessWidget {
  const SeenSettingsButton(this.onTap, {super.key});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: _arabic(context) ? 'الإعدادات' : 'Settings',
    icon: const Icon(Icons.settings_outlined),
  );
}

/// A page of settings: short groups in one column that keeps its position.
class SeenSettingsPage extends StatelessWidget {
  const SeenSettingsPage({
    super.key,
    required this.title,
    required this.children,
    this.onRefresh,
    this.controller,
  });
  final String title;
  final ScrollController? controller;
  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  @override
  Widget build(BuildContext context) {
    final margin = SeenWindow.of(context).margin;
    final list = ListView(
      key: PageStorageKey('settings/$title'),
      controller: controller,
      padding: EdgeInsets.fromLTRB(
        margin,
        6,
        margin,
        28 + SeenStyle.under(context),
      ),
      children: children,
    );
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        top: false,
        bottom: !SeenStyle.glass(context),
        child: SeenBody(
          child: onRefresh == null
              ? list
              : SeenRefresh(onRefresh: onRefresh!, child: list),
        ),
      ),
    );
  }
}

/// A group of related rows with a line between them.
class SeenSettingsSection extends StatelessWidget {
  const SeenSettingsSection({super.key, this.title, required this.children});
  final String? title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => SeenPanel(
    title: title,
    padding: EdgeInsets.fromLTRB(
      SeenSpace.m,
      title == null ? SeenSpace.xs : SeenSpace.m,
      SeenSpace.m,
      SeenSpace.xs,
    ),
    children: [
      for (final (i, child) in children.indexed) ...[
        if (i > 0) const Divider(height: 1),
        child,
      ],
    ],
  );
}

/// One setting: its symbol, its name, what it is now, and where it leads.
class SeenSettingsTile extends StatelessWidget {
  const SeenSettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.value,
    this.detail,
    this.trailing,
    this.onTap,
    this.enabled = true,
  });
  final IconData icon;
  final String title;

  /// What is chosen now, short.
  final String? value;
  final String? detail;

  /// In place of the arrow.
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context), large = SeenWindow.largeText(context);
    final below = [?detail, if (large) ?value];
    final beside = value != null && !large
        ? ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * .36,
            ),
            child: Text(
              value!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.textTheme.bodySmall!.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        : null;
    final end =
        trailing ??
        (onTap == null ? null : const Icon(Icons.arrow_forward_ios, size: 14));
    return ListTile(
      contentPadding: EdgeInsets.zero,
      enabled: enabled,
      leading: SeenSymbol(icon),
      title: Text(title),
      subtitle: below.isEmpty ? null : Text(below.join('\n')),
      trailing: beside == null && end == null
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: SeenSpace.s,
              children: [?beside, ?end],
            ),
      onTap: enabled ? onTap : null,
    );
  }
}

/// One of a few choices, with a mark on the chosen one.
class SeenChoiceTile extends StatelessWidget {
  const SeenChoiceTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.detail,
    this.locale,
  });
  final String title;
  final String? detail;
  final bool selected;
  final VoidCallback onTap;

  /// The language [title] is written in, when it is not that of the page.
  final Locale? locale;
  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: selected,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: 58,
      title: Text(title, locale: locale),
      subtitle: detail == null ? null : Text(detail!),
      trailing: Icon(
        selected ? Icons.check_circle : Icons.circle_outlined,
        color: selected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.outline,
      ),
      onTap: selected ? null : onTap,
    ),
  );
}

/// The language on a page of its own. The chosen one applies at once, and the
/// session and the open pages stay.
class SeenLanguageSettings extends StatelessWidget {
  const SeenLanguageSettings({super.key, required this.onSelect});
  final ValueChanged<String> onSelect;
  @override
  Widget build(BuildContext context) {
    final ar = _arabic(context);
    return SeenSettingsPage(
      title: ar ? 'اللغة' : 'Language',
      children: [
        SeenSettingsSection(
          children: [
            SeenChoiceTile(
              title: 'العربية',
              detail: ar ? null : 'Arabic',
              locale: const Locale('ar'),
              selected: ar,
              onTap: () => onSelect('ar'),
            ),
            SeenChoiceTile(
              title: 'English',
              detail: ar ? 'الإنجليزية' : null,
              locale: const Locale('en'),
              selected: !ar,
              onTap: () => onSelect('en'),
            ),
          ],
        ),
      ],
    );
  }
}

/// How the application looks: light or dark, classic or glass, and motion.
/// Three choices that do not depend on each other.
class SeenAppearanceSettings extends StatelessWidget {
  const SeenAppearanceSettings({super.key, required this.onTheme});

  /// Switches between light and dark, starting from the place that was
  /// touched so the circle opens there.
  final ValueChanged<BuildContext> onTheme;
  @override
  Widget build(BuildContext context) {
    final ar = _arabic(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final device = View.of(context)
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    return SeenSettingsPage(
      title: ar ? 'الثيمات والتأثيرات' : 'Themes and effects',
      children: [
        SeenPanel(
          title: ar ? 'المظهر' : 'Appearance',
          children: [
            _Samples([
              for (final next in [false, true])
                _Sample(
                  label: next
                      ? (ar ? 'داكن' : 'Dark')
                      : (ar ? 'فاتح' : 'Light'),
                  dark: next,
                  glass: SeenStyle.glass(context),
                  selected: next == dark,
                  onTap: onTheme,
                ),
            ]),
          ],
        ),
        const SeenPanel(children: [SeenStyleChoice()]),
        SeenPanel(
          title: ar ? 'الحركة' : 'Motion',
          children: [
            ValueListenableBuilder(
              valueListenable: SeenDisplay.still,
              builder: (_, still, _) => SeenSwitchTile(
                contentPadding: EdgeInsets.zero,
                title: Text(ar ? 'تقليل الحركة' : 'Reduce motion'),
                value: still || device,
                onChanged: device
                    ? null
                    : (on) => unawaited(SeenDisplay.keepStill(on)),
              ),
            ),
            Text(
              device
                  ? (ar
                        ? 'مفعّل من إعدادات الهاتف.'
                        : 'Turned on in the phone settings.')
                  : (ar
                        ? 'تظهر الصفحات والتغييرات بلا انتقالات.'
                        : 'Pages and changes appear without transitions.'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ],
    );
  }
}

/// Classic or glass, each shown with the real controls of that style.
class SeenStyleChoice extends StatelessWidget {
  const SeenStyleChoice({super.key});
  @override
  Widget build(BuildContext context) {
    final ar = _arabic(context), glass = SeenStyle.glass(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: SeenSpace.s),
          child: Text(
            ar ? 'نمط الواجهة' : 'Interface style',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        _Samples([
          for (final next in [false, true])
            _Sample(
              label: next
                  ? (ar ? 'زجاجي' : 'Glass')
                  : (ar ? 'كلاسيكي' : 'Classic'),
              dark: Theme.of(context).brightness == Brightness.dark,
              glass: next,
              selected: next == glass,
              onTap: (place) => SeenStyle.select(place, next),
            ),
        ]),
      ],
    );
  }
}

class _Samples extends StatelessWidget {
  const _Samples(this.children);
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Row(
    spacing: SeenSpace.m,
    children: [for (final child in children) Expanded(child: child)],
  );
}

/// A small page with real controls and no content of anyone.
class _Sample extends StatelessWidget {
  const _Sample({
    required this.label,
    required this.dark,
    required this.glass,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool dark, glass, selected;
  final ValueChanged<BuildContext> onTap;

  static final _themes = <(String, bool), ThemeData>{};
  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final theme = _themes[(locale.languageCode, dark)] ??= Seen.theme(
      locale,
      dark ? Brightness.dark : Brightness.light,
    );
    final page = Theme(
      data: theme,
      child: MediaQuery.withNoTextScaling(
        child: SeenStyleHost(
          preview: glass,
          child: Builder(
            builder: (context) => _SamplePage(paint: !glass),
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: SeenPlate(
        kind: SeenSurface.control,
        corners: SeenCurve.card,
        type: MaterialType.transparency,
        frame: selected
            ? const BorderSide(color: Seen.gold, width: 2)
            : BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: SeenRadius.card,
          side: selected
              ? const BorderSide(color: Seen.gold, width: 2)
              : BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        clip: Clip.antiAlias,
        child: InkWell(
          onTap: selected ? null : () => onTap(context),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                ExcludeSemantics(
                  child: ExcludeFocus(
                    child: IgnorePointer(
                      child: ClipRRect(
                        borderRadius: SeenRadius.small,
                        child: AspectRatio(
                          aspectRatio: 1.32,
                          child: FittedBox(
                            child: SizedBox(
                              width: 190,
                              height: 144,
                              child: RepaintBoundary(child: page),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (selected)
                      const Padding(
                        padding: EdgeInsetsDirectional.only(end: 5),
                        child: Icon(Icons.check_circle, size: 16),
                      ),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SamplePage extends StatelessWidget {
  const _SamplePage({required this.paint});
  final bool paint;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final body = Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Seen.logo(22),
                const Spacer(),
                Icon(Seen.search, size: 18, color: t.colorScheme.onSurface),
              ],
            ),
            const SizedBox(height: 8),
            const SeenPanel(
              margin: EdgeInsets.only(bottom: 8),
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SeenSymbol(Seen.home),
                    SeenSymbol(Seen.grid),
                    SeenSymbol(Seen.user),
                  ],
                ),
              ],
            ),
            Expanded(
              child: FilledButton(
                onPressed: () {},
                child: const Icon(Icons.check, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
    return paint
        ? ColoredBox(color: t.scaffoldBackgroundColor, child: body)
        : body;
  }
}

/// The devices that are signed in, and the way to end the others.
class SeenSecuritySection extends StatelessWidget {
  const SeenSecuritySection({
    super.key,
    required this.others,
    required this.onCloseOthers,
    this.onOpen,
    this.busy = false,
    this.children = const [],
  });

  /// Other open sessions as the server counted them. Null while unknown.
  final int? others;
  final VoidCallback onCloseOthers;

  /// The list of them, where the server gives one.
  final VoidCallback? onOpen;
  final bool busy;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final ar = _arabic(context), n = others;
    return SeenSettingsSection(
      title: ar ? 'الأمان' : 'Security',
      children: [
        ...children,
        SeenSettingsTile(
          icon: Icons.devices,
          title: ar ? 'الجلسات النشطة' : 'Active sessions',
          detail: n == null
              ? null
              : n == 0
              ? (ar ? 'هذا الجهاز فقط' : 'This device only')
              : (ar ? 'هذا الجهاز و$n غيره' : 'This device and $n more'),
          onTap: onOpen,
        ),
        if (n != null && n > 0)
          SeenSettingsTile(
            icon: Icons.phonelink_erase_outlined,
            title: ar ? 'إغلاق الجلسات الأخرى' : 'Close other sessions',
            enabled: !busy,
            trailing: busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
            onTap: onCloseOthers,
          ),
      ],
    );
  }
}

/// Questions that open in place. An opened one stays open when the page is
/// scrolled away or left for a while.
class SeenHelpSection extends StatelessWidget {
  const SeenHelpSection(
    this.entries, {
    super.key,
    required this.id,
    this.title,
  });
  final List<(String, String)> entries;

  /// Tells the lists of one application apart.
  final String id;
  final String? title;
  @override
  Widget build(BuildContext context) => SeenSettingsSection(
    title: title,
    children: [
      for (final (i, entry) in entries.indexed)
        ExpansionTile(
          key: PageStorageKey('help/$id/$i'),
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: SeenSpace.m),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          backgroundColor: Colors.transparent,
          collapsedBackgroundColor: Colors.transparent,
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(entry.$1),
          children: [
            Text(entry.$2, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
    ],
  );
}

/// Leaving, at the end of the settings. Deleting stands apart from it and
/// only opens the page that explains and confirms it.
class SeenAccountActions extends StatelessWidget {
  const SeenAccountActions({
    super.key,
    required this.onSignOut,
    this.onDelete,
    this.busy = false,
  });
  final VoidCallback onSignOut;
  final VoidCallback? onDelete;
  final bool busy;
  @override
  Widget build(BuildContext context) {
    final ar = _arabic(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SeenSettingsSection(
          children: [
            SeenSettingsTile(
              icon: Icons.logout,
              title: ar ? 'تسجيل الخروج' : 'Sign out',
              enabled: !busy,
              trailing: const SizedBox.shrink(),
              onTap: onSignOut,
            ),
          ],
        ),
        if (onDelete != null) ...[
          const SizedBox(height: SeenSpace.xl),
          SeenSettingsSection(
            title: ar ? 'منطقة حساسة' : 'Sensitive',
            children: [
              SeenSettingsTile(
                icon: Icons.person_remove_outlined,
                title: ar ? 'حذف الحساب' : 'Delete account',
                detail: ar
                    ? 'نهائي ولا يمكن التراجع عنه'
                    : 'Permanent and cannot be undone',
                enabled: !busy,
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ],
    );
  }
}