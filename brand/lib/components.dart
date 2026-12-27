import 'package:flutter/services.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart' as lg;
import 'package:material_ui/material_ui.dart';

import 'seen_design.dart';

/// A bordered group of related content with an optional heading.
class SeenPanel extends StatelessWidget {
  const SeenPanel({
    super.key,
    required this.children,
    this.title,
    this.trailing,
    this.gold = false,
    this.margin = const EdgeInsets.only(bottom: SeenSpace.m),
    this.padding = const EdgeInsets.all(SeenSpace.m),
  });
  final String? title;
  final Widget? trailing;
  final bool gold;
  final EdgeInsets margin, padding;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: margin,
      child: Container(
        padding: padding,
        decoration: SeenStyle.box(
          context,
          SeenSurface.card,
          corners: SeenCurve.card,
          frame: gold
              ? const BorderSide(color: Seen.gold, width: 2)
              : BorderSide.none,
          classic: BoxDecoration(
            borderRadius: SeenRadius.card,
            border: Border.all(
              width: gold ? 2 : 1,
              color: gold ? Seen.gold : t.colorScheme.outlineVariant,
            ),
          ),
        ),
        // Touches show on the panel and not under it.
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: SeenSpace.s),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(title!, style: t.textTheme.titleMedium),
                      ),
                      ?trailing,
                    ],
                  ),
                ),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// The dark card that opens a page: a profile, a store or a section. On the
/// dark theme a thin line keeps its edge visible.
class SeenInkCard extends StatelessWidget {
  const SeenInkCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(SeenSpace.l),
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final body = Padding(padding: padding, child: child);
    return SeenPlate(
      kind: SeenSurface.ink,
      color: Seen.ink,
      shape: RoundedRectangleBorder(
        borderRadius: SeenRadius.card,
        side: t.brightness == Brightness.dark
            ? BorderSide(color: t.colorScheme.outlineVariant)
            : BorderSide.none,
      ),
      clip: Clip.antiAlias,
      child: onTap == null ? body : InkWell(onTap: onTap, child: body),
    );
  }
}

/// A short state or property. The gold one asks for attention.
class SeenTag extends StatelessWidget {
  const SeenTag(this.text, {super.key, this.strong = false, this.icon});
  final String text;
  final bool strong;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final color = strong ? Seen.ink : t.colorScheme.onSurface;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: SeenSpace.s, vertical: 2),
      decoration: SeenStyle.box(
        context,
        strong ? SeenSurface.primary : SeenSurface.control,
        corners: SeenCurve.tag,
        classic: BoxDecoration(
          color: strong ? Seen.gold : t.colorScheme.surfaceContainerHighest,
          borderRadius: SeenRadius.small,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: SeenSpace.xs),
              child: Icon(icon, size: 14, color: color),
            ),
          Flexible(
            child: Text(
              text,
              style: t.textTheme.labelMedium!.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// One choice out of a few, in a strip that scrolls when it does not fit.
class SeenFilters extends StatelessWidget {
  const SeenFilters(
    this.values, {
    super.key,
    required this.selected,
    required this.onSelect,
    this.trailing = const [],
  });
  final Map<String, String> values;
  final String selected;
  final ValueChanged<String>? onSelect;
  final List<Widget> trailing;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: SeenSpace.s,
        children: [
          for (final item in values.entries)
            ChoiceChip(
              shape: SeenStyle.glass(context) ? null : const StadiumBorder(),
              showCheckmark: false,
              selectedColor: SeenStyle.glass(context)
                  ? null
                  : t.colorScheme.onSurface,
              selected: item.key == selected,
              label: Text(
                item.value,
                style: t.textTheme.labelMedium!.copyWith(
                  color: item.key == selected
                      ? t.colorScheme.surface
                      : t.colorScheme.onSurface,
                ),
              ),
              onSelected: onSelect == null ? null : (_) => onSelect!(item.key),
            ),
          ...trailing,
        ],
      ),
    );
  }
}

/// A label and its amount. Long amounts shrink instead of wrapping.
class SeenAmount extends StatelessWidget {
  const SeenAmount(this.label, this.value, {super.key, this.strong = false});
  final String label, value;
  final bool strong;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SeenSpace.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(label, style: strong ? t.titleMedium : t.bodyMedium),
          ),
          const SizedBox(width: SeenSpace.m),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(value, style: strong ? t.titleLarge : t.titleSmall),
            ),
          ),
        ],
      ),
    );
  }
}

/// The heading above a list or strip, with an optional way to see all of it.
class SeenHeading extends StatelessWidget {
  const SeenHeading(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 40),
    child: Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        if (action != null && onAction != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}

/// One destination in a menu: its symbol, name and what it is for.
class SeenMenuRow extends StatelessWidget {
  const SeenMenuRow(
    this.icon,
    this.label,
    this.onTap, {
    super.key,
    this.detail,
    this.trailing,
  });
  final IconData icon;
  final String label;
  final String? detail;
  final VoidCallback? onTap;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: SeenSymbol(icon),
    title: Text(label),
    subtitle: detail == null ? null : Text(detail!),
    trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 14),
    onTap: onTap,
  );
}

/// The symbol of a menu row: plain, or on its own small pane.
class SeenSymbol extends StatelessWidget {
  const SeenSymbol(this.icon, {super.key});
  final IconData icon;
  @override
  Widget build(BuildContext context) => !SeenStyle.glass(context)
      ? Icon(icon)
      : Container(
          width: 38,
          height: 38,
          decoration: SeenGlassBox(
            look: SeenStyle.look(context, SeenSurface.control),
            corners: const BorderRadius.all(Radius.circular(13)),
          ),
          child: Icon(icon, size: 20),
        );
}

/// A row that stands on the page itself and not in a panel. The classic style
/// shows it bare, the glass style gives it a pane of its own.
class SeenRow extends StatelessWidget {
  const SeenRow({
    super.key,
    this.kind = SeenSurface.row,
    this.gap = 3,
    this.inside = EdgeInsets.zero,
    required this.child,
  });
  final SeenSurface kind;

  /// Space above and below, and around the content, on the pane only.
  final double gap;
  final EdgeInsetsGeometry inside;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final glass = SeenStyle.glass(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: glass ? gap : 0),
      child: SeenPlate(
        kind: kind,
        corners: SeenCurve.row,
        type: MaterialType.transparency,
        child: Padding(padding: glass ? inside : EdgeInsets.zero, child: child),
      ),
    );
  }
}

/// The bar with the main action under a page.
class SeenActionBar extends StatelessWidget {
  const SeenActionBar({super.key, this.classic, required this.child});
  final Decoration? classic;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final glass = SeenStyle.glass(context);
    return Padding(
      padding: glass
          ? EdgeInsets.fromLTRB(
              8,
              4,
              8,
              8 + MediaQuery.paddingOf(context).bottom,
            )
          : EdgeInsets.zero,
      child: DecoratedBox(
        decoration: SeenStyle.box(
          context,
          SeenSurface.chrome,
          corners: SeenCurve.dialog,
          classic: classic ?? const BoxDecoration(),
        ),
        child: MediaQuery.removePadding(
          context: context,
          removeBottom: glass,
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    );
  }
}

/// One value out of two or three that are always in sight.
class SeenSegments<T extends Object> extends StatelessWidget {
  const SeenSegments({
    super.key,
    required this.values,
    required this.selected,
    required this.onSelect,
    this.tick = true,
  });
  final Map<T, String> values;
  final T selected;
  final ValueChanged<T>? onSelect;

  /// The check mark of the classic style.
  final bool tick;
  @override
  Widget build(BuildContext context) {
    if (!SeenStyle.glass(context)) {
      return SegmentedButton<T>(
        showSelectedIcon: tick,
        segments: [
          for (final e in values.entries)
            ButtonSegment(value: e.key, label: Text(e.value)),
        ],
        selected: {selected},
        onSelectionChanged: onSelect == null
            ? null
            : (choice) => onSelect!(choice.first),
      );
    }
    final t = Theme.of(context);
    final at = values.keys.toList().indexOf(selected);
    final step = values.length < 2 ? 0.0 : 2 / (values.length - 1);
    return DecoratedBox(
      decoration: SeenGlassBox(
        look: SeenStyle.look(context, SeenSurface.field),
        corners: SeenCurve.control,
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedAlign(
                duration: SeenMotion.of(context, SeenMotion.step),
                curve: SeenMotion.enter,
                alignment: AlignmentDirectional(-1 + step * at, 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / values.length,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: SeenGlassBox(
                      look: SeenStyle.look(context, SeenSurface.primary),
                      corners: SeenCurve.control,
                    ),
                  ),
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: Row(
                children: [
                  for (final e in values.entries)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: e.key == selected,
                        inMutuallyExclusiveGroup: true,
                        enabled: onSelect != null,
                        child: InkWell(
                          borderRadius: SeenCurve.control,
                          onTap: onSelect == null || e.key == selected
                              ? null
                              : () => onSelect!(e.key),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: SeenSize.tap,
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: SeenSpace.s,
                                  vertical: SeenSpace.xs,
                                ),
                                child: Text(
                                  e.value,
                                  textAlign: TextAlign.center,
                                  style: t.textTheme.labelLarge!.copyWith(
                                    color: e.key == selected
                                        ? Seen.ink
                                        : t.colorScheme.onSurface.withValues(
                                            alpha: onSelect == null ? .42 : 1,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A setting that is on or off.
class SeenSwitchTile extends StatelessWidget {
  const SeenSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.contentPadding,
    this.adaptive = false,
  });
  final Widget title;
  final bool value, adaptive;
  final ValueChanged<bool>? onChanged;
  final EdgeInsetsGeometry? contentPadding;
  @override
  Widget build(BuildContext context) {
    if (!SeenStyle.glass(context)) {
      return adaptive
          ? SwitchListTile.adaptive(
              title: title,
              value: value,
              onChanged: onChanged,
              contentPadding: contentPadding,
            )
          : SwitchListTile(
              title: title,
              value: value,
              onChanged: onChanged,
              contentPadding: contentPadding,
            );
    }
    final fg = Theme.of(context).colorScheme.onSurface;
    // One switch for a screen reader: the row, with its name and its state.
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        enabled: onChanged != null,
        child: ListTile(
          contentPadding: contentPadding,
          enabled: onChanged != null,
          title: title,
          onTap: onChanged == null ? null : () => onChanged!(!value),
          trailing: ExcludeSemantics(
            child: lg.GlassSwitch(
              value: value,
              onChanged: onChanged,
              quality: lg.GlassQuality.standard,
              activeColor: Seen.gold,
              inactiveColor: fg.withValues(alpha: .22),
            ),
          ),
        ),
      ),
    );
  }
}

/// A slim search field. Leaving the page or the app closes the keyboard and
/// keeps what was typed.
class SeenSearchField extends StatefulWidget {
  const SeenSearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.trailing,
    this.enabled = true,
    this.maxLength = 100,
    this.numeric = false,
  });
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged, onSubmitted;
  final VoidCallback? onClear;
  final Widget? trailing;
  final bool enabled;

  /// Accepts only digits, Arabic ones included.
  final bool numeric;
  final int maxLength;
  @override
  State<SeenSearchField> createState() => _SeenSearchFieldState();
}

class _SeenSearchFieldState extends State<SeenSearchField>
    with WidgetsBindingObserver {
  final focus = FocusNode();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) focus.unfocus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final glass = SeenStyle.glass(context);
    const round = BorderRadius.all(Radius.circular(SeenSize.control / 2));
    final OutlineInputBorder line = glass
        ? SeenGlassLine(
            borderRadius: round,
            light: SeenStyle.look(context, SeenSurface.field).light,
          )
        : const OutlineInputBorder(
            borderRadius: round,
            borderSide: BorderSide.none,
          );
    // The field looks slim. Taps just above or below it still reach it, and
    // the buttons over its end keep their full touch height.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: widget.enabled ? focus.requestFocus : null,
      child: ValueListenableBuilder(
        valueListenable: widget.controller,
        builder: (context, value, _) {
          final buttons = [
            if (value.text.isNotEmpty)
              IconButton(
                iconSize: 18,
                icon: const Icon(Icons.close),
                tooltip: ar ? 'مسح' : 'Clear',
                onPressed: widget.enabled
                    ? () {
                        widget.controller.clear();
                        widget.onClear?.call();
                      }
                    : null,
              ),
            ?widget.trailing,
          ];
          final field = TextField(
            controller: widget.controller,
            focusNode: focus,
            enabled: widget.enabled,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            onTapOutside: (_) => focus.unfocus(),
            textInputAction: TextInputAction.search,
            maxLength: widget.maxLength,
            keyboardType: widget.numeric ? TextInputType.number : null,
            inputFormatters: [
              if (widget.numeric)
                FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩۰-۹]')),
            ],
            autocorrect: false,
            enableSuggestions: false,
            style: t.textTheme.bodyMedium,
            decoration: InputDecoration(
              isDense: true,
              counterText: '',
              filled: true,
              fillColor: glass ? null : t.colorScheme.surfaceContainer,
              hintText: widget.hint,
              hintStyle: t.textTheme.bodyMedium!.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
              hintMaxLines: 1,
              constraints: const BoxConstraints(
                minHeight: SeenSize.control - 2,
              ),
              contentPadding: EdgeInsetsDirectional.only(
                top: 8,
                bottom: 8,
                end: buttons.isEmpty
                    ? SeenSpace.l
                    : buttons.length * SeenSize.tap,
              ),
              prefixIcon: const Icon(Seen.search, size: 18),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 38,
                minHeight: 38,
              ),
              border: line,
              enabledBorder: line,
              disabledBorder: line,
              focusedBorder: line.copyWith(
                borderSide: BorderSide(color: t.colorScheme.primary),
              ),
            ),
          );
          return Stack(
            alignment: AlignmentDirectional.centerEnd,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: field,
              ),
              // Round panes that fit inside the field. Their reach stays.
              IconButtonTheme(
                data: IconButtonThemeData(
                  style: glass
                      ? IconButtonTheme.of(context).style?.copyWith(
                          fixedSize: const WidgetStatePropertyAll(
                            Size.square(32),
                          ),
                          minimumSize: const WidgetStatePropertyAll(
                            Size.square(32),
                          ),
                          padding: const WidgetStatePropertyAll(
                            EdgeInsets.zero,
                          ),
                        )
                      : IconButtonTheme.of(context).style,
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: buttons),
              ),
            ],
          );
        },
      ),
    );
  }
}
